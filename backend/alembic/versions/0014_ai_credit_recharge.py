"""Create credit_packs and credit_purchases tables for Phase M.5 AI credit recharge.

Revision ID: 0014_ai_credit_recharge
Revises: 0013_sub_token_encryption
Create Date: 2026-12-31
"""

import sqlalchemy as sa

from alembic import op

revision = "0014_ai_credit_recharge"
down_revision = "0013_sub_token_encryption"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "credit_packs",
        sa.Column("id", sa.Uuid(), primary_key=True, nullable=False),
        sa.Column("code", sa.String(length=64), nullable=False, unique=True),
        sa.Column("google_play_product_id", sa.String(length=120), nullable=False, unique=True),
        sa.Column("display_name", sa.String(length=120), nullable=False),
        sa.Column("description", sa.Text(), server_default="", nullable=False),
        sa.Column("credits", sa.Integer(), nullable=False),
        sa.Column("active", sa.Boolean(), server_default=sa.true(), nullable=False),
        sa.Column("sort_order", sa.Integer(), server_default="0", nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index("ix_credit_packs_code", "credit_packs", ["code"])
    op.create_index(
        "ix_credit_packs_google_play_product_id", "credit_packs", ["google_play_product_id"]
    )

    op.create_table(
        "credit_purchases",
        sa.Column("id", sa.Uuid(), primary_key=True, nullable=False),
        sa.Column(
            "user_id", sa.Uuid(), sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False
        ),
        sa.Column(
            "pack_id",
            sa.Uuid(),
            sa.ForeignKey("credit_packs.id", ondelete="RESTRICT"),
            nullable=False,
        ),
        sa.Column("google_play_product_id", sa.String(length=120), nullable=False),
        sa.Column("provider", sa.String(length=32), server_default="google_play", nullable=False),
        sa.Column("purchase_token_hash", sa.String(length=64), nullable=False, unique=True),
        sa.Column("purchase_token_encrypted", sa.Text(), nullable=True),
        sa.Column("purchase_token_key_id", sa.String(length=32), nullable=True),
        sa.Column("external_order_id", sa.String(length=160), nullable=True),
        sa.Column("purchase_state", sa.String(length=24), server_default="pending", nullable=False),
        sa.Column(
            "acknowledgement_state",
            sa.String(length=32),
            server_default="unknown",
            nullable=False,
        ),
        sa.Column(
            "consumption_state",
            sa.String(length=32),
            server_default="not_consumed",
            nullable=False,
        ),
        sa.Column("granted_credits", sa.Integer(), server_default="0", nullable=False),
        sa.Column("purchased_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("verified_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("consumed_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("revoked_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("last_error", sa.String(length=240), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index("ix_credit_purchases_user_id", "credit_purchases", ["user_id"])
    op.create_index("ix_credit_purchases_pack_id", "credit_purchases", ["pack_id"])
    op.create_index(
        "ix_credit_purchases_purchase_token_hash", "credit_purchases", ["purchase_token_hash"]
    )
    op.create_index(
        "ix_credit_purchases_user_created", "credit_purchases", ["user_id", "created_at"]
    )
    op.create_index(
        "ix_credit_purchases_state",
        "credit_purchases",
        ["purchase_state", "consumption_state"],
    )


def downgrade() -> None:
    op.drop_index("ix_credit_purchases_state", table_name="credit_purchases")
    op.drop_index("ix_credit_purchases_user_created", table_name="credit_purchases")
    op.drop_index("ix_credit_purchases_purchase_token_hash", table_name="credit_purchases")
    op.drop_index("ix_credit_purchases_pack_id", table_name="credit_purchases")
    op.drop_index("ix_credit_purchases_user_id", table_name="credit_purchases")
    op.drop_table("credit_purchases")

    op.drop_index("ix_credit_packs_google_play_product_id", table_name="credit_packs")
    op.drop_index("ix_credit_packs_code", table_name="credit_packs")
    op.drop_table("credit_packs")
