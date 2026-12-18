"""Offers and recharge schemas."""

import uuid
from datetime import datetime
from typing import Literal

from pydantic import Field, HttpUrl

from app.shared.schemas import APIModel


class OfferOut(APIModel):
    id: uuid.UUID
    title: str
    description: str
    offer_type: str
    operator: str | None = None
    coupon_code: str | None = None
    affiliate_url: str
    source_name: str
    badge_text: str | None = None
    is_verified: bool
    is_trending: bool
    expires_at: datetime | None = None
    click_count: int


class OfferCreate(APIModel):
    title: str = Field(min_length=3, max_length=180)
    description: str = Field(min_length=5, max_length=2000)
    offer_type: Literal["recharge", "coupon", "cashback", "affiliate"]
    operator: str | None = Field(default=None, max_length=40)
    coupon_code: str | None = Field(default=None, max_length=64)
    affiliate_url: HttpUrl
    source_name: str = Field(min_length=2, max_length=100)
    badge_text: str | None = Field(default=None, max_length=40)
    is_verified: bool = True
    is_trending: bool = False
    is_active: bool = True
    expires_at: datetime | None = None


class OfferClickResponse(APIModel):
    offer_id: uuid.UUID
    redirect_url: str
    click_count: int
