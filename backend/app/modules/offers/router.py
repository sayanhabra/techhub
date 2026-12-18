"""Public Offers & Recharge API routes."""

import uuid

from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.rate_limit import rate_limit
from app.modules.offers.schemas import OfferClickResponse, OfferOut
from app.modules.offers.service import list_active_offers, record_offer_click
from app.shared.schemas import PaginatedResponse

router = APIRouter(prefix="/offers", tags=["Offers & Recharge"])


@router.get("", response_model=PaginatedResponse[OfferOut])
async def get_offers(
    offer_type: str | None = Query(default=None, description="recharge|coupon|cashback|affiliate"),
    operator: str | None = Query(default=None, description="jio|airtel|vi|bsnl|general"),
    trending: bool = Query(default=False),
    limit: int = Query(default=20, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    db: AsyncSession = Depends(get_db),
) -> PaginatedResponse[OfferOut]:
    rows, total = await list_active_offers(
        db,
        offer_type=offer_type,
        operator=operator,
        trending_only=trending,
        limit=limit,
        offset=offset,
    )
    return PaginatedResponse(
        items=[OfferOut.model_validate(r) for r in rows],
        total=total,
        limit=limit,
        offset=offset,
    )


offer_click_limit = rate_limit("offer_click", lambda s: s.rate_limit_public_action_per_minute)


@router.post(
    "/{offer_id}/click",
    response_model=OfferClickResponse,
    dependencies=[Depends(offer_click_limit)],
)
async def click_offer(
    offer_id: uuid.UUID,
    db: AsyncSession = Depends(get_db),
) -> OfferClickResponse:
    """Increment offer click counter and return the verified external URL."""
    return await record_offer_click(db, offer_id)
