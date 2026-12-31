"""AI credit balance, source-aware reservation, ledger, and usage audit models."""

import uuid
from datetime import date, datetime

from sqlalchemy import JSON, Date, DateTime, ForeignKey, Index, Integer, Numeric, String
from sqlalchemy.orm import Mapped, mapped_column

from app.shared.models import Base, TimestampMixin, UUIDPrimaryKeyMixin


class AICreditBalance(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Per-user unified AI credit wallet with separate source-aware buckets.

    `paid_credits` is preserved as the legacy unattributed balance from before
    migration `0010_unified_credit_wallet` so historical balances are never
    misclassified as purchased credits without evidence.
    """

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
    subscription_credits: Mapped[int] = mapped_column(
        Integer, default=0, server_default="0", nullable=False
    )
    tester_credits: Mapped[int] = mapped_column(
        Integer, default=0, server_default="0", nullable=False
    )
    bonus_credits: Mapped[int] = mapped_column(
        Integer, default=0, server_default="0", nullable=False
    )
    purchased_credits: Mapped[int] = mapped_column(
        Integer, default=0, server_default="0", nullable=False
    )

    @property
    def total_available(self) -> int:
        return max(
            0,
            self.free_daily_remaining
            + self.tester_credits
            + self.subscription_credits
            + self.bonus_credits
            + self.paid_credits
            + self.purchased_credits,
        )


class AICreditReservation(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Tracks exact per-source credit allocations for atomic reserve/settle/refund."""

    __tablename__ = "ai_credit_reservations"
    __table_args__ = (Index("ix_ai_res_user_status", "user_id", "status"),)

    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    request_id: Mapped[str | None] = mapped_column(String(120), unique=True, nullable=True)
    credit_cost: Mapped[int] = mapped_column(Integer, nullable=False)
    # reserved | settled | refunded | cancelled
    status: Mapped[str] = mapped_column(String(20), default="reserved", nullable=False)
    # Exact deducted amount per source, e.g. {"free": 1, "tester": 1}.
    source_allocations_json: Mapped[dict[str, int]] = mapped_column(JSON, nullable=False)
    reason: Mapped[str] = mapped_column(String(80), default="ai_generation", nullable=False)
    resolved_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)


class AICreditLedgerEntry(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Append-only source-aware credit ledger (never stores prompts or payment secrets)."""

    __tablename__ = "ai_credit_ledger"
    __table_args__ = (Index("ix_ai_ledger_user_created", "user_id", "created_at"),)

    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    reservation_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("ai_credit_reservations.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )
    # allocation | reservation | deduction | settlement | refund
    # expiration | manual_adjustment | purchase_grant
    transaction_type: Mapped[str] = mapped_column(String(32), nullable=False)
    # free | tester | subscription | bonus | legacy_paid | purchased
    credit_source: Mapped[str] = mapped_column(String(24), nullable=False)
    amount: Mapped[int] = mapped_column(Integer, nullable=False)
    balance_before: Mapped[int] = mapped_column(Integer, nullable=False)
    balance_after: Mapped[int] = mapped_column(Integer, nullable=False)
    idempotency_key: Mapped[str | None] = mapped_column(String(140), unique=True, nullable=True)
    status: Mapped[str] = mapped_column(String(20), default="completed", nullable=False)
    reason: Mapped[str] = mapped_column(String(120), default="", nullable=False)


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
