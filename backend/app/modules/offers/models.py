"""Verified recharge, coupon, cashback, and affiliate offers model."""

from datetime import datetime

from sqlalchemy import Boolean, DateTime, Index, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column

from app.shared.models import Base, TimestampMixin, UUIDPrimaryKeyMixin


class Offer(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Curated recharge, coupon, cashback, or affiliate offer."""

    __tablename__ = "offers"
    __table_args__ = (Index("ix_offers_active_expiry", "is_active", "expires_at"),)

    title: Mapped[str] = mapped_column(String(180), nullable=False)
    description: Mapped[str] = mapped_column(Text, nullable=False)
    offer_type: Mapped[str] = mapped_column(
        String(32), index=True, nullable=False
    )  # recharge | coupon | cashback | affiliate
    operator: Mapped[str | None] = mapped_column(
        String(40), index=True, nullable=True
    )  # jio | airtel | vi | bsnl | general
    coupon_code: Mapped[str | None] = mapped_column(String(64), nullable=True)
    affiliate_url: Mapped[str] = mapped_column(String(500), nullable=False)
    source_name: Mapped[str] = mapped_column(String(100), nullable=False)
    badge_text: Mapped[str | None] = mapped_column(String(40), nullable=True)
    is_verified: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    is_trending: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    expires_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    click_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
