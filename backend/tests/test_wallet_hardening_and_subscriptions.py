"""Tests for Phase M.3 AI credit wallet hardening and subscription foundation."""

from datetime import UTC, datetime, timedelta

import pytest
from sqlalchemy import select

from app.core.config import Settings, get_settings
from app.core.exceptions import BadRequestError
from app.modules.ai.models import AICreditBalance, AICreditLedgerEntry
from app.modules.ai.service import (
    expire_credits_for_source,
    get_or_refresh_credits,
    get_reserved_credits,
    grant_credits_to_source,
    reconcile_user_wallet,
    refund_ai_credits,
    reserve_ai_credits_detailed,
    settle_credit_reservation,
    to_credit_balance_out,
)
from app.modules.entitlements.models import InternalTester
from app.modules.entitlements.schemas import AccessLevel
from app.modules.entitlements.service import resolve_entitlements, revoke_tester
from app.modules.subscriptions.models import SubscriptionPlan, UserSubscription
from app.modules.subscriptions.schemas import BillingPeriod, SubscriptionStatus
from app.modules.subscriptions.service import (
    expire_elapsed_subscriptions,
    get_active_subscription,
    grant_subscription_period_credits,
    is_subscription_active,
)


def _tester_settings() -> Settings:
    base = get_settings()
    return base.model_copy(
        update={
            "internal_tester_entitlements_enabled": True,
            "internal_tester_ai_monthly_credits": 200,
            "internal_tester_daily_ai_request_limit": 50,
            "internal_tester_default_expiry_days": 30,
        }
    )


async def _make_plan(db_session, *, code: str = "pro_monthly", credits: int = 300):
    plan = SubscriptionPlan(
        code=code,
        display_name="Pro Monthly",
        billing_period=BillingPeriod.MONTHLY.value,
        monthly_ai_credits=credits,
        active=True,
    )
    db_session.add(plan)
    await db_session.commit()
    await db_session.refresh(plan)
    return plan


async def _make_sub(
    db_session,
    user_id,
    plan_id,
    *,
    status: str = SubscriptionStatus.ACTIVE.value,
    period_end: datetime | None = None,
):
    now = datetime.now(UTC)
    sub = UserSubscription(
        user_id=user_id,
        plan_id=plan_id,
        status=status,
        provider="manual",
        current_period_start=now - timedelta(days=1),
        current_period_end=period_end,
        auto_renewing=status == SubscriptionStatus.ACTIVE.value,
    )
    db_session.add(sub)
    await db_session.commit()
    await db_session.refresh(sub)
    return sub


@pytest.mark.asyncio
@pytest.mark.parametrize(
    ("source", "column"),
    [
        ("free", "free_daily_remaining"),
        ("tester", "tester_credits"),
        ("subscription", "subscription_credits"),
        ("bonus", "bonus_credits"),
        ("legacy_paid", "paid_credits"),
        ("purchased", "purchased_credits"),
    ],
)
async def test_each_credit_source_refunds_to_exact_same_bucket(
    db_session, regular_user, source, column
):
    balance = await get_or_refresh_credits(db_session, regular_user)
    balance.free_daily_remaining = 0
    balance.tester_credits = 0
    balance.subscription_credits = 0
    balance.bonus_credits = 0
    balance.paid_credits = 0
    balance.purchased_credits = 0
    setattr(balance, column, 5)
    await db_session.commit()

    rem, res = await reserve_ai_credits_detailed(
        db_session,
        regular_user,
        credit_cost=3,
        request_id=f"req-src-{source}",
        reason=f"test_{source}",
    )
    assert rem == 2
    assert res is not None
    assert res.source_allocations_json == {source: 3}

    assert await get_reserved_credits(db_session, regular_user.id) == 3
    assert await refund_ai_credits(db_session, regular_user, reservation=res) is True
    assert await get_reserved_credits(db_session, regular_user.id) == 0

    after = (
        await db_session.execute(
            select(AICreditBalance).where(AICreditBalance.user_id == regular_user.id)
        )
    ).scalar_one()
    assert getattr(after, column) == 5
    if source != "legacy_paid":
        assert after.paid_credits == 0


@pytest.mark.asyncio
async def test_refund_unknown_and_after_settlement_never_mints(db_session, regular_user):
    balance = await get_or_refresh_credits(db_session, regular_user)
    start_paid = balance.paid_credits

    # No open reservation -> False, no minting.
    assert await refund_ai_credits(db_session, regular_user, credit_cost=1) is False

    _, res = await reserve_ai_credits_detailed(
        db_session, regular_user, credit_cost=1, request_id="req-settle-then-refund"
    )
    await settle_credit_reservation(db_session, res)
    assert await refund_ai_credits(db_session, regular_user, reservation=res) is False

    after = (
        await db_session.execute(
            select(AICreditBalance).where(AICreditBalance.user_id == regular_user.id)
        )
    ).scalar_one()
    assert after.paid_credits == start_paid


