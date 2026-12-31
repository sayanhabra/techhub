"""Idempotent Google Play RTDN decoding, synchronization, and reconciliation service."""

from __future__ import annotations

import base64
import binascii
import json
import logging
from dataclasses import dataclass
from datetime import UTC, datetime

from sqlalchemy import func, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings
from app.core.exceptions import BadRequestError
from app.modules.credit_recharge.models import CreditPurchase
from app.modules.credit_recharge.providers import (
    OneTimePurchaseProvider,
    get_one_time_purchase_provider,
)
from app.modules.credit_recharge.service import (
    mark_credit_purchase_revoked,
    retry_consume_credit_purchase,
)
from app.modules.subscriptions.models import UserSubscription
from app.modules.subscriptions.providers import (
    SubscriptionVerificationProvider,
    get_subscription_provider,
    hash_purchase_token,
)
from app.modules.subscriptions.schemas import SubscriptionStatus
from app.modules.subscriptions.service import grant_due_monthly_subscription_credits
from app.modules.subscriptions.token_crypto import decrypt_purchase_token

from .models import GooglePlayRTDNEvent
from .schemas import PubSubPushEnvelope, RTDNAckResponse

logger = logging.getLogger("techhub.rtdn")


@dataclass(frozen=True, slots=True)
class ParsedRTDNNotification:
    package_name: str
    event_category: str  # subscription | one_time_product | voided_purchase | test | unsupported
    notification_type: int | None
    event_time_ms: int | None
    purchase_token: str | None
    purchase_token_hash: str | None
    external_order_id: str | None
    product_id: str | None


def decode_and_parse_rtdn(
    envelope: PubSubPushEnvelope,
    *,
    expected_package_name: str,
) -> ParsedRTDNNotification:
    """Decode and validate a Google Cloud Pub/Sub DeveloperNotification payload."""
    try:
        decoded = base64.b64decode(envelope.message.data, validate=True).decode("utf-8")
        payload = json.loads(decoded)
    except (binascii.Error, UnicodeDecodeError, ValueError) as exc:
        raise BadRequestError("Malformed base64 or JSON in RTDN Pub/Sub message.") from exc
    if not isinstance(payload, dict):
        raise BadRequestError("RTDN payload must be a JSON object.")

    package_name = str(payload.get("packageName") or "").strip()
    if package_name != expected_package_name:
        raise BadRequestError("RTDN packageName does not match TechHub+.")

    raw_time = payload.get("eventTimeMillis")
    event_time_ms = int(raw_time) if raw_time is not None and str(raw_time).isdigit() else None

    sub_n = payload.get("subscriptionNotification")
    otp_n = payload.get("oneTimeProductNotification")
    void_n = payload.get("voidedPurchaseNotification")
    test_n = payload.get("testNotification")

    present = sum(1 for x in (sub_n, otp_n, void_n, test_n) if x is not None)
    if present > 1:
        raise BadRequestError("RTDN payload must contain only one notification category.")

    if isinstance(test_n, dict):
        return ParsedRTDNNotification(
            package_name=package_name,
            event_category="test",
            notification_type=None,
            event_time_ms=event_time_ms,
            purchase_token=None,
            purchase_token_hash=None,
            external_order_id=None,
            product_id=None,
        )

    if isinstance(sub_n, dict):
        tok = str(sub_n.get("purchaseToken") or "").strip() or None
        ntype = sub_n.get("notificationType")
        return ParsedRTDNNotification(
            package_name=package_name,
            event_category="subscription",
            notification_type=int(ntype) if ntype is not None else None,
            event_time_ms=event_time_ms,
            purchase_token=tok,
            purchase_token_hash=hash_purchase_token(tok) if tok else None,
            external_order_id=None,
            product_id=str(sub_n.get("subscriptionId") or "").strip() or None,
        )

    if isinstance(otp_n, dict):
        tok = str(otp_n.get("purchaseToken") or "").strip() or None
        ntype = otp_n.get("notificationType")
        return ParsedRTDNNotification(
            package_name=package_name,
            event_category="one_time_product",
            notification_type=int(ntype) if ntype is not None else None,
            event_time_ms=event_time_ms,
            purchase_token=tok,
            purchase_token_hash=hash_purchase_token(tok) if tok else None,
            external_order_id=None,
            product_id=str(otp_n.get("sku") or "").strip() or None,
        )

    if isinstance(void_n, dict):
        tok = str(void_n.get("purchaseToken") or "").strip() or None
        order_id = str(void_n.get("orderId") or "").strip() or None
        ptype = void_n.get("productType")
        return ParsedRTDNNotification(
            package_name=package_name,
            event_category="voided_purchase",
            notification_type=int(ptype) if ptype is not None else None,
            event_time_ms=event_time_ms,
            purchase_token=tok,
            purchase_token_hash=hash_purchase_token(tok) if tok else None,
            external_order_id=order_id,
            product_id=None,
        )

    return ParsedRTDNNotification(
        package_name=package_name,
        event_category="unsupported",
        notification_type=None,
        event_time_ms=event_time_ms,
        purchase_token=None,
        purchase_token_hash=None,
        external_order_id=None,
        product_id=None,
    )


