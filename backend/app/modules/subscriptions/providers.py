"""Google Play subscription verification provider abstraction (live v2 API + mock)."""

from __future__ import annotations

import hashlib
import logging
from abc import ABC, abstractmethod
from collections.abc import Awaitable, Callable
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta
from urllib.parse import quote

import httpx

from app.core.config import Settings
from app.core.exceptions import BadRequestError, ExternalServiceError

from .schemas import SubscriptionStatus

logger = logging.getLogger("techhub.subscriptions.provider")

_ANDROID_PUBLISHER_BASE = "https://androidpublisher.googleapis.com/androidpublisher/v3"

_GOOGLE_PLAY_STATE_MAP: dict[str, SubscriptionStatus] = {
    "SUBSCRIPTION_STATE_PENDING": SubscriptionStatus.PENDING,
    "SUBSCRIPTION_STATE_ACTIVE": SubscriptionStatus.ACTIVE,
    "SUBSCRIPTION_STATE_IN_GRACE_PERIOD": SubscriptionStatus.GRACE_PERIOD,
    "SUBSCRIPTION_STATE_ON_HOLD": SubscriptionStatus.ACCOUNT_HOLD,
    "SUBSCRIPTION_STATE_PAUSED": SubscriptionStatus.PAUSED,
    "SUBSCRIPTION_STATE_CANCELED": SubscriptionStatus.CANCELLED,
    "SUBSCRIPTION_STATE_EXPIRED": SubscriptionStatus.EXPIRED,
    "SUBSCRIPTION_STATE_REVOKED": SubscriptionStatus.REVOKED,
}

AccessTokenProvider = Callable[[], Awaitable[str]]


def mask_purchase_token(token: str) -> str:
    """Return a non-reversible masked representation safe for logs."""
    cleaned = token.strip()
    if len(cleaned) <= 8:
        return "***"
    return f"{cleaned[:4]}...{cleaned[-4:]}"


def hash_purchase_token(token: str) -> str:
    """Return SHA-256 hex digest of a purchase token for unique storage."""
    return hashlib.sha256(token.strip().encode("utf-8")).hexdigest()


@dataclass(frozen=True, slots=True)
class VerifiedSubscriptionRecord:
    """Normalized server-verified subscription state returned by a provider adapter."""

    provider: str
    package_name: str
    product_id: str
    base_plan_id: str
    status: SubscriptionStatus
    current_period_start: datetime
    current_period_end: datetime
    auto_renewing: bool
    acknowledgement_state: str
    external_order_id: str | None = None
    linked_purchase_token_hash: str | None = None
    cancelled_at: datetime | None = None


class SubscriptionVerificationProvider(ABC):
    """Provider-neutral subscription verification contract (ready for future RTDN)."""

    @abstractmethod
    async def verify_subscription(
        self,
        *,
        purchase_token: str,
        product_id: str,
        base_plan_id: str | None,
        package_name: str,
    ) -> VerifiedSubscriptionRecord:
        """Verify a purchase token against the authoritative store API."""

    @abstractmethod
    async def acknowledge_subscription(
        self,
        *,
        purchase_token: str,
        product_id: str,
        package_name: str,
    ) -> bool:
        """Acknowledge a verified subscription purchase idempotently."""


