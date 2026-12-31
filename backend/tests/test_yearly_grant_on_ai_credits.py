"""Regression test: yearly subscription monthly credits apply on direct AI credits reads."""

from datetime import UTC, datetime

import pytest

from app.core.config import Settings
from app.modules.ai.service import get_or_refresh_credits
from app.modules.subscriptions.models import UserSubscription
from app.modules.subscriptions.service import (
    ensure_default_plans,
    grant_due_monthly_subscription_credits,
)


@pytest.mark.asyncio
async def test_yearly_subscriber_gets_monthly_credits_without_opening_subscription_screen(
    db_session, regular_user
):
    cfg = Settings(
        _env_file=None,
        environment="test",
        jwt_secret_key="test-suite-secret-key-at-least-32-bytes-long",
        database_url="sqlite+aiosqlite:///:memory:",
        ai_provider="stub",
        google_play_subscription_provider="mock",
        premium_yearly_monthly_ai_credits=100,
    )
    plans = await ensure_default_plans(db_session, cfg)
    yearly = next(p for p in plans if p.code == "premium_yearly")
    sub = UserSubscription(
        user_id=regular_user.id,
        plan_id=yearly.id,
        status="active",
        provider="mock",
        current_period_start=datetime(2026, 12, 1, tzinfo=UTC),
        current_period_end=datetime(2027, 12, 1, tzinfo=UTC),
        auto_renewing=True,
    )
    db_session.add(sub)
    await db_session.commit()

    # Calling grant_due_monthly_subscription_credits directly (as /ai/credits & reserve do)
    # grants 100 once and never duplicates.
    g1 = await grant_due_monthly_subscription_credits(
        db_session, regular_user.id, cfg, now=datetime(2027, 1, 15, tzinfo=UTC)
    )
    g2 = await grant_due_monthly_subscription_credits(
        db_session, regular_user.id, cfg, now=datetime(2027, 1, 20, tzinfo=UTC)
    )
    assert g1 is not None and g1.credits_granted == 100
    assert g2 is not None and g2.already_granted is True and g2.credits_granted == 0

    bal = await get_or_refresh_credits(db_session, regular_user, settings=cfg)
    assert bal.subscription_credits == 100
    assert bal.purchased_credits == 0