async def process_rtdn_push(
    db: AsyncSession,
    envelope: PubSubPushEnvelope,
    settings: Settings,
    *,
    sub_provider: SubscriptionVerificationProvider | None = None,
    otp_provider: OneTimePurchaseProvider | None = None,
) -> RTDNAckResponse:
    """Persist and idempotently process a validated RTDN Pub/Sub push message."""
    parsed = decode_and_parse_rtdn(
        envelope, expected_package_name=settings.google_play_rtdn_package_name
    )
    msg_id = envelope.message.message_id

    existing = (
        await db.execute(
            select(GooglePlayRTDNEvent).where(GooglePlayRTDNEvent.pubsub_message_id == msg_id)
        )
    ).scalar_one_or_none()

    if existing is not None:
        # Already finalized events are strict no-ops; failed_retryable events may retry.
        if existing.processing_status != "failed_retryable":
            return RTDNAckResponse(
                status=existing.processing_status,
                event_id=existing.id,
                message_id=msg_id,
                event_category=existing.event_category,
                duplicate=True,
            )
        event = existing
        event.attempt_count += 1
        await db.commit()
        await db.refresh(event)
    else:
        event = GooglePlayRTDNEvent(
            pubsub_message_id=msg_id,
            package_name=parsed.package_name,
            event_category=parsed.event_category,
            notification_type=parsed.notification_type,
            event_time_ms=parsed.event_time_ms,
            purchase_token_hash=parsed.purchase_token_hash,
            external_order_id=parsed.external_order_id,
            processing_status="received",
            attempt_count=1,
        )
        db.add(event)
        try:
            await db.commit()
            await db.refresh(event)
        except IntegrityError:
            await db.rollback()
            existing = (
                await db.execute(
                    select(GooglePlayRTDNEvent).where(
                        GooglePlayRTDNEvent.pubsub_message_id == msg_id
                    )
                )
            ).scalar_one()
            return RTDNAckResponse(
                status=existing.processing_status,
                event_id=existing.id,
                message_id=msg_id,
                event_category=existing.event_category,
                duplicate=True,
            )

    try:
        final_status = await _dispatch_event(
            db, parsed, settings, sub_provider=sub_provider, otp_provider=otp_provider
        )
        event.processing_status = final_status
        event.last_error_code = None
        event.processed_at = datetime.now(UTC)
    except Exception as exc:
        logger.warning("RTDN processing error msg=%s err=%s", msg_id, type(exc).__name__)
        event.processing_status = "failed_retryable"
        event.last_error_code = type(exc).__name__[:120]

    await db.commit()
    await db.refresh(event)
    return RTDNAckResponse(
        status=event.processing_status,
        event_id=event.id,
        message_id=msg_id,
        event_category=event.event_category,
        duplicate=False,
    )


async def _dispatch_event(
    db: AsyncSession,
    parsed: ParsedRTDNNotification,
    settings: Settings,
    *,
    sub_provider: SubscriptionVerificationProvider | None,
    otp_provider: OneTimePurchaseProvider | None,
) -> str:
    if parsed.event_category == "test":
        return "ignored_test"
    if parsed.event_category == "unsupported":
        return "unsupported"
    if not parsed.purchase_token_hash:
        return "unmatched"

    if parsed.event_category == "subscription":
        return await _handle_subscription_event(db, parsed, settings, sub_provider=sub_provider)
    if parsed.event_category == "one_time_product":
        return await _handle_one_time_event(db, parsed, settings, otp_provider=otp_provider)
    if parsed.event_category == "voided_purchase":
        return await _handle_voided_purchase(db, parsed)
    return "unsupported"


