"""Recovery Assistant guide, bookmark, and reading-progress models."""

import uuid
from typing import Any

from sqlalchemy import Boolean, ForeignKey, Index, Integer, String, Text, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column

from app.shared.models import Base, JSONBType, TimestampMixin, UUIDPrimaryKeyMixin


class RecoveryGuide(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Step-by-step official backup/recovery guide supporting en/bn/hi translations."""

    __tablename__ = "recovery_guides"

    slug: Mapped[str] = mapped_column(String(100), unique=True, index=True, nullable=False)
    platform: Mapped[str] = mapped_column(String(40), index=True, nullable=False)
    category_slug: Mapped[str] = mapped_column(
        String(64), default="android-data-recovery", index=True, nullable=False
    )
    category_name: Mapped[str] = mapped_column(
        String(100), default="Android Data Recovery", nullable=False
    )
    title: Mapped[str] = mapped_column(String(160), nullable=False)
    summary: Mapped[str] = mapped_column(Text, nullable=False)
    disclaimer: Mapped[str] = mapped_column(Text, nullable=False)
    difficulty: Mapped[str] = mapped_column(String(24), default="beginner", nullable=False)
    estimated_read_minutes: Mapped[int] = mapped_column(Integer, default=4, nullable=False)
    is_featured: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    cover_image_ref: Mapped[str | None] = mapped_column(String(255), nullable=True)
    default_language: Mapped[str] = mapped_column(String(12), default="en", nullable=False)
    steps_json: Mapped[list[dict[str, Any]]] = mapped_column(
        JSONBType, default=list, nullable=False
    )
    warnings_json: Mapped[list[str]] = mapped_column(JSONBType, default=list, nullable=False)
    prerequisites_json: Mapped[list[str]] = mapped_column(JSONBType, default=list, nullable=False)
    related_slugs_json: Mapped[list[str]] = mapped_column(JSONBType, default=list, nullable=False)
    translations_json: Mapped[dict[str, Any]] = mapped_column(
        JSONBType, default=dict, nullable=False
    )
    android_min_sdk: Mapped[int] = mapped_column(Integer, default=26, nullable=False)
    is_published: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    sort_order: Mapped[int] = mapped_column(Integer, default=0, nullable=False)


class GuideBookmark(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Per-user bookmarked recovery guide."""

    __tablename__ = "guide_bookmarks"
    __table_args__ = (
        UniqueConstraint("user_id", "guide_slug", name="uq_guide_bookmarks_user_slug"),
        Index("ix_guide_bookmarks_user_created", "user_id", "created_at"),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    guide_slug: Mapped[str] = mapped_column(String(100), nullable=False, index=True)


class GuideProgress(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Per-user step completion state for recovery guides."""

    __tablename__ = "guide_progress"
    __table_args__ = (
        UniqueConstraint("user_id", "guide_slug", name="uq_guide_progress_user_slug"),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    guide_slug: Mapped[str] = mapped_column(String(100), nullable=False, index=True)
    completed_steps_json: Mapped[list[int]] = mapped_column(
        JSONBType, default=list, nullable=False
    )
