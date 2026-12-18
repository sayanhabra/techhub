"""Recovery Assistant guide model."""

from typing import Any

from sqlalchemy import Boolean, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column

from app.shared.models import Base, JSONBType, TimestampMixin, UUIDPrimaryKeyMixin


class RecoveryGuide(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Step-by-step official backup/recovery guide respecting platform & Android limits."""

    __tablename__ = "recovery_guides"

    slug: Mapped[str] = mapped_column(String(100), unique=True, index=True, nullable=False)
    platform: Mapped[str] = mapped_column(
        String(40), index=True, nullable=False
    )  # whatsapp | instagram | snapchat | android
    title: Mapped[str] = mapped_column(String(160), nullable=False)
    summary: Mapped[str] = mapped_column(Text, nullable=False)
    disclaimer: Mapped[str] = mapped_column(Text, nullable=False)
    steps_json: Mapped[list[dict[str, Any]]] = mapped_column(
        JSONBType, default=list, nullable=False
    )
    android_min_sdk: Mapped[int] = mapped_column(Integer, default=26, nullable=False)
    is_published: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    sort_order: Mapped[int] = mapped_column(Integer, default=0, nullable=False)
