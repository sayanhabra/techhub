"""Phase M.3.2 central entitlement unification tests across all 3 migrated modules."""

from datetime import UTC, datetime, timedelta
from uuid import uuid4

import pytest
from sqlalchemy import select

from app.core.config import Settings, get_settings
from app.core.exceptions import AppError, ForbiddenError
from app.modules.ai.models import AICreditLedgerEntry
from app.modules.ai.service import (
    get_or_refresh_credits,
    refund_ai_credits,
    reserve_ai_credits_detailed,
)
from app.modules.ai_productivity_lab.registry import ToolId
from app.modules.ai_productivity_lab.schemas import GenerateRequest
from app.modules.ai_productivity_lab.service import generate as productivity_generate
from app.modules.ai_writing_lab.policy import enforce_access
from app.modules.ai_writing_lab.schemas import WritingRequest
from app.modules.entitlements.models import InternalTester
from app.modules.entitlements.service import has_effective_premium, revoke_tester
from app.modules.media.models import MediaCategory, MediaItem
from app.modules.media.service import generate_media_download
from app.modules.subscriptions.models import SubscriptionPlan, UserSubscription
from app.modules.subscriptions.schemas import BillingPeriod, SubscriptionStatus


def _cfg(**overrides) -> Settings:
    base = get_settings()
    defaults = {
        "internal_tester_entitlements_enabled": True,
        "internal_tester_ai_monthly_credits": 200,
        "internal_tester_daily_ai_request_limit": 50,
        "internal_tester_default_expiry_days": 30,
    }
    defaults.update(overrides)
    return base.model_copy(update=defaults)


async def _make_plan(db_session, code: str) -> SubscriptionPlan:
    plan = SubscriptionPlan(
        code=code,
        display_name="Pro",
        billing_period=BillingPeriod.MONTHLY.value,
        monthly_ai_credits=200,
        active=True,
    )
    db_session.add(plan)
    await db_session.commit()
    await db_session.refresh(plan)
    return plan


async def _make_sub(
    db_session, user_id, plan_id, *, status: str, period_end: datetime
) -> UserSubscription:
    sub = UserSubscription(
        user_id=user_id,
        plan_id=plan_id,
        status=status,
        provider="manual_test",
        current_period_start=datetime.now(UTC) - timedelta(days=1),
        current_period_end=period_end,
        auto_renewing=status == SubscriptionStatus.ACTIVE.value,
    )
    db_session.add(sub)
    await db_session.commit()
    await db_session.refresh(sub)
    return sub


@pytest.mark.asyncio
async def test_has_effective_premium_matrix(db_session, regular_user, admin_user):
    cfg = _cfg()
    now = datetime.now(UTC)
    future = now + timedelta(days=14)
    past = now - timedelta(days=1)

    # Free user
    assert await has_effective_premium(db_session, regular_user, cfg) is False

    # Active tester
    tester = InternalTester(
        user_id=regular_user.id,
        enabled=True,
        expires_at=future,
        ai_credit_allowance=200,
        created_by=admin_user.id,
    )
    db_session.add(tester)
    await db_session.commit()
    await db_session.refresh(tester)
    assert await has_effective_premium(db_session, regular_user, cfg) is True

    # Revoked tester without subscription
    await revoke_tester(db_session, tester.id)
    assert await has_effective_premium(db_session, regular_user, cfg) is False

    # Active subscription (even with user.is_premium=False)
    plan = await _make_plan(db_session, "m32_matrix")
    sub = await _make_sub(db_session, regular_user.id, plan.id, status="active", period_end=future)
    assert await has_effective_premium(db_session, regular_user, cfg) is True

    # Cancelled but unexpired
    sub.status = SubscriptionStatus.CANCELLED.value
    sub.current_period_end = future
    await db_session.commit()
    assert await has_effective_premium(db_session, regular_user, cfg) is True

    # Expired subscription (even with purchased credits present)
    bal = await get_or_refresh_credits(db_session, regular_user)
    bal.purchased_credits = 15
    sub.status = SubscriptionStatus.EXPIRED.value
    sub.current_period_end = past
    await db_session.commit()
    assert await has_effective_premium(db_session, regular_user, cfg) is False
    assert bal.purchased_credits == 15

    # Revoked subscription
    sub.status = SubscriptionStatus.REVOKED.value
    sub.current_period_end = future
    await db_session.commit()
    assert await has_effective_premium(db_session, regular_user, cfg) is False

    # Legacy is_premium compatibility
    regular_user.is_premium = True
    await db_session.commit()
    assert await has_effective_premium(db_session, regular_user, cfg) is True