async def _handle_subscription_event(
    db: AsyncSession,
    parsed: ParsedRTDNNotification,
    settings: Settings,
    *,
    sub_provider: SubscriptionVerificationProvider | None,
) -> str:
    sub = (
        await db.execute(
            select(UserSubscription).where(
                UserSubscription.purchase_token_hash == parsed.purchase_token_hash
            )
        )
    ).scalar_one_or_none()
    if sub is None:
        return "unmatched"

    raw_token = parsed.purchase_token
    if not raw_token and sub.purchase_token_encrypted:
        raw_token = decrypt_purchase_token(sub.purchase_token_encrypted, settings)
    if not raw_token:
        return "reconciliation_required"

    # Re-fetch authoritative state from Google Play outside DB locks.
    provider = sub_provider or get_subscription_provider(settings)
    verified = await provider.verify_subscription(
        purchase_token=raw_token,
        product_id=sub.google_play_product_id or settings.techhub_premium_product_id,
        base_plan_id=sub.base_plan_id,
        package_name=settings.google_play_rtdn_package_name,
    )

    # Out-of-order guard: ignore stale event if DB was already verified more recently.
    if (
        parsed.event_time_ms is not None
        and sub.last_verified_at is not None
        and parsed.event_time_ms < int(sub.last_verified_at.timestamp() * 1000)
    ):
        return "processed"

    sub.status = verified.status.value
    sub.current_period_start = verified.current_period_start
    sub.current_period_end = verified.current_period_end
    sub.auto_renewing = verified.auto_renewing
    sub.acknowledgement_state = verified.acknowledgement_state
    sub.external_order_id = verified.external_order_id or sub.external_order_id
    sub.cancelled_at = verified.cancelled_at or sub.cancelled_at
    sub.last_verified_at = datetime.now(UTC)
    await db.commit()

    if sub.status in {
        SubscriptionStatus.ACTIVE.value,
        SubscriptionStatus.GRACE_PERIOD.value,
    }:
        await grant_due_monthly_subscription_credits(db, sub.user_id, settings)
    return "processed"


async def _handle_one_time_event(
    db: AsyncSession,
    parsed: ParsedRTDNNotification,
    settings: Settings,
    *,
    otp_provider: OneTimePurchaseProvider | None,
) -> str:
    purchase = (
        await db.execute(
            select(CreditPurchase).where(
                CreditPurchase.purchase_token_hash == parsed.purchase_token_hash
            )
        )
    ).scalar_one_or_none()
    if purchase is None:
        return "unmatched"

    if purchase.purchase_state == "purchased" and purchase.consumption_state != "consumed":
        from app.modules.auth.models import User

        owner = await db.get(User, purchase.user_id)
        if owner is not None and purchase.purchase_token_encrypted:
            provider = otp_provider or get_one_time_purchase_provider(settings)
            await retry_consume_credit_purchase(
                db, owner, purchase.id, settings, provider=provider
            )
    return "processed"


async def _handle_voided_purchase(
    db: AsyncSession,
    parsed: ParsedRTDNNotification,
) -> str:
    purchase = (
        await db.execute(
            select(CreditPurchase).where(
                CreditPurchase.purchase_token_hash == parsed.purchase_token_hash
            )
        )
    ).scalar_one_or_none()
    if purchase is not None:
        await mark_credit_purchase_revoked(db, purchase.id, reason="rtdn_voided_purchase")
        return "reconciliation_required" if purchase.granted_credits > 0 else "processed"

    sub = (
        await db.execute(
            select(UserSubscription).where(
                UserSubscription.purchase_token_hash == parsed.purchase_token_hash
            )
        )
    ).scalar_one_or_none()
    if sub is not None:
        if sub.status != SubscriptionStatus.REVOKED.value:
            sub.status = SubscriptionStatus.REVOKED.value
            sub.auto_renewing = False
            sub.last_verified_at = datetime.now(UTC)
            await db.commit()
        return "processed"

    return "unmatched"


async def get_reconciliation_summary(db: AsyncSession) -> dict[str, int]:
    """Read-only summary of pending RTDN/purchase reconciliation items."""
    statuses = ("failed_retryable", "unmatched", "reconciliation_required")
    counts: dict[str, int] = {}
    for st in statuses:
        counts[f"rtdn_{st}"] = int(
            (
                await db.execute(
                    select(func.count(GooglePlayRTDNEvent.id)).where(
                        GooglePlayRTDNEvent.processing_status == st
                    )
                )
            ).scalar_one()
            or 0
        )
    counts["purchases_consume_pending"] = int(
        (
            await db.execute(
                select(func.count(CreditPurchase.id)).where(
                    CreditPurchase.consumption_state == "consume_pending_retry"
                )
            )
        ).scalar_one()
        or 0
    )
    return counts
