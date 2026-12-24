"""Create DailyVibe tables: quote_categories, quotes, quote_preferences, quote_reports, quote_generation_jobs.

Revision ID: 0005_daily_vibe_foundation
Revises: 0004_guides_multilingual_and_progress
Create Date: 2026-12-24 13:16:00
"""

from collections.abc import Sequence

import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

from alembic import op

revision: str = "0005_daily_vibe_foundation"
down_revision: str | Sequence[str] | None = "0004_guides_multilingual_and_progress"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None

JSONB_TYPE = postgresql.JSONB(astext_type=sa.Text()).with_variant(sa.JSON(), "sqlite")


def upgrade() -> None:
    op.create_table(
        "quote_categories",
        sa.Column("id", sa.Uuid(as_uuid=True), primary_key=True),
        sa.Column("slug", sa.String(40), nullable=False, unique=True),
        sa.Column("name_en", sa.String(80), nullable=False),
        sa.Column("name_bn", sa.String(80), nullable=False),
        sa.Column("name_hi", sa.String(80), nullable=False),
        sa.Column("description", sa.String(240), nullable=True),
        sa.Column("icon_name", sa.String(64), nullable=False, server_default="format_quote"),
        sa.Column("accent_hex", sa.String(16), nullable=False, server_default="#2563EB"),
        sa.Column("sort_order", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("is_active", sa.Boolean(), nullable=False, server_default=sa.true()),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index("ix_quote_categories_slug", "quote_categories", ["slug"])
    op.create_index("ix_quote_categories_is_active", "quote_categories", ["is_active"])

    op.create_table(
        "quotes",
        sa.Column("id", sa.Uuid(as_uuid=True), primary_key=True),
        sa.Column("text", sa.Text(), nullable=False),
        sa.Column("language", sa.String(8), nullable=False),
        sa.Column(
            "category_id",
            sa.Uuid(as_uuid=True),
            sa.ForeignKey("quote_categories.id", ondelete="RESTRICT"),
            nullable=False,
        ),
        sa.Column("category_slug", sa.String(40), nullable=False),
        sa.Column("tone", sa.String(32), nullable=False, server_default="inspiring"),
        sa.Column("author_name", sa.String(120), nullable=True),
        sa.Column("source_type", sa.String(24), nullable=False, server_default="seed"),
        sa.Column("publication_status", sa.String(24), nullable=False, server_default="published"),
        sa.Column("content_hash", sa.String(64), nullable=False),
        sa.Column("published_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
        sa.UniqueConstraint("language", "content_hash", name="uq_quotes_language_content_hash"),
        sa.CheckConstraint("language IN ('en', 'bn', 'hi')", name="ck_quotes_language"),
        sa.CheckConstraint(
            "publication_status IN ('draft', 'published', 'archived', 'flagged')",
            name="ck_quotes_publication_status",
        ),
        sa.CheckConstraint(
            "source_type IN ('seed', 'editorial', 'ai_generated', 'community')",
            name="ck_quotes_source_type",
        ),
    )
    op.create_index("ix_quotes_language", "quotes", ["language"])
    op.create_index("ix_quotes_category_id", "quotes", ["category_id"])
    op.create_index("ix_quotes_category_slug", "quotes", ["category_slug"])
    op.create_index("ix_quotes_tone", "quotes", ["tone"])
    op.create_index("ix_quotes_publication_status", "quotes", ["publication_status"])
    op.create_index("ix_quotes_content_hash", "quotes", ["content_hash"])
    op.create_index("ix_quotes_published_at", "quotes", ["published_at"])
    op.create_index(
        "ix_quotes_feed_lookup",
        "quotes",
        ["publication_status", "language", "category_slug", "published_at"],
    )

    op.create_table(
        "quote_preferences",
        sa.Column("id", sa.Uuid(as_uuid=True), primary_key=True),
        sa.Column(
            "user_id",
            sa.Uuid(as_uuid=True),
            sa.ForeignKey("users.id", ondelete="CASCADE"),
            nullable=False,
            unique=True,
        ),
        sa.Column("preferred_language", sa.String(8), nullable=False, server_default="en"),
        sa.Column(
            "selected_categories_json",
            JSONB_TYPE,
            nullable=False,
            server_default="[]",
        ),
        sa.Column(
            "daily_notification_enabled",
            sa.Boolean(),
            nullable=False,
            server_default=sa.false(),
        ),
        sa.Column("notification_hour", sa.Integer(), nullable=False, server_default="8"),
        sa.Column("notification_minute", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
        sa.CheckConstraint(
            "preferred_language IN ('en', 'bn', 'hi')",
            name="ck_quote_preferences_language",
        ),
        sa.CheckConstraint(
            "notification_hour >= 0 AND notification_hour <= 23",
            name="ck_quote_preferences_hour",
        ),
        sa.CheckConstraint(
            "notification_minute >= 0 AND notification_minute <= 59",
            name="ck_quote_preferences_minute",
        ),
    )
    op.create_index("ix_quote_preferences_user_id", "quote_preferences", ["user_id"])

    op.create_table(
        "quote_reports",
        sa.Column("id", sa.Uuid(as_uuid=True), primary_key=True),
        sa.Column(
            "quote_id",
            sa.Uuid(as_uuid=True),
            sa.ForeignKey("quotes.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column(
            "reporter_user_id",
            sa.Uuid(as_uuid=True),
            sa.ForeignKey("users.id", ondelete="SET NULL"),
            nullable=True,
        ),
        sa.Column("reason", sa.String(32), nullable=False),
        sa.Column("details", sa.String(500), nullable=True),
        sa.Column("status", sa.String(24), nullable=False, server_default="open"),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
        sa.CheckConstraint(
            "reason IN ('inappropriate', 'misattributed', 'spam', 'offensive', 'copyright', 'other')",
            name="ck_quote_reports_reason",
        ),
        sa.CheckConstraint(
            "status IN ('open', 'reviewed', 'resolved', 'dismissed')",
            name="ck_quote_reports_status",
        ),
    )
    op.create_index("ix_quote_reports_quote_id", "quote_reports", ["quote_id"])
    op.create_index("ix_quote_reports_reporter_user_id", "quote_reports", ["reporter_user_id"])
    op.create_index("ix_quote_reports_status", "quote_reports", ["status"])
    op.create_index(
        "ix_quote_reports_status_created",
        "quote_reports",
        ["status", "created_at"],
    )

    op.create_table(
        "quote_generation_jobs",
        sa.Column("id", sa.Uuid(as_uuid=True), primary_key=True),
        sa.Column(
            "user_id",
            sa.Uuid(as_uuid=True),
            sa.ForeignKey("users.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("language", sa.String(8), nullable=False),
        sa.Column("category_slug", sa.String(40), nullable=False),
        sa.Column("tone", sa.String(32), nullable=False),
        sa.Column("status", sa.String(24), nullable=False, server_default="pending"),
        sa.Column("credits_charged", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("prompt_chars", sa.Integer(), nullable=False, server_default="0"),
        sa.Column(
            "result_quote_id",
            sa.Uuid(as_uuid=True),
            sa.ForeignKey("quotes.id", ondelete="SET NULL"),
            nullable=True,
        ),
        sa.Column("error_code", sa.String(64), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
        sa.CheckConstraint(
            "language IN ('en', 'bn', 'hi')",
            name="ck_quote_gen_jobs_language",
        ),
        sa.CheckConstraint(
            "status IN ('pending', 'completed', 'failed', 'cancelled')",
            name="ck_quote_gen_jobs_status",
        ),
    )
    op.create_index("ix_quote_generation_jobs_user_id", "quote_generation_jobs", ["user_id"])
    op.create_index(
        "ix_quote_gen_jobs_user_created",
        "quote_generation_jobs",
        ["user_id", "created_at"],
    )


def downgrade() -> None:
    op.drop_table("quote_generation_jobs")
    op.drop_table("quote_reports")
    op.drop_table("quote_preferences")
    op.drop_table("quotes")
    op.drop_table("quote_categories")
