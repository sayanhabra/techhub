"""Add Google Play verification fields to subscription tables.

Revision ID: 0012_google_play_sub_fields
Revises: 0011_subscription_foundation
Create Date: 2026-12-31
"""

import sqlalchemy as sa

from alembic import op

revision = "0012_google_play_sub_fields"
down_revision = "0011_subscription_foundation"
branch_labels = None
depends_on = None


def upgrade() -> None:
    with op.batch_alter_table("subscription_plans") as batch_op:
        batch_op.add_column(sa.Column("base_plan_id", sa.String(length=64), nullable=True))

    with op.batch_alter_table("user_subscriptions") as batch_op:
        batch_op.add_column(
            sa.Column("google_play_product_id", sa.String(length=120), nullable=True)
        )
        batch_op.add_column(sa.Column("base_plan_id", sa.String(length=64), nullable=True))
        batch_op.add_column(sa.Column("purchase_token_hash", sa.String(length=64), nullable=True))
        batch_op.add_column(sa.Column("external_order_id", sa.String(length=160), nullable=True))
        batch_op.add_column(
            sa.Column(
                "acknowledgement_state",
                sa.String(length=32),
                server_default="unknown",
                nullable=False,
            )
        )
        batch_op.add_column(
            sa.Column("last_verified_at", sa.DateTime(timezone=True), nullable=True)
        )
        batch_op.create_unique_constraint(
            "uq_user_subscriptions_purchase_token_hash", ["purchase_token_hash"]
        )
        batch_op.create_index(
            "ix_user_subscriptions_purchase_token_hash", ["purchase_token_hash"]
        )


def downgrade() -> None:
    with op.batch_alter_table("user_subscriptions") as batch_op:
        batch_op.drop_index("ix_user_subscriptions_purchase_token_hash")
        batch_op.drop_constraint(
            "uq_user_subscriptions_purchase_token_hash", type_="unique"
        )
        batch_op.drop_column("last_verified_at")
        batch_op.drop_column("acknowledgement_state")
        batch_op.drop_column("external_order_id")
        batch_op.drop_column("purchase_token_hash")
        batch_op.drop_column("base_plan_id")
        batch_op.drop_column("google_play_product_id")

    with op.batch_alter_table("subscription_plans") as batch_op:
        batch_op.drop_column("base_plan_id")
