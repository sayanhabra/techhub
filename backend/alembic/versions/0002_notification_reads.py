"""Add per-user notification_reads table for broadcast notifications.

Revision ID: 0002_notification_reads
Revises: 0001_initial_schema
Create Date: 2026-12-18 12:18:00
"""

from collections.abc import Sequence

import sqlalchemy as sa

from alembic import op

revision: str = "0002_notification_reads"
down_revision: str | Sequence[str] | None = "0001_initial_schema"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.create_table(
        "notification_reads",
        sa.Column("id", sa.Uuid(as_uuid=True), primary_key=True),
        sa.Column(
            "notification_id",
            sa.Uuid(as_uuid=True),
            sa.ForeignKey("notification_logs.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column(
            "user_id",
            sa.Uuid(as_uuid=True),
            sa.ForeignKey("users.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
        sa.UniqueConstraint("notification_id", "user_id", name="uq_notification_read_user"),
    )
    op.create_index(
        "ix_notification_reads_notification_id", "notification_reads", ["notification_id"]
    )
    op.create_index("ix_notification_reads_user_id", "notification_reads", ["user_id"])
    op.create_index(
        "ix_notification_reads_user_notif",
        "notification_reads",
        ["user_id", "notification_id"],
    )


def downgrade() -> None:
    op.drop_table("notification_reads")
