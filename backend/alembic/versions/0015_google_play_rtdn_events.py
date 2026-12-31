"""Create google_play_rtdn_events table for idempotent RTDN lifecycle processing.

Revision ID: 0015_google_play_rtdn_events
Revises: 0014_ai_credit_recharge
Create Date: 2026-12-31
"""

import sqlalchemy as sa

from alembic import op

revision = "0015_google_play_rtdn_events"
down_revision = "0014_ai_credit_recharge"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "google_play_rtdn_events",
        sa.Column("id", sa.Uuid(), primary_key=True, nullable=False),
        sa.Column("pubsub_message_id", sa.String(length=128), nullable=False, unique=True),
        sa.Column("package_name", sa.String(length=120), nullable=False),
        sa.Column("event_category", sa.String(length=32), nullable=False),
        sa.Column("notification_type", sa.Integer(), nullable=True),
        sa.Column("event_time_ms", sa.BigInteger(), nullable=True),
        sa.Column("purchase_token_hash", sa.String(length=64), nullable=True),
        sa.Column("external_order_id", sa.String(length=160), nullable=True),
        sa.Column(
            "processing_status", sa.String(length=32), server_default="received", nullable=False
        ),
        sa.Column("attempt_count", sa.Integer(), server_default="1", nullable=False),
        sa.Column("last_error_code", sa.String(length=120), nullable=True),
        sa.Column("processed_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index(
        "ix_google_play_rtdn_events_pubsub_message_id",
        "google_play_rtdn_events",
        ["pubsub_message_id"],
    )
    op.create_index(
        "ix_rtdn_status_created",
        "google_play_rtdn_events",
        ["processing_status", "created_at"],
    )
    op.create_index("ix_rtdn_token_hash", "google_play_rtdn_events", ["purchase_token_hash"])


def downgrade() -> None:
    op.drop_index("ix_rtdn_token_hash", table_name="google_play_rtdn_events")
    op.drop_index("ix_rtdn_status_created", table_name="google_play_rtdn_events")
    op.drop_index(
        "ix_google_play_rtdn_events_pubsub_message_id",
        table_name="google_play_rtdn_events",
    )
    op.drop_table("google_play_rtdn_events")
