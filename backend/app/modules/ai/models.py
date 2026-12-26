"""AI credit balance and cost-controlled usage audit models."""

import uuid
from datetime import date

from sqlalchemy import Date, ForeignKey, Index, Integer, Numeric, String
from sqlalchemy.orm import Mapped, mapped_column

from app.shared.models import Base, TimestampMixin, UUIDPrimaryKeyMixin


class AICreditBalance(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Per-user AI credits (free daily allowance + purchased/bonus credits)."""

    __tablename__ = "ai_credit_balances"

    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"),
        unique=True,
        nullable=False,
        index=True,
    )
    free_daily_remaining: Mapped[int] = mapped_column(Integer, default=5, nullable=False)
    last_free_reset_date: Mapped[date] = mapped_column(Date, nullable=False)
    paid_credits: Mapped[int] = mapped_column(Integer, default=0, nullable=False)


class AIUsageLog(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """AI utility invocation audit log for cost & quota control (no prompt payload stored)."""

    __tablename__ = "ai_usage_logs"
    __table_args__ = (Index("ix_ai_usage_user_created", "user_id", "created_at"),)

    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    task_type: Mapped[str] = mapped_column(
        String(40), nullable=False
    )  # summarize | translate | grammar | caption | email_writer
    provider: Mapped[str] = mapped_column(String(40), nullable=False)
    model_name: Mapped[str] = mapped_column(String(80), nullable=False)
    input_chars: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    output_chars: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    credits_charged: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    writing_fingerprint: Mapped[str | None] = mapped_column(String(64), nullable=True)
    estimated_cost_usd: Mapped[float] = mapped_column(Numeric(10, 6), default=0.0, nullable=False)
