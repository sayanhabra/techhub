"""Entertainment ringtones and wallpapers SQLAlchemy models."""

import uuid

from sqlalchemy import Boolean, ForeignKey, Index, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.shared.models import Base, TimestampMixin, UUIDPrimaryKeyMixin


class MediaCategory(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Category for ringtones, notification sounds, alarm tones, and HD wallpapers."""

    __tablename__ = "media_categories"

    slug: Mapped[str] = mapped_column(String(64), unique=True, index=True, nullable=False)
    name: Mapped[str] = mapped_column(String(100), nullable=False)
    media_type: Mapped[str] = mapped_column(
        String(32), index=True, nullable=False
    )  # ringtone | notification | alarm | wallpaper
    sort_order: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)

    items: Mapped[list["MediaItem"]] = relationship(
        back_populates="category",
        cascade="all, delete-orphan",
    )


class MediaItem(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Licensed or public-domain ringtone/wallpaper stored in S3-compatible storage."""

    __tablename__ = "media_items"
    __table_args__ = (Index("ix_media_items_type_active", "media_type", "is_active"),)

    category_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("media_categories.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    title: Mapped[str] = mapped_column(String(160), nullable=False)
    media_type: Mapped[str] = mapped_column(
        String(32), index=True, nullable=False
    )  # ringtone | notification | alarm | wallpaper
    s3_object_key: Mapped[str] = mapped_column(String(255), nullable=False)
    thumbnail_object_key: Mapped[str | None] = mapped_column(String(255), nullable=True)
    mime_type: Mapped[str] = mapped_column(String(80), nullable=False)
    file_size_bytes: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    duration_seconds: Mapped[int | None] = mapped_column(Integer, nullable=True)
    resolution: Mapped[str | None] = mapped_column(String(32), nullable=True)
    license_type: Mapped[str] = mapped_column(
        String(32), default="cc0", nullable=False
    )  # original | public_domain | cc0 | licensed
    attribution: Mapped[str] = mapped_column(Text, default="", nullable=False)
    download_count: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    is_premium: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)

    category: Mapped[MediaCategory] = relationship(back_populates="items")
