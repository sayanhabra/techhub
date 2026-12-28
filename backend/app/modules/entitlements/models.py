"""Database-backed Internal Tester authorization model."""

import uuid
from datetime import datetime

from sqlalchemy import Boolean, DateTime, ForeignKey, Index, Integer, String
from sqlalchemy.orm import Mapped, mapped_column

from app.shared.models import Base, TimestampMixin, UUIDPrimaryKeyMixin


class InternalTester(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Explicitly authorized internal tester account (never granted by client flags)."""

    __tablename__ = "internal_testers"
    __table_args__ = (
        Index("ix_internal_testers_active", "enabled", "revoked_at", "expires_at"),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"),
        unique=True,
        nullable=False,
        index=True,
    )
    enabled: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    expires_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    ai_credit_allowance: Mapped[int] = mapped_column(Integer, default=100, nullable=False)
    # Tracks YYYY-MM of the most recent idempotent monthly grant to avoid double grants.
    last_grant_month: Mapped[str | None] = mapped_column(String(7), nullable=True)
    revoked_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    created_by: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True,
    )
