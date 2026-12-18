"""Catalog, tools, and feature flag models."""

import uuid
from typing import Any

from sqlalchemy import Boolean, ForeignKey, Index, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.shared.models import Base, JSONBType, TimestampMixin, UUIDPrimaryKeyMixin


class Category(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Top-level utility category (PDF, Image, QR, Everyday, Recovery, Media, Offers, AI)."""

    __tablename__ = "categories"

    slug: Mapped[str] = mapped_column(String(64), unique=True, index=True, nullable=False)
    name: Mapped[str] = mapped_column(String(100), nullable=False)
    description: Mapped[str] = mapped_column(Text, default="", nullable=False)
    icon_name: Mapped[str] = mapped_column(String(64), default="apps", nullable=False)
    accent_hex: Mapped[str] = mapped_column(String(16), default="#2563EB", nullable=False)
    sort_order: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)

    tools: Mapped[list["Tool"]] = relationship(
        back_populates="category",
        cascade="all, delete-orphan",
    )


class Tool(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Individual utility tool metadata served dynamically to Flutter."""

    __tablename__ = "tools"
    __table_args__ = (Index("ix_tools_category_active", "category_id", "is_active"),)

    category_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("categories.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    slug: Mapped[str] = mapped_column(String(80), unique=True, index=True, nullable=False)
    name: Mapped[str] = mapped_column(String(120), nullable=False)
    short_description: Mapped[str] = mapped_column(String(255), default="", nullable=False)
    icon_name: Mapped[str] = mapped_column(String(64), default="build", nullable=False)
    execution_mode: Mapped[str] = mapped_column(
        String(24), default="offline", nullable=False
    )  # offline | online | hybrid
    is_premium: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    is_featured: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    min_app_version: Mapped[str] = mapped_column(String(24), default="1.0.0", nullable=False)
    sort_order: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
    config_json: Mapped[dict[str, Any]] = mapped_column(JSONBType, default=dict, nullable=False)

    category: Mapped[Category] = relationship(back_populates="tools")


class FeatureFlag(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Server-driven remote configuration & feature flags."""

    __tablename__ = "feature_flags"

    key: Mapped[str] = mapped_column(String(80), unique=True, index=True, nullable=False)
    is_enabled: Mapped[bool] = mapped_column(Boolean, default=False, nullable=False)
    description: Mapped[str] = mapped_column(String(255), default="", nullable=False)
    payload_json: Mapped[dict[str, Any]] = mapped_column(JSONBType, default=dict, nullable=False)
