"""Authenticated API routes for Premium subscriptions and Google Play verification."""

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_request_settings
from app.core.database import get_db
from app.core.rate_limit import rate_limit
from app.core.security import get_current_user
from app.modules.auth.models import User

from .schemas import (
    CurrentSubscriptionOut,
    GooglePlayVerifyRequest,
    SubscriptionPlanOut,
    SubscriptionVerifyResponse,
)
from .service import (
    get_current_subscription_summary,
    list_subscription_plans,
    restore_google_play_subscription,
    verify_and_sync_google_play_subscription,
)

router = APIRouter(prefix="/subscriptions", tags=["Subscriptions"])
verify_rate_limit = rate_limit("subscription_verify", lambda s: s.rate_limit_auth_per_minute)


@router.get("/plans", response_model=list[SubscriptionPlanOut])
async def get_plans(
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> list[SubscriptionPlanOut]:
    """Return configured Premium monthly and yearly plan metadata (no hardcoded prices)."""
    return await list_subscription_plans(db, settings)


@router.get("/current", response_model=CurrentSubscriptionOut)
async def get_current_subscription(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> CurrentSubscriptionOut:
    """Return authoritative subscription status, entitlement, and wallet summary."""
    return await get_current_subscription_summary(db, current_user, settings)


@router.post(
    "/google-play/verify",
    response_model=SubscriptionVerifyResponse,
    dependencies=[Depends(verify_rate_limit)],
)
async def verify_google_play_purchase(
    payload: GooglePlayVerifyRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> SubscriptionVerifyResponse:
    """Verify a Google Play subscription purchase token server-side."""
    return await verify_and_sync_google_play_subscription(db, current_user, payload, settings)


@router.post(
    "/google-play/restore",
    response_model=SubscriptionVerifyResponse,
    dependencies=[Depends(verify_rate_limit)],
)
async def restore_google_play_purchase(
    payload: GooglePlayVerifyRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> SubscriptionVerifyResponse:
    """Restore an existing verified purchase token belonging to the authenticated user."""
    return await restore_google_play_subscription(db, current_user, payload, settings)
