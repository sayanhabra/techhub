"""SQLAlchemy 2.0 models for the TechHub+ DailyVibe module."""

import uuid
from datetime import datetime

from sqlalchemy import (
    Boolean,
    CheckConstraint,
    DateTime,
    ForeignKey,
    Index,
    Integer,
    Numeric,
    String,
    Text,
    UniqueConstraint,
)
from sqlalchemy.orm import Mapped, mapped_column

from app.shared.models import Base, JSONBType, TimestampMixin, UUIDPrimaryKeyMixin


class QuoteCategory(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Localized DailyVibe quote category taxonomy (10 core MVP categories)."""

    __tablename__ = "quote_categories"

    slug: Mapped[str] = mapped_column(String(40), unique=True, index=True, nullable=False)
    name_en: Mapped[str] = mapped_column(String(80), nullable=False)
    name_bn: Mapped[str] = mapped_column(String(80), nullable=False)
    name_hi: Mapped[str] = mapped_column(String(80), nullable=False)
    description: Mapped[str | None] = mapped_column(String(240), nullable=True)
    icon_name: Mapped[str] = mapped_column(String(64), default="format_quote", nullable=False)
    accent_hex: Mapped[str] = mapped_column(String(16), default="#2563EB", nullable=False)
    sort_order: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False, index=True)


class Quote(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """DailyVibe quote record with normalized content hash for deduplication."""

    __tablename__ = "quotes"
    __table_args__ = (
        UniqueConstraint("language", "content_hash", name="uq_quotes_language_content_hash"),
        Index("ix_quotes_feed_lookup", "publication_status", "language", "category_slug", "published_at"),
        CheckConstraint("language IN ('en', 'bn', 'hi')", name="ck_quotes_language"),
        CheckConstraint(
            "publication_status IN ('draft', 'pending_review', 'approved', 'rejected', 'published', 'archived', 'flagged')",
            name="ck_quotes_publication_status",
        ),
        CheckConstraint(
            "moderation_status IN ('clean', 'flagged', 'rejected')",
            name="ck_quotes_moderation_status",
        ),
        CheckConstraint(
            "source_type IN ('seed', 'editorial', 'ai_generated', 'community')",
            name="ck_quotes_source_type",
        ),
    )

    text: Mapped[str] = mapped_column(Text, nullable=False)
    language: Mapped[str] = mapped_column(String(8), nullable=False, index=True)
    category_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("quote_categories.id", ondelete="RESTRICT"),
        nullable=False,
        index=True,
    )
    category_slug: Mapped[str] = mapped_column(String(40), nullable=False, index=True)
    tone: Mapped[str] = mapped_column(String(32), default="inspiring", nullable=False, index=True)
    author_name: Mapped[str | None] = mapped_column(String(120), nullable=True)
    source_type: Mapped[str] = mapped_column(String(24), default="seed", nullable=False)
    publication_status: Mapped[str] = mapped_column(
        String(24), default="published", nullable=False, index=True
    )
    moderation_status: Mapped[str] = mapped_column(
        String(24), default="clean", nullable=False, index=True
    )
    moderation_flags_json: Mapped[list[str]] = mapped_column(
        JSONBType, default=list, nullable=False
    )
    reviewed_by_user_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True,
    )
    reviewed_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
    content_hash: Mapped[str] = mapped_column(String(64), nullable=False, index=True)
    published_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True, index=True
    )


class QuotePreference(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Optional server-side DailyVibe preference record (MVP keeps sync disabled)."""

    __tablename__ = "quote_preferences"
    __table_args__ = (
        CheckConstraint(
            "preferred_language IN ('en', 'bn', 'hi')",
            name="ck_quote_preferences_language",
        ),
        CheckConstraint(
            "notification_hour >= 0 AND notification_hour <= 23",
            name="ck_quote_preferences_hour",
        ),
        CheckConstraint(
            "notification_minute >= 0 AND notification_minute <= 59",
            name="ck_quote_preferences_minute",
        ),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"),
        unique=True,
        nullable=False,
        index=True,
    )
    preferred_language: Mapped[str] = mapped_column(String(8), default="en", nullable=False)
    selected_categories_json: Mapped[list[str]] = mapped_column(
        JSONBType, default=list, nullable=False
    )
    daily_notification_enabled: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    notification_hour: Mapped[int] = mapped_column(Integer, default=8, nullable=False)
    notification_minute: Mapped[int] = mapped_column(Integer, default=0, nullable=False)


class QuoteReport(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """User-submitted content quality/safety report for a DailyVibe quote."""

    __tablename__ = "quote_reports"
    __table_args__ = (
        Index("ix_quote_reports_status_created", "status", "created_at"),
        CheckConstraint(
            "reason IN ('inappropriate', 'misattributed', 'spam', 'offensive', 'copyright', 'other')",
            name="ck_quote_reports_reason",
        ),
        CheckConstraint(
            "status IN ('open', 'reviewed', 'resolved', 'dismissed')",
            name="ck_quote_reports_status",
        ),
    )

    quote_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("quotes.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    reporter_user_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )
    reason: Mapped[str] = mapped_column(String(32), nullable=False)
    details: Mapped[str | None] = mapped_column(String(500), nullable=True)
    status: Mapped[str] = mapped_column(String(24), default="open", nullable=False, index=True)


class QuoteGenerationJob(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Audit record for custom AI quote generation jobs (no private prompt text persisted)."""

    __tablename__ = "quote_generation_jobs"
    __table_args__ = (
        Index("ix_quote_gen_jobs_user_created", "user_id", "created_at"),
        UniqueConstraint("user_id", "idempotency_key", name="uq_quote_gen_user_idempotency"),
        CheckConstraint(
            "language IN ('en', 'bn', 'hi')",
            name="ck_quote_gen_jobs_language",
        ),
        CheckConstraint(
            "status IN ('pending', 'completed', 'failed', 'cancelled')",
            name="ck_quote_gen_jobs_status",
        ),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    idempotency_key: Mapped[str | None] = mapped_column(String(80), nullable=True, index=True)
    language: Mapped[str] = mapped_column(String(8), nullable=False)
    category_slug: Mapped[str] = mapped_column(String(40), nullable=False)
    tone: Mapped[str] = mapped_column(String(32), nullable=False)
    quote_length: Mapped[str] = mapped_column(String(16), default="medium", nullable=False)
    status: Mapped[str] = mapped_column(String(24), default="pending", nullable=False)
    provider: Mapped[str | None] = mapped_column(String(40), nullable=True)
    model_name: Mapped[str | None] = mapped_column(String(80), nullable=True)
    tokens_used: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    estimated_cost_usd: Mapped[float] = mapped_column(
        Numeric(10, 6), default=0.0, nullable=False
    )
    retry_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    credits_charged: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    prompt_chars: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    result_quote_id: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("quotes.id", ondelete="SET NULL"),
        nullable=True,
    )
    error_code: Mapped[str | None] = mapped_column(String(64), nullable=True)
