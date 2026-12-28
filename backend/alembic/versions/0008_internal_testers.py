"""Add internal_testers table for database-backed tester entitlements.

Revision ID: 0008_internal_testers
Revises: 0007_writing_usage
Create Date: 2026-12-28
"""

import sqlalchemy as sa

from alembic import op

revision = "0008_internal_testers"
down_revision = "0007_writing_usage"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "internal_testers",
        sa.Column("id", sa.Uuid(), primary_key=True, nullable=False),
        sa.Column(
            "user_id",
            sa.Uuid(),
            sa.ForeignKey("users.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("enabled", sa.Boolean(), server_default=sa.true(), nullable=False),
        sa.Column("expires_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("ai_credit_allowance", sa.Integer(), server_default="100", nullable=False),
        sa.Column("last_grant_month", sa.String(length=7), nullable=True),
        sa.Column("revoked_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column(
            "created_by",
            sa.Uuid(),
            sa.ForeignKey("users.id", ondelete="SET NULL"),
            nullable=True,
        ),
        sa.Column(
            "created_at",
            sa.DateTime(timezone=True),
            server_default=sa.func.now(),
            nullable=False,
        ),
        sa.Column(
            "updated_at",
            sa.DateTime(timezone=True),
            server_default=sa.func.now(),
            nullable=False,
        ),
        sa.UniqueConstraint("user_id", name="uq_internal_testers_user_id"),
    )
    op.create_index("ix_internal_testers_user_id", "internal_testers", ["user_id"])
    op.create_index(
        "ix_internal_testers_active",
        "internal_testers",
        ["enabled", "revoked_at", "expires_at"],
    )


def downgrade() -> None:
    op.drop_index("ix_internal_testers_active", table_name="internal_testers")
    op.drop_index("ix_internal_testers_user_id", table_name="internal_testers")
    op.drop_table("internal_testers")
