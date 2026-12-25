"""Extend DailyVibe tables for AI generation idempotency, token/cost tracking, and moderation.

Revision ID: 0006_daily_vibe_ai_moderation
Revises: 0005_daily_vibe_foundation
Create Date: 2026-12-24 13:32:00
"""

from collections.abc import Sequence

import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

from alembic import op

revision: str = "0006_daily_vibe_ai_moderation"
down_revision: str | Sequence[str] | None = "0005_daily_vibe_foundation"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None

JSONB_TYPE = postgresql.JSONB(astext_type=sa.Text()).with_variant(sa.JSON(), "sqlite")


def upgrade() -> None:
    op.add_column(
        "quotes",
        sa.Column(
            "moderation_status",
            sa.String(24),
            nullable=False,
            server_default="clean",
        ),
    )
    op.add_column(
        "quotes",
        sa.Column(
            "moderation_flags_json",
            JSONB_TYPE,
            nullable=False,
            server_default="[]",
        ),
    )
    op.add_column(
        "quotes",
        sa.Column("reviewed_at", sa.DateTime(timezone=True), nullable=True),
    )
    op.create_index("ix_quotes_moderation_status", "quotes", ["moderation_status"])

    with op.batch_alter_table("quotes") as batch_op:
        batch_op.add_column(
            sa.Column(
                "reviewed_by_user_id",
                sa.Uuid(as_uuid=True),
                nullable=True,
            )
        )
        batch_op.create_foreign_key(
            "fk_quotes_reviewed_by_user_id",
            "users",
            ["reviewed_by_user_id"],
            ["id"],
            ondelete="SET NULL",
        )
        batch_op.drop_constraint("ck_quotes_publication_status", type_="check")
        batch_op.create_check_constraint(
            "ck_quotes_publication_status",
            "publication_status IN ('draft', 'pending_review', 'approved', 'rejected', 'published', 'archived', 'flagged')",
        )
        batch_op.create_check_constraint(
            "ck_quotes_moderation_status",
            "moderation_status IN ('clean', 'flagged', 'rejected')",
        )

    op.add_column(
        "quote_generation_jobs",
        sa.Column("idempotency_key", sa.String(80), nullable=True),
    )
    op.add_column(
        "quote_generation_jobs",
        sa.Column("quote_length", sa.String(16), nullable=False, server_default="medium"),
    )
    op.add_column(
        "quote_generation_jobs",
        sa.Column("provider", sa.String(40), nullable=True),
    )
    op.add_column(
        "quote_generation_jobs",
        sa.Column("model_name", sa.String(80), nullable=True),
    )
    op.add_column(
        "quote_generation_jobs",
        sa.Column("tokens_used", sa.Integer(), nullable=False, server_default="0"),
    )
    op.add_column(
        "quote_generation_jobs",
        sa.Column(
            "estimated_cost_usd",
            sa.Numeric(10, 6),
            nullable=False,
            server_default="0",
        ),
    )
    op.add_column(
        "quote_generation_jobs",
        sa.Column("retry_count", sa.Integer(), nullable=False, server_default="0"),
    )
    op.create_index(
        "ix_quote_generation_jobs_idempotency_key",
        "quote_generation_jobs",
        ["idempotency_key"],
    )
    with op.batch_alter_table("quote_generation_jobs") as batch_op:
        batch_op.create_unique_constraint(
            "uq_quote_gen_user_idempotency",
            ["user_id", "idempotency_key"],
        )


def downgrade() -> None:
    with op.batch_alter_table("quote_generation_jobs") as batch_op:
        batch_op.drop_constraint("uq_quote_gen_user_idempotency", type_="unique")
    op.drop_index(
        "ix_quote_generation_jobs_idempotency_key",
        table_name="quote_generation_jobs",
    )
    for col in (
        "retry_count",
        "estimated_cost_usd",
        "tokens_used",
        "model_name",
        "provider",
        "quote_length",
        "idempotency_key",
    ):
        op.drop_column("quote_generation_jobs", col)

    with op.batch_alter_table("quotes") as batch_op:
        batch_op.drop_constraint("fk_quotes_reviewed_by_user_id", type_="foreignkey")
        batch_op.drop_column("reviewed_by_user_id")
        batch_op.drop_constraint("ck_quotes_moderation_status", type_="check")
        batch_op.drop_constraint("ck_quotes_publication_status", type_="check")
        batch_op.create_check_constraint(
            "ck_quotes_publication_status",
            "publication_status IN ('draft', 'published', 'archived', 'flagged')",
        )
    op.drop_index("ix_quotes_moderation_status", table_name="quotes")
    for col in ("reviewed_at", "moderation_flags_json", "moderation_status"):
        op.drop_column("quotes", col)