@pytest.mark.asyncio
async def test_media_download_uses_central_entitlements(db_session, regular_user, admin_user):
    cat = MediaCategory(
        slug="m32-wallpapers",
        name="Wallpapers",
        media_type="wallpaper",
        sort_order=1,
        is_active=True,
    )
    db_session.add(cat)
    await db_session.commit()
    await db_session.refresh(cat)

    item = MediaItem(
        category_id=cat.id,
        title="Pro Wallpaper",
        media_type="wallpaper",
        mime_type="image/png",
        file_size_bytes=1024,
        license_type="proprietary",
        s3_object_key="wallpapers/pro.png",
        is_premium=True,
        is_active=True,
    )
    db_session.add(item)
    await db_session.commit()
    await db_session.refresh(item)

    # Free user denied
    with pytest.raises(ForbiddenError):
        await generate_media_download(db_session, item.id, user=regular_user)

    # Active subscriber (is_premium=False) allowed
    plan = await _make_plan(db_session, "m32_media")
    await _make_sub(
        db_session,
        regular_user.id,
        plan.id,
        status="active",
        period_end=datetime.now(UTC) + timedelta(days=10),
    )
    dl = await generate_media_download(db_session, item.id, user=regular_user)
    assert dl.item_id == item.id

    # Admin still allowed
    dl_admin = await generate_media_download(db_session, item.id, user=admin_user)
    assert dl_admin.item_id == item.id


@pytest.mark.asyncio
async def test_writing_lab_policy_respects_subscription_via_central_helper(
    db_session, regular_user
):
    cfg = _cfg(ai_writing_premium_options={"content_writer:length:long"})
    req = WritingRequest(
        tool_id="content_writer",
        input_text="Write a detailed overview of clean architecture.",
        length="long",
        tone="professional",
        language="en",
        request_id=str(uuid4()),
    )

    # Free user denied
    with pytest.raises(AppError) as exc:
        enforce_access(
            cfg,
            regular_user,
            req,
            has_premium=await has_effective_premium(db_session, regular_user, cfg),
        )
    assert exc.value.code == "PREMIUM_REQUIRED"

    # Active subscriber (is_premium=False) allowed
    plan = await _make_plan(db_session, "m32_writing")
    await _make_sub(
        db_session,
        regular_user.id,
        plan.id,
        status="active",
        period_end=datetime.now(UTC) + timedelta(days=10),
    )
    enforce_access(
        cfg,
        regular_user,
        req,
        has_premium=await has_effective_premium(db_session, regular_user, cfg),
    )


@pytest.mark.asyncio
async def test_productivity_lab_premium_gate_denies_free_user(db_session, regular_user):
    cfg = _cfg(
        ai_productivity_enabled=True,
        ai_productivity_premium_tools={ToolId.PROJECT_PLANNER.value},
    )
    body = GenerateRequest(
        tool_id=ToolId.PROJECT_PLANNER,
        language="en",
        request_id=str(uuid4()),
        expected_credits=3,
        inputs={
            "name": "Mobile Utility Launch",
            "objective": "Ship v1 cleanly",
            "scope": "Core offline tools",
            "team": 2,
            "deadline": "2027-02-01",
            "resources": "Existing CI and Flutter SDK",
        },
    )
    with pytest.raises(ForbiddenError):
        await productivity_generate(db_session, regular_user, cfg, body)


@pytest.mark.asyncio
async def test_skipped_expired_refund_metadata_records_original_amount(db_session, regular_user):
    balance = await get_or_refresh_credits(db_session, regular_user)
    _, res = await reserve_ai_credits_detailed(
        db_session, regular_user, credit_cost=2, request_id="m32-skipped-meta"
    )
    assert res is not None
    res.created_at = datetime.now(UTC) - timedelta(days=1)
    balance.last_free_reset_date = datetime.now(UTC).date() - timedelta(days=1)
    await db_session.commit()
    await get_or_refresh_credits(db_session, regular_user)

    assert await refund_ai_credits(db_session, regular_user, reservation=res) is True
    entry = (
        await db_session.execute(
            select(AICreditLedgerEntry).where(
                AICreditLedgerEntry.reservation_id == res.id,
                AICreditLedgerEntry.transaction_type == "refund",
            )
        )
    ).scalar_one()
    assert entry.status == "skipped_expired"
    assert entry.amount == 0
    assert "orig=2" in entry.reason
