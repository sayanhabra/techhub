"""Authenticated API routes for AI credit packs, consumable recharge, and history."""

import uuid

from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_request_settings
from app.core.database import get_db
from app.core.rate_limit import rate_limit
from app.core.security import get_current_user
from app.modules.auth.models import User

from .schemas import (
    CreditPackOut,
    CreditPurchaseOut,
    CreditRechargeVerifyRequest,
    CreditRechargeVerifyResponse,
    PaginatedCreditHistoryOut,
    PaginatedPurchaseHistoryOut,
)
from .service import (
    list_credit_packs,
    list_user_credit_history,
    list_user_purchase_history,
    retry_consume_credit_purchase,
    verify_and_grant_credit_purchase,
)

router = APIRouter(prefix="/credits", tags=["AI Credit Recharge"])
verify_rate_limit = rate_limit("credit_recharge_verify", lambda s: s.rate_limit_auth_per_minute)


@router.get("/packs", response_model=list[CreditPackOut])
async def get_credit_packs(
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> list[CreditPackOut]:
    """Return active AI credit pack catalog metadata (prices come from Google Play)."""
    return await list_credit_packs(db, settings)


@router.post(
    "/google-play/verify",
    response_model=CreditRechargeVerifyResponse,
    dependencies=[Depends(verify_rate_limit)],
)
async def verify_credit_purchase(
    payload: CreditRechargeVerifyRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> CreditRechargeVerifyResponse:
    """Verify a Google Play consumable purchase token and grant credits idempotently."""
    return await verify_and_grant_credit_purchase(db, current_user, payload, settings)


@router.post(
    "/purchases/{purchase_id}/retry-consume",
    response_model=CreditPurchaseOut,
    dependencies=[Depends(verify_rate_limit)],
)
async def retry_consume(
    purchase_id: uuid.UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> CreditPurchaseOut:
    """Retry Google Play consumption for a pending purchase owned by the caller."""
    return await retry_consume_credit_purchase(db, current_user, purchase_id, settings)


@router.get("/purchases", response_model=PaginatedPurchaseHistoryOut)
async def get_purchase_history(
    limit: int = Query(default=20, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> PaginatedPurchaseHistoryOut:
    """Return paginated recharge purchase history for the authenticated user."""
    return await list_user_purchase_history(db, current_user.id, limit=limit, offset=offset)


@router.get("/history", response_model=PaginatedCreditHistoryOut)
async def get_credit_history(
    limit: int = Query(default=20, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> PaginatedCreditHistoryOut:
    """Return paginated unified AI credit ledger history for the authenticated user."""
    return await list_user_credit_history(db, current_user.id, limit=limit, offset=offset)
