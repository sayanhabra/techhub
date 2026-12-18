"""User preferences SQLAlchemy model."""

import uuid

from sqlalchemy import Boolean, ForeignKey, String
from sqlalchemy.orm import Mapped, mapped_column

from app.shared.models import Base, TimestampMixin, UUIDPrimaryKeyMixin


class UserPreference(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Per-user app settings synced across devices."""

    __tablename__ = "user_preferences"

    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"),
        unique=True,
        nullable=False,
        index=True,
    )
    theme_mode: Mapped[str] = mapped_column(String(20), default="system", nullable=False)
    language_code: Mapped[str] = mapped_column(String(12), default="en", nullable=False)
    default_pdf_quality: Mapped[str] = mapped_column(String(20), default="balanced", nullable=False)
    default_image_quality: Mapped[int] = mapped_column(default=85, nullable=False)
    notifications_enabled: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
    analytics_opt_in: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
