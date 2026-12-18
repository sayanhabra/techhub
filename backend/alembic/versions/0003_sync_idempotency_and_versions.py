"""Add client_op_id idempotency on tool_history and optimistic version on notes.

Revision ID: 0003_sync_idempotency_and_versions
Revises: 0002_notification_reads
Create Date: 2026-12-19 01:25:00
"""

from collections.abc import Sequence

import sqlalchemy as sa

from alembic import op

revision: str = "0003_sync_idempotency_and_versions"
down_revision: str | Sequence[str] | None = "0002_notification_reads"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None


def upgrade() -> None:
    op.add_column("tool_history", sa.Column("client_op_id", sa.String(64), nullable=True))
    op.create_index(
        "uq_tool_history_user_client_op",
        "tool_history",
        ["user_id", "client_op_id"],
        unique=True,
    )
    op.add_column(
        "notes",
        sa.Column("version", sa.Integer(), nullable=False, server_default="1"),
    )


def downgrade() -> None:
    op.drop_column("notes", "version")
    op.drop_index("uq_tool_history_user_client_op", table_name="tool_history")
    op.drop_column("tool_history", "client_op_id")
