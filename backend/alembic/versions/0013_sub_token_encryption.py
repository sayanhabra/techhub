"""Add optional encrypted purchase token columns for key-rotated re-verification.

Revision ID: 0013_sub_token_encryption
Revises: 0012_google_play_sub_fields
Create Date: 2026-12-31
"""

import sqlalchemy as sa

from alembic import op

revision = "0013_sub_token_encryption"
down_revision = "0012_google_play_sub_fields"
branch_labels = None
depends_on = None


def upgrade() -> None:
    with op.batch_alter_table("user_subscriptions") as batch_op:
        batch_op.add_column(sa.Column("purchase_token_encrypted", sa.Text(), nullable=True))
        batch_op.add_column(sa.Column("purchase_token_key_id", sa.String(length=32), nullable=True))


def downgrade() -> None:
    with op.batch_alter_table("user_subscriptions") as batch_op:
        batch_op.drop_column("purchase_token_key_id")
        batch_op.drop_column("purchase_token_encrypted")
