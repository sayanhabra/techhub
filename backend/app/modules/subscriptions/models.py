"""Premium subscription plans and user subscription lifecycle models."""

import uuid
from datetime import datetime

from sqlalchemy import Boolean, DateTime, ForeignKey, Index, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column

from app.shared.models import Base, TimestampMixin, UUIDPrimaryKeyMixin


class SubscriptionPlan(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Configurable subscription plan catalog (no hardcoded commercial prices)."""

    __tablename__ = "subscription_plans"

    code: Mapped[str] = mapped_column(String(64), unique=True, nullable=False, index=True)
    display_name: Mapped[str] = mapped_column(String(120), nullable=False)
    description: Mapped[str] = mapped_column(Text, default="", nullable=False)
    monthly_ai_credits: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    # monthly | yearly
    billing_period: Mapped[str] = mapped_column(String(20), default="monthly", nullable=False)
    google_play_product_id: Mapped[str | None] = mapped_column(
        String(120), unique=True, nullable=True
    )
    base_plan_id: Mapped[str | None] = mapped_column(String(64), nullable=True)
    active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)


class UserSubscription(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Server-authoritative user subscription record (no raw payment credentials stored)."""

    __tablename__ = "user_subscriptions"
    __table_args__ = (
        Index("ix_user_subs_user_status", "user_id", "status"),
        Index("ix_user_subs_period_end", "current_period_end"),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    plan_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("subscription_plans.id", ondelete="RESTRICT"),
        nullable=False,
        index=True,
    )
    # pending | active | grace_period | account_hold | paused | cancelled | expired | revoked
    status: Mapped[str] = mapped_column(String(24), default="pending", nullable=False)
    # google_play | mock | manual_test
    provider: Mapped[str] = mapped_column(String(32), default="google_play", nullable=False)
    google_play_product_id: Mapped[str | None] = mapped_column(String(120), nullable=True)
    base_plan_id: Mapped[str | None] = mapped_column(String(64), nullable=True)
    # SHA-256 hex digest of purchase token (raw token never logged or exposed in APIs).
    purchase_token_hash: Mapped[str | None] = mapped_column(
        String(64), unique=True, nullable=True, index=True
    )
    # Optional Fernet-encrypted token for server-only re-verification / RTDN (never serialized).
    purchase_token_encrypted: Mapped[str | None] = mapped_column(Text, nullable=True)
    purchase_token_key_id: Mapped[str | None] = mapped_column(String(32), nullable=True)
    provider_subscription_reference: Mapped[str | None] = mapped_column(
        String(160), unique=True, nullable=True
    )
    external_order_id: Mapped[str | None] = mapped_column(String(160), nullable=True)
    acknowledgement_state: Mapped[str] = mapped_column(
        String(32), default="unknown", nullable=False
    )
    last_verified_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
    current_period_start: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
    current_period_end: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
    auto_renewing: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    cancelled_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    # Tracks the last billing period key granted credits to guarantee one grant per period.
    last_grant_period_key: Mapped[str | None] = mapped_column(String(64), nullable=True)
