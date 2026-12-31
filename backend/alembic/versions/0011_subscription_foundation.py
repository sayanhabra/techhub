"""Create subscription_plans and user_subscriptions foundation tables.

Revision ID: 0011_subscription_foundation
Revises: 0010_unified_credit_wallet
Create Date: 2026-12-30
"""

import sqlalchemy as sa

from alembic import op

revision = "0011_subscription_foundation"
down_revision = "0010_unified_credit_wallet"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "subscription_plans",
        sa.Column("id", sa.Uuid(), primary_key=True, nullable=False),
        sa.Column("code", sa.String(length=64), nullable=False, unique=True),
        sa.Column("display_name", sa.String(length=120), nullable=False),
        sa.Column("description", sa.Text(), server_default="", nullable=False),
        sa.Column("monthly_ai_credits", sa.Integer(), server_default="0", nullable=False),
        sa.Column("billing_period", sa.String(length=20), server_default="monthly", nullable=False),
        sa.Column("google_play_product_id", sa.String(length=120), nullable=True, unique=True),
        sa.Column("active", sa.Boolean(), server_default=sa.true(), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index("ix_subscription_plans_code", "subscription_plans", ["code"])

    op.create_table(
        "user_subscriptions",
        sa.Column("id", sa.Uuid(), primary_key=True, nullable=False),
        sa.Column(
            "user_id",
            sa.Uuid(),
            sa.ForeignKey("users.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column(
            "plan_id",
            sa.Uuid(),
            sa.ForeignKey("subscription_plans.id", ondelete="RESTRICT"),
            nullable=False,
        ),
        sa.Column("status", sa.String(length=24), server_default="pending", nullable=False),
        sa.Column("provider", sa.String(length=32), server_default="google_play", nullable=False),
        sa.Column(
            "provider_subscription_reference",
            sa.String(length=160),
            nullable=True,
            unique=True,
        ),
        sa.Column("current_period_start", sa.DateTime(timezone=True), nullable=True),
        sa.Column("current_period_end", sa.DateTime(timezone=True), nullable=True),
        sa.Column("auto_renewing", sa.Boolean(), server_default=sa.false(), nullable=False),
        sa.Column("cancelled_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("last_grant_period_key", sa.String(length=64), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index("ix_user_subscriptions_user_id", "user_subscriptions", ["user_id"])
    op.create_index("ix_user_subscriptions_plan_id", "user_subscriptions", ["plan_id"])
    op.create_index("ix_user_subs_user_status", "user_subscriptions", ["user_id", "status"])
    op.create_index("ix_user_subs_period_end", "user_subscriptions", ["current_period_end"])


def downgrade() -> None:
    op.drop_index("ix_user_subs_period_end", table_name="user_subscriptions")
    op.drop_index("ix_user_subs_user_status", table_name="user_subscriptions")
    op.drop_index("ix_user_subscriptions_plan_id", table_name="user_subscriptions")
    op.drop_index("ix_user_subscriptions_user_id", table_name="user_subscriptions")
    op.drop_table("user_subscriptions")

    op.drop_index("ix_subscription_plans_code", table_name="subscription_plans")
    op.drop_table("subscription_plans")
