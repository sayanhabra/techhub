"""Models for server-verified rewarded ad attempts and SSV events."""

import uuid
from datetime import datetime

from sqlalchemy import DateTime, ForeignKey, Index, Integer, String
from sqlalchemy.orm import Mapped, mapped_column

from app.shared.models import Base, TimestampMixin, UUIDPrimaryKeyMixin


class AdRewardAttempt(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Server-created attempt binding a rewarded ad watch to an authenticated user."""

    __tablename__ = "ad_reward_attempts"
    __table_args__ = (Index("ix_ad_reward_attempts_user_created", "user_id", "created_at"),)

    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True
    )
    reward_type: Mapped[str] = mapped_column(String(32), default="ai_bonus_credits", nullable=False)
    expected_credit_amount: Mapped[int] = mapped_column(Integer, nullable=False)
    # pending | credited | expired | rejected
    status: Mapped[str] = mapped_column(String(24), default="pending", nullable=False)
    expires_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), nullable=False)
    verified_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)


class AdRewardEvent(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Deduplicated AdMob SSV callback event keyed by Google transaction_id."""

    __tablename__ = "ad_reward_events"

    verified_transaction_id: Mapped[str] = mapped_column(
        String(160), unique=True, nullable=False, index=True
    )
    reward_attempt_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("ad_reward_attempts.id", ondelete="CASCADE"), nullable=False, index=True
    )
    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True
    )
    status: Mapped[str] = mapped_column(String(24), default="credited", nullable=False)
