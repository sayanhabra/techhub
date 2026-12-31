"""SQLAlchemy models for configurable AI credit packs and consumable purchases."""

import uuid
from datetime import datetime

from sqlalchemy import Boolean, DateTime, ForeignKey, Index, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column

from app.shared.models import Base, TimestampMixin, UUIDPrimaryKeyMixin


class CreditPack(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Server-authoritative consumable AI credit pack catalog (no hardcoded prices)."""

    __tablename__ = "credit_packs"

    code: Mapped[str] = mapped_column(String(64), unique=True, nullable=False, index=True)
    google_play_product_id: Mapped[str] = mapped_column(
        String(120), unique=True, nullable=False, index=True
    )
    display_name: Mapped[str] = mapped_column(String(120), nullable=False)
    description: Mapped[str] = mapped_column(Text, default="", nullable=False)
    credits: Mapped[int] = mapped_column(Integer, nullable=False)
    active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    sort_order: Mapped[int] = mapped_column(Integer, default=0, nullable=False)


class CreditPurchase(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Verified consumable credit purchase record (never exposes raw tokens)."""

    __tablename__ = "credit_purchases"
    __table_args__ = (
        Index("ix_credit_purchases_user_created", "user_id", "created_at"),
        Index("ix_credit_purchases_state", "purchase_state", "consumption_state"),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    pack_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("credit_packs.id", ondelete="RESTRICT"),
        nullable=False,
        index=True,
    )
    google_play_product_id: Mapped[str] = mapped_column(String(120), nullable=False)
    # google_play | mock
    provider: Mapped[str] = mapped_column(String(32), default="google_play", nullable=False)
    # SHA-256 hex digest for uniqueness & ownership (raw token never logged or exposed).
    purchase_token_hash: Mapped[str] = mapped_column(
        String(64), unique=True, nullable=False, index=True
    )
    purchase_token_encrypted: Mapped[str | None] = mapped_column(Text, nullable=True)
    purchase_token_key_id: Mapped[str | None] = mapped_column(String(32), nullable=True)
    external_order_id: Mapped[str | None] = mapped_column(String(160), nullable=True)
    # pending | purchased | canceled | revoked
    purchase_state: Mapped[str] = mapped_column(String(24), default="pending", nullable=False)
    acknowledgement_state: Mapped[str] = mapped_column(
        String(32), default="unknown", nullable=False
    )
    # not_consumed | consumed | consume_pending_retry
    consumption_state: Mapped[str] = mapped_column(
        String(32), default="not_consumed", nullable=False
    )
    granted_credits: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    purchased_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    verified_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    consumed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    revoked_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    last_error: Mapped[str | None] = mapped_column(String(240), nullable=True)