class MockSubscriptionProvider(SubscriptionVerificationProvider):
    """Deterministic offline provider strictly restricted to dev/test environments."""

    def __init__(self, settings: Settings) -> None:
        if settings.environment == "production":
            raise ExternalServiceError("Mock subscription provider is forbidden in production.")
        self._settings = settings

    async def verify_subscription(
        self,
        *,
        purchase_token: str,
        product_id: str,
        base_plan_id: str | None,
        package_name: str,
    ) -> VerifiedSubscriptionRecord:
        token = purchase_token.strip()
        if token.startswith("invalid:"):
            raise BadRequestError("Invalid or unrecognized purchase token.")
        if token.startswith("wrong_package:"):
            return self._build(
                package_name="com.other.fake_app",
                product_id=product_id,
                base_plan_id=base_plan_id or self._settings.techhub_premium_monthly_base_plan_id,
                status=SubscriptionStatus.ACTIVE,
                days=30,
                auto_renewing=True,
                token=token,
            )
        if token.startswith("wrong_product:"):
            return self._build(
                package_name=package_name,
                product_id="unexpected_product",
                base_plan_id=base_plan_id or self._settings.techhub_premium_monthly_base_plan_id,
                status=SubscriptionStatus.ACTIVE,
                days=30,
                auto_renewing=True,
                token=token,
            )

        now = datetime.now(UTC)
        resolved_base = base_plan_id or self._settings.techhub_premium_monthly_base_plan_id
        status = SubscriptionStatus.ACTIVE
        days = 30
        auto_renewing = True
        cancelled_at: datetime | None = None

        if token.startswith("valid_yearly:"):
            resolved_base = self._settings.techhub_premium_yearly_base_plan_id
            days = 365
        elif token.startswith("grace:"):
            status = SubscriptionStatus.GRACE_PERIOD
            days = 5
        elif token.startswith("account_hold:"):
            status = SubscriptionStatus.ACCOUNT_HOLD
            days = -1
            auto_renewing = False
        elif token.startswith("paused:"):
            status = SubscriptionStatus.PAUSED
            days = -1
            auto_renewing = False
        elif token.startswith("cancelled:"):
            status = SubscriptionStatus.CANCELLED
            days = 15
            auto_renewing = False
            cancelled_at = now
        elif token.startswith("expired:"):
            status = SubscriptionStatus.EXPIRED
            days = -5
            auto_renewing = False
        elif token.startswith("revoked:"):
            status = SubscriptionStatus.REVOKED
            days = -1
            auto_renewing = False
        elif token.startswith("pending:"):
            status = SubscriptionStatus.PENDING
            days = 0
            auto_renewing = False
        elif token.startswith("renew:"):
            status = SubscriptionStatus.ACTIVE
            days = 60

        return self._build(
            package_name=package_name,
            product_id=product_id,
            base_plan_id=resolved_base,
            status=status,
            days=days,
            auto_renewing=auto_renewing,
            cancelled_at=cancelled_at,
            token=token,
        )

    async def acknowledge_subscription(
        self,
        *,
        purchase_token: str,
        product_id: str,
        package_name: str,
    ) -> bool:
        return not purchase_token.strip().startswith("ack_fail:")

    @staticmethod
    def _build(
        *,
        package_name: str,
        product_id: str,
        base_plan_id: str,
        status: SubscriptionStatus,
        days: int,
        auto_renewing: bool,
        token: str,
        cancelled_at: datetime | None = None,
    ) -> VerifiedSubscriptionRecord:
        now = datetime.now(UTC)
        start = now - timedelta(days=1) if days >= 0 else now + timedelta(days=days - 30)
        end = now + timedelta(days=days)
        order_ref = f"mock_order_{hash_purchase_token(token)[:16]}"
        return VerifiedSubscriptionRecord(
            provider="mock",
            package_name=package_name,
            product_id=product_id,
            base_plan_id=base_plan_id,
            status=status,
            current_period_start=start,
            current_period_end=end,
            auto_renewing=auto_renewing,
            acknowledgement_state="ACKNOWLEDGEMENT_STATE_PENDING",
            external_order_id=order_ref,
            cancelled_at=cancelled_at,
        )


async def _default_google_access_token(service_account_json: str | None) -> str:
    """Obtain an Android Publisher OAuth2 token via `google-auth` (no custom crypto)."""
    if not service_account_json or not service_account_json.strip():
        raise ExternalServiceError(
            "Google Play subscription verification is not configured on the server."
        )
    try:
        import json

        from google.auth.transport.requests import Request as GoogleAuthRequest
        from google.oauth2 import service_account
    except ImportError as exc:
        raise ExternalServiceError(
            "Live Google Play auth requires `google-auth` installed on the server."
        ) from exc

    info = json.loads(service_account_json)
    creds = service_account.Credentials.from_service_account_info(
        info,
        scopes=["https://www.googleapis.com/auth/androidpublisher"],
    )
    creds.refresh(GoogleAuthRequest())
    if not creds.token:
        raise ExternalServiceError("Failed to obtain Google Play OAuth2 access token.")
    return str(creds.token)


class GooglePlaySubscriptionProvider(SubscriptionVerificationProvider):
    """Official Google Play Developer API subscriptions v2 verification adapter."""

    def __init__(
        self,
        settings: Settings,
        *,
        http_client: httpx.AsyncClient | None = None,
        access_token_provider: AccessTokenProvider | None = None,
    ) -> None:
        self._settings = settings
        self._http_client = http_client
        self._access_token_provider = access_token_provider

    async def _get_token(self) -> str:
        if self._access_token_provider is not None:
            return await self._access_token_provider()
        return await _default_google_access_token(self._settings.google_play_service_account_json)

    async def verify_subscription(
        self,
        *,
        purchase_token: str,
        product_id: str,
        base_plan_id: str | None,
        package_name: str,
    ) -> VerifiedSubscriptionRecord:
        bearer = await self._get_token()
        pkg = quote(package_name.strip(), safe="")
        tok = quote(purchase_token.strip(), safe="")
        url = f"{_ANDROID_PUBLISHER_BASE}/applications/{pkg}/purchases/subscriptionsv2/tokens/{tok}"
        headers = {"Authorization": f"Bearer {bearer}", "Accept": "application/json"}

        try:
            if self._http_client is not None:
                resp = await self._http_client.get(url, headers=headers, timeout=15.0)
            else:
                async with httpx.AsyncClient(timeout=15.0) as client:
                    resp = await client.get(url, headers=headers)
        except httpx.HTTPError as exc:
            logger.warning(
                "Google Play verify transport error token=%s", mask_purchase_token(purchase_token)
            )
            raise ExternalServiceError("Google Play verification service unavailable.") from exc

        if resp.status_code in {400, 404, 410}:
            raise BadRequestError("Invalid or expired Google Play purchase token.")
        if resp.status_code in {401, 403}:
            raise ExternalServiceError("Google Play API authentication rejected.")
        if resp.status_code >= 500 or resp.status_code == 429:
            raise ExternalServiceError("Google Play verification temporarily unavailable.")
        if resp.status_code != 200:
            raise ExternalServiceError("Unexpected Google Play verification response.")

        try:
            payload = resp.json()
        except ValueError as exc:
            raise ExternalServiceError("Malformed Google Play verification response.") from exc
        if not isinstance(payload, dict):
            raise ExternalServiceError("Malformed Google Play verification response.")

        fallback_base = base_plan_id or self._settings.techhub_premium_monthly_base_plan_id
        return parse_google_play_subscription_v2(
            payload,
            package_name=package_name,
            fallback_product_id=product_id,
            fallback_base_plan_id=fallback_base,
            expected_product_id=product_id,
        )

    async def acknowledge_subscription(
        self,
        *,
        purchase_token: str,
        product_id: str,
        package_name: str,
    ) -> bool:
        bearer = await self._get_token()
        pkg = quote(package_name.strip(), safe="")
        prod = quote(product_id.strip(), safe="")
        tok = quote(purchase_token.strip(), safe="")
        url = (
            f"{_ANDROID_PUBLISHER_BASE}/applications/{pkg}/purchases/subscriptions/"
            f"{prod}/tokens/{tok}:acknowledge"
        )
        headers = {"Authorization": f"Bearer {bearer}", "Content-Type": "application/json"}

        try:
            if self._http_client is not None:
                resp = await self._http_client.post(url, headers=headers, json={}, timeout=15.0)
            else:
                async with httpx.AsyncClient(timeout=15.0) as client:
                    resp = await client.post(url, headers=headers, json={})
        except httpx.HTTPError:
            logger.warning(
                "Google Play acknowledge transport error token=%s",
                mask_purchase_token(purchase_token),
            )
            return False

        return resp.status_code in {200, 204}


