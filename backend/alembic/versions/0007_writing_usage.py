"""Store a keyed writing request fingerprint, never source or generated text."""

import sqlalchemy as sa
from alembic import op

revision = "0007_writing_usage"
down_revision = "0006_daily_vibe_ai_moderation"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column("ai_usage_logs", sa.Column("writing_fingerprint", sa.String(64), nullable=True))


def downgrade() -> None:
    op.drop_column("ai_usage_logs", "writing_fingerprint")
