"""Tests for Phase M.2 unified AI credit wallet, source-aware refunds, and ledger."""

import pytest
from sqlalchemy import select

from app.core.exceptions import QuotaExceededError
from app.modules.ai.models import AICreditBalance, AICreditLedgerEntry
from app.modules.ai.service import (
    get_or_refresh_credits,
    grant_credits_to_source,
    refund_ai_credits,
    reserve_ai_credits_detailed,
    settle_credit_reservation,
    to_credit_balance_out,
)


@pytest.mark.asyncio
async def test_free_credit_refunds_to_free_not_paid(db_session, regular_user):
    balance = await get_or_refresh_credits(db_session, regular_user)
    start_free = balance.free_daily_remaining
    assert start_free >= 2
    assert balance.paid_credits == 0
    assert balance.purchased_credits == 0

    remaining, res = await reserve_ai_credits_detailed(
        db_session, regular_user, credit_cost=2, request_id="req-free-1", reason="test_free"
    )
    assert res is not None
    assert res.source_allocations_json == {"free": 2}
    assert remaining == start_free - 2

    refunded = await refund_ai_credits(db_session, regular_user, reservation=res)
    assert refunded is True

    # Duplicate refund must be a strict no-op (never mint extra credits).
    dup = await refund_ai_credits(db_session, regular_user, reservation=res)
    assert dup is False

    refreshed = (
        await db_session.execute(
            select(AICreditBalance).where(AICreditBalance.user_id == regular_user.id)
        )
    ).scalar_one()
    assert refreshed.free_daily_remaining == start_free
    assert refreshed.paid_credits == 0
    assert refreshed.purchased_credits == 0


@pytest.mark.asyncio
async def test_deduction_priority_and_mixed_source_refund(db_session, regular_user):
    balance = await get_or_refresh_credits(db_session, regular_user)
    balance.free_daily_remaining = 1
    balance.tester_credits = 2
    balance.subscription_credits = 3
    balance.bonus_credits = 4
    balance.paid_credits = 5
    balance.purchased_credits = 6
    await db_session.commit()

    # Reserve 11: free(1), tester(2), subscription(3), bonus(4), legacy_paid(1)
    remaining, res = await reserve_ai_credits_detailed(
        db_session, regular_user, credit_cost=11, request_id="req-mix-1", reason="test_mix"
    )
    assert res is not None
    assert res.source_allocations_json == {
        "free": 1,
        "tester": 2,
        "subscription": 3,
        "bonus": 4,
        "legacy_paid": 1,
    }
    assert remaining == 10  # legacy_paid(4) + purchased(6) untouched

    # Refund must restore every single bucket to its exact original balance.
    assert await refund_ai_credits(db_session, regular_user, reservation=res) is True

    after = (
        await db_session.execute(
            select(AICreditBalance).where(AICreditBalance.user_id == regular_user.id)
        )
    ).scalar_one()
    assert after.free_daily_remaining == 1
    assert after.tester_credits == 2
    assert after.subscription_credits == 3
    assert after.bonus_credits == 4
    assert after.paid_credits == 5
    assert after.purchased_credits == 6


@pytest.mark.asyncio
async def test_idempotent_reservation_settlement_and_insufficient_balance(
    db_session, regular_user
):
    balance = await get_or_refresh_credits(db_session, regular_user)
    balance.free_daily_remaining = 2
    balance.paid_credits = 0
    await db_session.commit()

    rem1, res1 = await reserve_ai_credits_detailed(
        db_session, regular_user, credit_cost=2, request_id="req-idem-1", reason="test_idem"
    )
    rem2, res2 = await reserve_ai_credits_detailed(
        db_session, regular_user, credit_cost=2, request_id="req-idem-1", reason="test_idem"
    )
    assert rem1 == 0
    assert rem2 == 0
    assert res1.id == res2.id

    await settle_credit_reservation(db_session, res1)
    # Duplicate settlement must remain a safe no-op.
    await settle_credit_reservation(db_session, res1)
    # Refunding an already settled reservation must return False.
    assert await refund_ai_credits(db_session, regular_user, reservation=res1) is False

    # Insufficient balance raises QuotaExceededError without negative values.
    with pytest.raises(QuotaExceededError):
        await reserve_ai_credits_detailed(
            db_session, regular_user, credit_cost=1, request_id="req-fail-1"
        )

    final = (
        await db_session.execute(
            select(AICreditBalance).where(AICreditBalance.user_id == regular_user.id)
        )
    ).scalar_one()
    assert final.free_daily_remaining == 0
    assert final.total_available == 0


@pytest.mark.asyncio
async def test_grant_idempotency_ledger_and_backward_compatible_out(db_session, regular_user):
    await get_or_refresh_credits(db_session, regular_user)
    await grant_credits_to_source(
        db_session,
        regular_user.id,
        source="tester",
        amount=100,
        reason="tester_monthly_grant:2026-12",
        idempotency_key="tester_grant:u1:2026-12",
    )
    # Repeating with the same idempotency key must NOT double-grant.
    balance = await grant_credits_to_source(
        db_session,
        regular_user.id,
        source="tester",
        amount=100,
        reason="tester_monthly_grant:2026-12",
        idempotency_key="tester_grant:u1:2026-12",
    )
    assert balance.tester_credits == 100
    assert balance.paid_credits == 0
    assert balance.purchased_credits == 0

    out = to_credit_balance_out(balance)
    assert out.tester_credits == 100
    assert out.purchased_credits == 0
    assert out.paid_credits == 0
    assert out.total_available == balance.free_daily_remaining + 100

    ledger_rows = (
        await db_session.execute(
            select(AICreditLedgerEntry).where(AICreditLedgerEntry.user_id == regular_user.id)
        )
    ).scalars().all()
    assert len(ledger_rows) == 1
    assert ledger_rows[0].credit_source == "tester"
    assert ledger_rows[0].amount == 100


@pytest.mark.asyncio
async def test_zero_cost_operation_does_not_deduct(db_session, regular_user):
    start = await get_or_refresh_credits(db_session, regular_user)
    start_total = start.total_available
    rem, res = await reserve_ai_credits_detailed(db_session, regular_user, credit_cost=0)
    assert rem == start_total
    assert res is None
