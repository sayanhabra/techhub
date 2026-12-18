"""Offers & recharge service."""

import uuid
from datetime import UTC, datetime

from sqlalchemy import func, or_, select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.exceptions import NotFoundError
from app.modules.offers.models import Offer
from app.modules.offers.schemas import OfferClickResponse, OfferCreate


async def list_active_offers(
    db: AsyncSession,
    *,
    offer_type: str | None = None,
    operator: str | None = None,
    trending_only: bool = False,
    limit: int = 20,
    offset: int = 0,
) -> tuple[list[Offer], int]:
    now = datetime.now(UTC)
    conditions = [
        Offer.is_active.is_(True),
        or_(Offer.expires_at.is_(None), Offer.expires_at > now),
    ]
    if offer_type:
        conditions.append(Offer.offer_type == offer_type)
    if operator:
        conditions.append(Offer.operator == operator.lower())
    if trending_only:
        conditions.append(Offer.is_trending.is_(True))

    total = int(
        (await db.execute(select(func.count(Offer.id)).where(*conditions))).scalar_one() or 0
    )
    rows = (
        (
            await db.execute(
                select(Offer)
                .where(*conditions)
                .order_by(Offer.is_trending.desc(), Offer.created_at.desc())
                .limit(limit)
                .offset(offset)
            )
        )
        .scalars()
        .all()
    )
    return list(rows), total


async def record_offer_click(db: AsyncSession, offer_id: uuid.UUID) -> OfferClickResponse:
    offer = await db.get(Offer, offer_id)
    if offer is None or not offer.is_active:
        raise NotFoundError("Offer not found or expired")
    if offer.expires_at is not None:
        exp = offer.expires_at
        if exp.tzinfo is None:
            exp = exp.replace(tzinfo=UTC)
        if exp <= datetime.now(UTC):
            raise NotFoundError("Offer has expired")

    new_count = (
        await db.execute(
            update(Offer)
            .where(Offer.id == offer_id)
            .values(click_count=Offer.click_count + 1)
            .returning(Offer.click_count)
        )
    ).scalar_one()
    await db.commit()
    return OfferClickResponse(
        offer_id=offer.id,
        redirect_url=offer.affiliate_url,
        click_count=int(new_count),
    )


async def create_offer(db: AsyncSession, payload: OfferCreate) -> Offer:
    data = payload.model_dump()
    data["affiliate_url"] = str(payload.affiliate_url)
    if data["operator"]:
        data["operator"] = data["operator"].strip().lower()
    offer = Offer(**data)
    db.add(offer)
    await db.commit()
    await db.refresh(offer)
    return offer
