"""User favorites, privacy-safe tool history metadata, and digital notes models."""

import uuid
from typing import Any

from sqlalchemy import (
    BigInteger,
    Boolean,
    ForeignKey,
    Index,
    Integer,
    String,
    Text,
    UniqueConstraint,
)
from sqlalchemy.orm import Mapped, mapped_column

from app.shared.models import Base, JSONBType, TimestampMixin, UUIDPrimaryKeyMixin


class UserFavorite(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """User-favorited tool, media item, or QR template."""

    __tablename__ = "user_favorites"
    __table_args__ = (
        UniqueConstraint("user_id", "target_type", "target_id", name="uq_user_favorite_target"),
        Index("ix_user_favorites_user_type", "user_id", "target_type"),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    target_type: Mapped[str] = mapped_column(
        String(32), nullable=False
    )  # tool | media | guide | offer
    target_id: Mapped[str] = mapped_column(String(120), nullable=False)
    label: Mapped[str] = mapped_column(String(160), default="", nullable=False)


class ToolHistory(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Privacy-first tool activity log storing metadata only (never personal files/content)."""

    __tablename__ = "tool_history"
    __table_args__ = (
        UniqueConstraint("user_id", "client_op_id", name="uq_tool_history_user_client_op"),
        Index("ix_tool_history_user_created", "user_id", "created_at"),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    client_op_id: Mapped[str | None] = mapped_column(String(64), nullable=True)
    tool_slug: Mapped[str] = mapped_column(String(80), nullable=False, index=True)
    action_label: Mapped[str] = mapped_column(String(120), nullable=False)
    file_count: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    bytes_processed: Mapped[int] = mapped_column(BigInteger, default=0, nullable=False)
    bytes_saved: Mapped[int] = mapped_column(BigInteger, default=0, nullable=False)
    duration_ms: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    metadata_json: Mapped[dict[str, Any]] = mapped_column(JSONBType, default=dict, nullable=False)


class Note(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Digital Notes synced for authenticated users (offline-first via Drift client_id)."""

    __tablename__ = "notes"
    __table_args__ = (
        UniqueConstraint("user_id", "client_id", name="uq_notes_user_client_id"),
        Index("ix_notes_user_pinned", "user_id", "is_pinned", "updated_at"),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    client_id: Mapped[str] = mapped_column(String(64), nullable=False)
    title: Mapped[str] = mapped_column(String(200), default="", nullable=False)
    content: Mapped[str] = mapped_column(Text, default="", nullable=False)
    color_hex: Mapped[str] = mapped_column(String(16), default="#FFFFFF", nullable=False)
    is_pinned: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    is_archived: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    is_deleted: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    version: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
