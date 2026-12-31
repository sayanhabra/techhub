"""Persistent idempotent Google Play RTDN event records (no raw tokens stored)."""

from datetime import datetime

from sqlalchemy import BigInteger, DateTime, Index, Integer, String
from sqlalchemy.orm import Mapped, mapped_column

from app.shared.models import Base, TimestampMixin, UUIDPrimaryKeyMixin


class GooglePlayRTDNEvent(UUIDPrimaryKeyMixin, TimestampMixin, Base):
    """Stores Pub/Sub RTDN delivery state without raw purchase tokens or secrets."""

    __tablename__ = "google_play_rtdn_events"
    __table_args__ = (
        Index("ix_rtdn_status_created", "processing_status", "created_at"),
        Index("ix_rtdn_token_hash", "purchase_token_hash"),
    )

    pubsub_message_id: Mapped[str] = mapped_column(
        String(128), unique=True, nullable=False, index=True
    )
    package_name: Mapped[str] = mapped_column(String(120), nullable=False)
    # subscription | one_time_product | voided_purchase | test | unsupported
    event_category: Mapped[str] = mapped_column(String(32), nullable=False)
    notification_type: Mapped[int | None] = mapped_column(Integer, nullable=True)
    event_time_ms: Mapped[int | None] = mapped_column(BigInteger, nullable=True)
    purchase_token_hash: Mapped[str | None] = mapped_column(String(64), nullable=True)
    external_order_id: Mapped[str | None] = mapped_column(String(160), nullable=True)
    # received | processed | ignored_test | unmatched | unsupported
    # failed_retryable | reconciliation_required
    processing_status: Mapped[str] = mapped_column(
        String(32), default="received", nullable=False
    )
    attempt_count: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    last_error_code: Mapped[str | None] = mapped_column(String(120), nullable=True)
    processed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
