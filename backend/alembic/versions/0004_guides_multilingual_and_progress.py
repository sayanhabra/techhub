"""Extend recovery_guides for categories/multilingual content and add bookmarks/progress tables.

Revision ID: 0004_guides_multilingual_and_progress
Revises: 0003_sync_idempotency_and_versions
Create Date: 2026-12-19 01:40:00
"""

from collections.abc import Sequence

import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

from alembic import op

revision: str = "0004_guides_multilingual_and_progress"
down_revision: str | Sequence[str] | None = "0003_sync_idempotency_and_versions"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None

JSONB_TYPE = postgresql.JSONB(astext_type=sa.Text()).with_variant(sa.JSON(), "sqlite")


def upgrade() -> None:
    op.add_column(
        "recovery_guides",
        sa.Column(
            "category_slug",
            sa.String(64),
            nullable=False,
            server_default="android-data-recovery",
        ),
    )
    op.add_column(
        "recovery_guides",
        sa.Column(
            "category_name",
            sa.String(100),
            nullable=False,
            server_default="Android Data Recovery",
        ),
    )
    op.add_column(
        "recovery_guides",
        sa.Column("difficulty", sa.String(24), nullable=False, server_default="beginner"),
    )
    op.add_column(
        "recovery_guides",
        sa.Column("estimated_read_minutes", sa.Integer(), nullable=False, server_default="4"),
    )
    op.add_column(
        "recovery_guides",
        sa.Column("is_featured", sa.Boolean(), nullable=False, server_default=sa.false()),
    )
    op.add_column(
        "recovery_guides",
        sa.Column("cover_image_ref", sa.String(255), nullable=True),
    )
    op.add_column(
        "recovery_guides",
        sa.Column("default_language", sa.String(12), nullable=False, server_default="en"),
    )
    op.add_column(
        "recovery_guides",
        sa.Column("warnings_json", JSONB_TYPE, nullable=False, server_default="[]"),
    )
    op.add_column(
        "recovery_guides",
        sa.Column("prerequisites_json", JSONB_TYPE, nullable=False, server_default="[]"),
    )
    op.add_column(
        "recovery_guides",
        sa.Column("related_slugs_json", JSONB_TYPE, nullable=False, server_default="[]"),
    )
    op.add_column(
        "recovery_guides",
        sa.Column("translations_json", JSONB_TYPE, nullable=False, server_default="{}"),
    )
    op.create_index("ix_recovery_guides_category_slug", "recovery_guides", ["category_slug"])

    op.create_table(
        "guide_bookmarks",
        sa.Column("id", sa.Uuid(as_uuid=True), primary_key=True),
        sa.Column(
            "user_id",
            sa.Uuid(as_uuid=True),
            sa.ForeignKey("users.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("guide_slug", sa.String(100), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
        sa.UniqueConstraint("user_id", "guide_slug", name="uq_guide_bookmarks_user_slug"),
    )
    op.create_index("ix_guide_bookmarks_user_id", "guide_bookmarks", ["user_id"])
    op.create_index("ix_guide_bookmarks_guide_slug", "guide_bookmarks", ["guide_slug"])
    op.create_index(
        "ix_guide_bookmarks_user_created",
        "guide_bookmarks",
        ["user_id", "created_at"],
    )

    op.create_table(
        "guide_progress",
        sa.Column("id", sa.Uuid(as_uuid=True), primary_key=True),
        sa.Column(
            "user_id",
            sa.Uuid(as_uuid=True),
            sa.ForeignKey("users.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("guide_slug", sa.String(100), nullable=False),
        sa.Column("completed_steps_json", JSONB_TYPE, nullable=False, server_default="[]"),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
        sa.UniqueConstraint("user_id", "guide_slug", name="uq_guide_progress_user_slug"),
    )
    op.create_index("ix_guide_progress_user_id", "guide_progress", ["user_id"])
    op.create_index("ix_guide_progress_guide_slug", "guide_progress", ["guide_slug"])


def downgrade() -> None:
    op.drop_table("guide_progress")
    op.drop_table("guide_bookmarks")
    op.drop_index("ix_recovery_guides_category_slug", table_name="recovery_guides")
    for col in (
        "translations_json",
        "related_slugs_json",
        "prerequisites_json",
        "warnings_json",
        "default_language",
        "cover_image_ref",
        "is_featured",
        "estimated_read_minutes",
        "difficulty",
        "category_name",
        "category_slug",
    ):
        op.drop_column("recovery_guides", col)