@pytest.mark.asyncio
async def test_free_daily_reset_logs_ledger_entry(db_session, regular_user):
    balance = await get_or_refresh_credits(db_session, regular_user)
    yesterday = datetime.now(UTC).date() - timedelta(days=1)
    balance.free_daily_remaining = 0
    balance.last_free_reset_date = yesterday
    await db_session.commit()

    refreshed = await get_or_refresh_credits(db_session, regular_user)
    assert refreshed.last_free_reset_date == datetime.now(UTC).date()
    assert refreshed.free_daily_remaining > 0

    entries = (
        await db_session.execute(
            select(AICreditLedgerEntry).where(
                AICreditLedgerEntry.user_id == regular_user.id,
                AICreditLedgerEntry.transaction_type == "free_credit_reset",
            )
        )
    ).scalars().all()
    assert len(entries) == 1
    assert entries[0].credit_source == "free"
    assert entries[0].balance_before == 0
    assert entries[0].balance_after == refreshed.free_daily_remaining


@pytest.mark.asyncio
async def test_expire_credits_idempotency_and_purchased_protection(db_session, regular_user):
    await get_or_refresh_credits(db_session, regular_user)
    await grant_credits_to_source(
        db_session, regular_user.id, source="subscription", amount=50, reason="sub_grant"
    )
    await grant_credits_to_source(
        db_session, regular_user.id, source="purchased", amount=25, reason="pack_grant"
    )

    with pytest.raises(BadRequestError):
        await expire_credits_for_source(
            db_session,
            regular_user.id,
            source="purchased",
            idempotency_key="exp-purchased-blocked",
        )

    expired_first = await expire_credits_for_source(
        db_session,
        regular_user.id,
        source="subscription",
        reason="period_end",
        idempotency_key="exp-sub-1",
    )
    expired_dup = await expire_credits_for_source(
        db_session,
        regular_user.id,
        source="subscription",
        reason="period_end",
        idempotency_key="exp-sub-1",
    )
    assert expired_first == 50
    assert expired_dup == 0

    balance = (
        await db_session.execute(
            select(AICreditBalance).where(AICreditBalance.user_id == regular_user.id)
        )
    ).scalar_one()
    assert balance.subscription_credits == 0
    assert balance.purchased_credits == 25

    ledger = (
        await db_session.execute(
            select(AICreditLedgerEntry).where(
                AICreditLedgerEntry.user_id == regular_user.id,
                AICreditLedgerEntry.transaction_type == "expiration",
            )
        )
    ).scalars().all()
    assert len(ledger) == 1
    assert ledger[0].amount == -50


@pytest.mark.asyncio
async def test_reconcile_user_wallet_is_read_only_and_detects_issues(db_session, regular_user):
    balance = await get_or_refresh_credits(db_session, regular_user)
    await reserve_ai_credits_detailed(
        db_session, regular_user, credit_cost=1, request_id="req-rec-1"
    )
    report = await reconcile_user_wallet(db_session, regular_user.id)
    assert report["ok"] is True
    assert report["reserved_credits"] == 1
    assert report["issues"] == []

    # Simulate an out-of-band negative bucket; reconciliation must report it without mutating.
    balance.bonus_credits = -2
    await db_session.commit()
    bad_report = await reconcile_user_wallet(db_session, regular_user.id)
    assert bad_report["ok"] is False
    assert "negative_balance:bonus=-2" in bad_report["issues"]

    check = (
        await db_session.execute(
            select(AICreditBalance).where(AICreditBalance.user_id == regular_user.id)
        )
    ).scalar_one()
    assert check.bonus_credits == -2


@pytest.mark.asyncio
async def test_reserved_credits_in_balance_schema(db_session, regular_user):
    balance = await get_or_refresh_credits(db_session, regular_user)
    await reserve_ai_credits_detailed(
        db_session, regular_user, credit_cost=2, request_id="req-res-schema"
    )
    await db_session.refresh(balance)
    reserved = await get_reserved_credits(db_session, regular_user.id)
    out = to_credit_balance_out(balance, reserved_credits=reserved)
    assert out.reserved_credits == 2


