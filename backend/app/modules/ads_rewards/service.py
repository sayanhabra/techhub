"""Server-authoritative rewarded ad attempt, quota, and SSV bonus-credit service."""

from __future__ import annotations

import uuid
from datetime import UTC, datetime, timedelta

from sqlalchemy import func, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings
from app.core.exceptions import (
    BadRequestError,
    ConflictError,
    ForbiddenError,
    NotFoundError,
    QuotaExceededError,
)
from app.modules.ai.service import grant_credits_to_source
from app.modules.auth.models import User
from app.modules.entitlements.service import has_effective_premium

from .models import AdRewardAttempt, AdRewardEvent
from .schemas import RewardAttemptOut, RewardPolicyOut


def _utc_day_bounds(now: datetime) -> tuple[datetime, datetime]:
    start = now.astimezone(UTC).replace(hour=0, minute=0, second=0, microsecond=0)
    return start, start + timedelta(days=1)


async def get_reward_policy(
    db: AsyncSession,
    user: User,
    settings: Settings,
    *,
    now: datetime | None = None,
) -> RewardPolicyOut:
    current = now or datetime.now(UTC)
    start, end = _utc_day_bounds(current)
    used = int(
        (
            await db.execute(
                select(func.count(AdRewardEvent.id)).where(
                    AdRewardEvent.user_id == user.id,
                    AdRewardEvent.status == "credited",
                    AdRewardEvent.created_at >= start,
                    AdRewardEvent.created_at < end,
                )
            )
        ).scalar_one()
        or 0
    )
    remaining = max(0, settings.ad_rewarded_daily_limit - used)
    return RewardPolicyOut(
        enabled=settings.ad_rewarded_enabled,
        reward_credit_amount=settings.ad_rewarded_credit_amount,
        daily_limit=settings.ad_rewarded_daily_limit,
        daily_credit_cap=settings.ad_rewarded_daily_credit_cap,
        used_today=used,
        remaining_today=remaining,
    )


async def create_reward_attempt(
    db: AsyncSession,
    user: User,
    settings: Settings,
    *,
    now: datetime | None = None,
) -> RewardAttemptOut:
    if not settings.ad_rewarded_enabled:
        raise BadRequestError("Rewarded ad credits are currently disabled.")
    if await has_effective_premium(db, user, settings):
        raise ForbiddenError("Rewarded ads are only available for eligible Free accounts.")
    current = now or datetime.now(UTC)
    policy = await get_reward_policy(db, user, settings, now=current)
    if policy.remaining_today <= 0:
        raise QuotaExceededError("Daily rewarded ad credit limit reached.")

    attempt = AdRewardAttempt(
        user_id=user.id,
        reward_type="ai_bonus_credits",
        expected_credit_amount=settings.ad_rewarded_credit_amount,
        status="pending",
        expires_at=current + timedelta(seconds=settings.ad_rewarded_attempt_ttl_seconds),
    )
    db.add(attempt)
    await db.commit()
    await db.refresh(attempt)
    return RewardAttemptOut.model_validate(attempt)


async def get_reward_attempt_status(
    db: AsyncSession,
    user: User,
    attempt_id: uuid.UUID,
) -> RewardAttemptOut:
    attempt = await db.get(AdRewardAttempt, attempt_id)
    if attempt is None or attempt.user_id != user.id:
        raise NotFoundError("Reward attempt not found.")
    return RewardAttemptOut.model_validate(attempt)


async def process_verified_ssv_reward(
    db: AsyncSession,
    *,
    attempt_id: uuid.UUID,
    verified_transaction_id: str,
    settings: Settings,
    now: datetime | None = None,
) -> dict[str, object]:
    """Grant bonus credits ONLY after verified AdMob SSV signature validation.

    Strictly never called from unverified Flutter `onUserEarnedReward` callbacks.
    """
    current = now or datetime.now(UTC)
    tx_id = verified_transaction_id.strip()
    if not tx_id:
        raise BadRequestError("Missing verified AdMob transaction ID.")

    existing = (
        await db.execute(
            select(AdRewardEvent).where(AdRewardEvent.verified_transaction_id == tx_id)
        )
    ).scalar_one_or_none()
    if existing is not None:
        return {"status": "duplicate", "credited": False, "transaction_id": tx_id}

    attempt = await db.get(AdRewardAttempt, attempt_id)
    if attempt is None:
        raise NotFoundError("Reward attempt not found.")
    if attempt.status != "pending":
        raise ConflictError("Reward attempt is no longer pending.")
    exp = (
        attempt.expires_at.replace(tzinfo=UTC)
        if attempt.expires_at.tzinfo is None
        else attempt.expires_at
    )
    if exp <= current:
        attempt.status = "expired"
        await db.commit()
        raise BadRequestError("Reward attempt has expired.")

    user = await db.get(User, attempt.user_id)
    if user is None:
        raise NotFoundError("User not found.")
    policy = await get_reward_policy(db, user, settings, now=current)
    if policy.remaining_today <= 0:
        attempt.status = "rejected"
        await db.commit()
        raise QuotaExceededError("Daily rewarded ad credit limit reached.")

    event = AdRewardEvent(
        verified_transaction_id=tx_id,
        reward_attempt_id=attempt.id,
        user_id=attempt.user_id,
        status="credited",
    )
    db.add(event)
    try:
        await db.flush()
    except IntegrityError:
        await db.rollback()
        return {"status": "duplicate", "credited": False, "transaction_id": tx_id}

    amount = int(attempt.expected_credit_amount)
    await grant_credits_to_source(
        db,
        attempt.user_id,
        source="bonus",
        amount=amount,
        reason=f"admob_reward_ssv:{attempt.id}",
        idempotency_key=f"ad_reward:{tx_id}",
        settings=settings,
    )
    attempt.status = "credited"
    attempt.verified_at = current
    await db.commit()
    return {
        "status": "credited",
        "credited": True,
        "amount": amount,
        "credit_source": "bonus",
        "transaction_id": tx_id,
    }
