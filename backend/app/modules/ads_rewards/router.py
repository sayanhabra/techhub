"""Authenticated API routes for rewarded ad policy and server-bound attempts."""

import uuid

from fastapi import APIRouter, Depends, Request
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_request_settings
from app.core.database import get_db
from app.core.exceptions import BadRequestError
from app.core.rate_limit import rate_limit
from app.core.security import get_current_user
from app.modules.auth.models import User

from .schemas import RewardAttemptOut, RewardPolicyOut
from .service import (
    create_reward_attempt,
    get_reward_attempt_status,
    get_reward_policy,
    process_verified_ssv_reward,
)
from .ssv import verify_admob_ssv_query

router = APIRouter(prefix="/ads", tags=["Ads Rewards"])
attempt_rate_limit = rate_limit("ad_reward_attempt", lambda s: s.rate_limit_auth_per_minute)


@router.get("/reward-policy", response_model=RewardPolicyOut)
async def reward_policy(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> RewardPolicyOut:
    return await get_reward_policy(db, current_user, settings)


@router.post(
    "/reward-attempts",
    response_model=RewardAttemptOut,
    dependencies=[Depends(attempt_rate_limit)],
)
async def start_reward_attempt(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> RewardAttemptOut:
    return await create_reward_attempt(db, current_user, settings)


@router.get("/reward-status/{attempt_id}", response_model=RewardAttemptOut)
async def reward_status(
    attempt_id: uuid.UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> RewardAttemptOut:
    return await get_reward_attempt_status(db, current_user, attempt_id)


@router.get("/ssv/callback")
async def admob_ssv_callback(
    request: Request,
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> dict[str, object]:
    """Public AdMob SSV callback protected strictly by Google ECDSA signature verification."""
    if not settings.ad_rewarded_enabled:
        raise BadRequestError("Rewarded ad SSV is currently disabled.")
    verified = await verify_admob_ssv_query(request.url.query)
    try:
        attempt_id = uuid.UUID(verified.custom_data)
    except ValueError as exc:
        raise BadRequestError("Invalid reward attempt identifier in custom_data.") from exc
    return await process_verified_ssv_reward(
        db,
        attempt_id=attempt_id,
        verified_transaction_id=verified.transaction_id,
        settings=settings,
    )
