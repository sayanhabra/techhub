"""Soft-deactivate removed categories, standalone AI summarizer tool, and offers flag.

Revision ID: 0009_deactivate_removed_catalog
Revises: 0008_internal_testers
Create Date: 2026-12-28
"""

import sqlalchemy as sa

from alembic import op

revision = "0009_deactivate_removed_catalog"
down_revision = "0008_internal_testers"
branch_labels = None
depends_on = None

_REMOVED_CATEGORIES = ("recovery-assistant", "entertainment", "offers-recharge")
_REMOVED_TOOLS = ("ai-summarizer",)


def upgrade() -> None:
    conn = op.get_bind()
    conn.execute(
        sa.text(
            "UPDATE tools SET is_active = false "
            "WHERE slug IN ('ai-summarizer') "
            "OR category_id IN ("
            "  SELECT id FROM categories "
            "  WHERE slug IN ('recovery-assistant', 'entertainment', 'offers-recharge')"
            ")"
        )
    )
    conn.execute(
        sa.text(
            "UPDATE categories SET is_active = false "
            "WHERE slug IN ('recovery-assistant', 'entertainment', 'offers-recharge')"
        )
    )
    conn.execute(
        sa.text("UPDATE feature_flags SET is_enabled = false WHERE key = 'offers_module_enabled'")
    )


def downgrade() -> None:
    conn = op.get_bind()
    cat_list = ", ".join(f"'{s}'" for s in _REMOVED_CATEGORIES)
    tool_list = ", ".join(f"'{s}'" for s in _REMOVED_TOOLS)
    conn.execute(sa.text(f"UPDATE categories SET is_active = true WHERE slug IN ({cat_list})"))
    conn.execute(
        sa.text(
            f"UPDATE tools SET is_active = true "
            f"WHERE slug IN ({tool_list}) "
            f"OR category_id IN (SELECT id FROM categories WHERE slug IN ({cat_list}))"
        )
    )
    conn.execute(
        sa.text("UPDATE feature_flags SET is_enabled = true WHERE key = 'offers_module_enabled'")
    )
