"""Unified AI credit wallet buckets, reservations, and append-only ledger.

Revision ID: 0010_unified_credit_wallet
Revises: 0009_deactivate_removed_catalog
Create Date: 2026-12-28

Legacy balance strategy:
- Existing `free_daily_remaining` is preserved untouched.
- Existing `paid_credits` is preserved untouched as unattributed legacy balance
  rather than being silently reclassified as `purchased_credits` or
  `tester_credits`.
- New source-specific columns (`subscription_credits`, `tester_credits`,
  `bonus_credits`, `purchased_credits`) default to 0.
- No historical ledger entries are fabricated for pre-existing balances.
"""

import sqlalchemy as sa

from alembic import op

revision = "0010_unified_credit_wallet"
down_revision = "0009_deactivate_removed_catalog"
branch_labels = None
depends_on = None


def upgrade() -> None:
    with op.batch_alter_table("ai_credit_balances") as batch_op:
        batch_op.add_column(
            sa.Column("subscription_credits", sa.Integer(), server_default="0", nullable=False)
        )
        batch_op.add_column(
            sa.Column("tester_credits", sa.Integer(), server_default="0", nullable=False)
        )
        batch_op.add_column(
            sa.Column("bonus_credits", sa.Integer(), server_default="0", nullable=False)
        )
        batch_op.add_column(
            sa.Column("purchased_credits", sa.Integer(), server_default="0", nullable=False)
        )

    op.create_table(
        "ai_credit_reservations",
        sa.Column("id", sa.Uuid(), primary_key=True, nullable=False),
        sa.Column(
            "user_id",
            sa.Uuid(),
            sa.ForeignKey("users.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("request_id", sa.String(length=120), nullable=True, unique=True),
        sa.Column("credit_cost", sa.Integer(), nullable=False),
        sa.Column("status", sa.String(length=20), server_default="reserved", nullable=False),
        sa.Column("source_allocations_json", sa.JSON(), nullable=False),
        sa.Column("reason", sa.String(length=80), server_default="ai_generation", nullable=False),
        sa.Column("resolved_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index("ix_ai_credit_reservations_user_id", "ai_credit_reservations", ["user_id"])
    op.create_index("ix_ai_res_user_status", "ai_credit_reservations", ["user_id", "status"])

    op.create_table(
        "ai_credit_ledger",
        sa.Column("id", sa.Uuid(), primary_key=True, nullable=False),
        sa.Column(
            "user_id",
            sa.Uuid(),
            sa.ForeignKey("users.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column(
            "reservation_id",
            sa.Uuid(),
            sa.ForeignKey("ai_credit_reservations.id", ondelete="SET NULL"),
            nullable=True,
        ),
        sa.Column("transaction_type", sa.String(length=32), nullable=False),
        sa.Column("credit_source", sa.String(length=24), nullable=False),
        sa.Column("amount", sa.Integer(), nullable=False),
        sa.Column("balance_before", sa.Integer(), nullable=False),
        sa.Column("balance_after", sa.Integer(), nullable=False),
        sa.Column("idempotency_key", sa.String(length=140), nullable=True, unique=True),
        sa.Column("status", sa.String(length=20), server_default="completed", nullable=False),
        sa.Column("reason", sa.String(length=120), server_default="", nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column("updated_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index("ix_ai_credit_ledger_user_id", "ai_credit_ledger", ["user_id"])
    op.create_index("ix_ai_credit_ledger_reservation_id", "ai_credit_ledger", ["reservation_id"])
    op.create_index(
        "ix_ai_ledger_user_created", "ai_credit_ledger", ["user_id", "created_at"]
    )


def downgrade() -> None:
    op.drop_index("ix_ai_ledger_user_created", table_name="ai_credit_ledger")
    op.drop_index("ix_ai_credit_ledger_reservation_id", table_name="ai_credit_ledger")
    op.drop_index("ix_ai_credit_ledger_user_id", table_name="ai_credit_ledger")
    op.drop_table("ai_credit_ledger")

    op.drop_index("ix_ai_res_user_status", table_name="ai_credit_reservations")
    op.drop_index("ix_ai_credit_reservations_user_id", table_name="ai_credit_reservations")
    op.drop_table("ai_credit_reservations")

    with op.batch_alter_table("ai_credit_balances") as batch_op:
        batch_op.drop_column("purchased_credits")
        batch_op.drop_column("bonus_credits")
        batch_op.drop_column("tester_credits")
        batch_op.drop_column("subscription_credits")
