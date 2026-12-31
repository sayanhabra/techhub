"""Create ad_reward_attempts and ad_reward_events tables (Phase M.8 SSV foundation).

Revision ID: 0016_ad_reward_ssv
Revises: 0015_google_play_rtdn_events
Create Date: 2026-12-31
"""

import sqlalchemy as sa

from alembic import op

revision = "0016_ad_reward_ssv"
down_revision = "0015_google_play_rtdn_events"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "ad_reward_attempts",
        sa.Column("id", sa.Uuid(), primary_key=True, nullable=False),
        sa.Column(
            "user_id", sa.Uuid(), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False
        ),
        sa.Column(
            "reward_type", sa.String(length=32), server_default="ai_bonus_credits", nullable=False
        ),
        sa.Column("expected_credit_amount", sa.Integer(), nullable=False),
        sa.Column("status", sa.String(length=24), server_default="pending", nullable=False),
        sa.Column("expires_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("verified_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index("ix_ad_reward_attempts_user_id", "ad_reward_attempts", ["user_id"])
    op.create_index(
        "ix_ad_reward_attempts_user_created", "ad_reward_attempts", ["user_id", "created_at"]
    )

    op.create_table(
        "ad_reward_events",
        sa.Column("id", sa.Uuid(), primary_key=True, nullable=False),
        sa.Column("verified_transaction_id", sa.String(length=160), nullable=False, unique=True),
        sa.Column(
            "reward_attempt_id",
            sa.Uuid(),
            sa.ForeignKey("ad_reward_attempts.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column(
            "user_id", sa.Uuid(), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False
        ),
        sa.Column("status", sa.String(length=24), server_default="credited", nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index(
        "ix_ad_reward_events_verified_transaction_id",
        "ad_reward_events",
        ["verified_transaction_id"],
    )
    op.create_index(
        "ix_ad_reward_events_reward_attempt_id",
        "ad_reward_events",
        ["reward_attempt_id"],
    )
    op.create_index("ix_ad_reward_events_user_id", "ad_reward_events", ["user_id"])


def downgrade() -> None:
    op.drop_index("ix_ad_reward_events_user_id", table_name="ad_reward_events")
    op.drop_index("ix_ad_reward_events_reward_attempt_id", table_name="ad_reward_events")
    op.drop_index("ix_ad_reward_events_verified_transaction_id", table_name="ad_reward_events")
    op.drop_table("ad_reward_events")

    op.drop_index("ix_ad_reward_attempts_user_created", table_name="ad_reward_attempts")
    op.drop_index("ix_ad_reward_attempts_user_id", table_name="ad_reward_attempts")
    op.drop_table("ad_reward_attempts")