@pytest.mark.asyncio
async def test_subscription_lifecycle_states_and_entitlements(db_session, regular_user):
    now = datetime.now(UTC)
    future = now + timedelta(days=10)
    past = now - timedelta(days=1)
    plan = await _make_plan(db_session, code="pro_states", credits=250)
    cfg = _tester_settings()

    active = await _make_sub(
        db_session, regular_user.id, plan.id, status="active", period_end=future
    )
    assert is_subscription_active(active, now=now) is True
    assert (await resolve_entitlements(db_session, regular_user, cfg)).access_level == (
        AccessLevel.PREMIUM
    )

    active.status = SubscriptionStatus.GRACE_PERIOD.value
    await db_session.commit()
    assert is_subscription_active(active, now=now) is True

    # Cancelled remains active while current_period_end is in the future.
    active.status = SubscriptionStatus.CANCELLED.value
    active.current_period_end = future
    await db_session.commit()
    assert is_subscription_active(active, now=now) is True
    assert (await resolve_entitlements(db_session, regular_user, cfg)).access_level == (
        AccessLevel.PREMIUM
    )

    # Cancelled after period_end is inactive.
    active.current_period_end = past
    await db_session.commit()
    assert is_subscription_active(active, now=now) is False
    assert await get_active_subscription(db_session, regular_user.id, now=now) is None
    assert (await resolve_entitlements(db_session, regular_user, cfg)).access_level == (
        AccessLevel.FREE
    )

    for inactive_status in ("pending", "expired", "revoked"):
        active.status = inactive_status
        active.current_period_end = future
        await db_session.commit()
        assert is_subscription_active(active, now=now) is False


@pytest.mark.asyncio
async def test_subscription_period_grant_idempotency_and_rejection(db_session, regular_user):
    now = datetime.now(UTC)
    future = now + timedelta(days=30)
    plan = await _make_plan(db_session, code="pro_grants", credits=150)
    sub = await _make_sub(db_session, regular_user.id, plan.id, status="active", period_end=future)

    first = await grant_subscription_period_credits(db_session, sub.id, "2026-12", now=now)
    second = await grant_subscription_period_credits(db_session, sub.id, "2026-12", now=now)
    assert first.credits_granted == 150
    assert first.already_granted is False
    assert second.credits_granted == 0
    assert second.already_granted is True

    balance = (
        await db_session.execute(
            select(AICreditBalance).where(AICreditBalance.user_id == regular_user.id)
        )
    ).scalar_one()
    assert balance.subscription_credits == 150

    for bad_status in ("expired", "revoked", "cancelled"):
        sub.status = bad_status
        await db_session.commit()
        with pytest.raises(BadRequestError):
            await grant_subscription_period_credits(db_session, sub.id, "2027-01", now=now)


@pytest.mark.asyncio
async def test_expiry_preserves_purchased_credits_spendable(db_session, regular_user):
    now = datetime.now(UTC)
    plan = await _make_plan(db_session, code="pro_expire", credits=100)
    sub = await _make_sub(
        db_session,
        regular_user.id,
        plan.id,
        status="active",
        period_end=now - timedelta(minutes=5),
    )
    balance = await get_or_refresh_credits(db_session, regular_user)
    balance.free_daily_remaining = 0
    balance.purchased_credits = 10
    await db_session.commit()

    expired_count = await expire_elapsed_subscriptions(db_session, now=now)
    assert expired_count == 1
    await db_session.refresh(sub)
    assert sub.status == SubscriptionStatus.EXPIRED.value

    rem, res = await reserve_ai_credits_detailed(
        db_session, regular_user, credit_cost=4, request_id="req-post-expiry"
    )
    assert res is not None
    assert res.source_allocations_json == {"purchased": 4}
    assert rem == 6


@pytest.mark.asyncio
async def test_revoking_tester_does_not_revoke_active_paid_subscription(
    db_session, regular_user, admin_user
):
    cfg = _tester_settings()
    future = datetime.now(UTC) + timedelta(days=30)
    plan = await _make_plan(db_session, code="pro_with_tester", credits=200)
    await _make_sub(db_session, regular_user.id, plan.id, status="active", period_end=future)

    tester = InternalTester(
        user_id=regular_user.id,
        enabled=True,
        expires_at=future,
        ai_credit_allowance=500,
        created_by=admin_user.id,
    )
    db_session.add(tester)
    await db_session.commit()
    await db_session.refresh(tester)

    before = await resolve_entitlements(db_session, regular_user, cfg)
    assert before.access_level == AccessLevel.INTERNAL_TESTER

    await revoke_tester(db_session, tester.id)
    after = await resolve_entitlements(db_session, regular_user, cfg)
    assert after.is_internal_tester is False
    assert after.access_level == AccessLevel.PREMIUM
    assert after.premium_enabled is True