def parse_google_play_subscription_v2(
    payload: dict,
    *,
    package_name: str,
    fallback_product_id: str,
    fallback_base_plan_id: str,
    expected_product_id: str | None = None,
) -> VerifiedSubscriptionRecord:
    """Parse an official purchases.subscriptionsv2.get response payload."""
    raw_state = str(payload.get("subscriptionState", ""))
    status = _GOOGLE_PLAY_STATE_MAP.get(raw_state, SubscriptionStatus.PENDING)
    line_items = payload.get("lineItems") or []
    if not isinstance(line_items, list) or not line_items:
        raise BadRequestError("Google Play response is missing subscription lineItems.")

    # Select the matching product line item when multiple items are present.
    selected_item = line_items[0]
    if expected_product_id:
        for candidate in line_items:
            if isinstance(candidate, dict) and candidate.get("productId") == expected_product_id:
                selected_item = candidate
                break
    if not isinstance(selected_item, dict):
        raise ExternalServiceError("Malformed Google Play lineItem entry.")

    product_id = str(selected_item.get("productId") or fallback_product_id)
    offer_details = selected_item.get("offerDetails") or {}
    base_plan_id = str(offer_details.get("basePlanId") or fallback_base_plan_id)
    auto_renew = selected_item.get("autoRenewingPlan") or {}
    auto_renewing = bool(auto_renew.get("autoRenewEnabled", False))

    raw_start = payload.get("startTime")
    raw_expiry = selected_item.get("expiryTime")
    now = datetime.now(UTC)
    start_dt = _parse_rfc3339(raw_start) or now
    expiry_dt = _parse_rfc3339(raw_expiry) or now

    linked_raw = payload.get("linkedPurchaseToken")
    linked_hash = hash_purchase_token(str(linked_raw)) if linked_raw else None
    ack = str(payload.get("acknowledgementState") or "unknown")
    order_id = payload.get("latestOrderId")
    cancel_ctx = payload.get("canceledStateContext")
    cancelled_at = now if (status == SubscriptionStatus.CANCELLED or cancel_ctx) else None

    return VerifiedSubscriptionRecord(
        provider="google_play",
        package_name=package_name,
        product_id=product_id,
        base_plan_id=base_plan_id,
        status=status,
        current_period_start=start_dt,
        current_period_end=expiry_dt,
        auto_renewing=auto_renewing,
        acknowledgement_state=ack,
        external_order_id=str(order_id) if order_id else None,
        linked_purchase_token_hash=linked_hash,
        cancelled_at=cancelled_at,
    )


def _parse_rfc3339(value: object) -> datetime | None:
    if not value or not isinstance(value, str):
        return None
    try:
        return datetime.fromisoformat(value.replace("Z", "+00:00"))
    except ValueError:
        return None


def get_subscription_provider(settings: Settings) -> SubscriptionVerificationProvider:
    """Resolve the configured subscription verification provider safely."""
    mode = settings.google_play_subscription_provider
    if mode == "mock":
        if settings.environment == "production":
            raise ExternalServiceError("Mock subscription provider is forbidden in production.")
        return MockSubscriptionProvider(settings)
    if mode == "google_play":
        return GooglePlaySubscriptionProvider(settings)
    raise ExternalServiceError("Google Play subscriptions are not configured yet.")
