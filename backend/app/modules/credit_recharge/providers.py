"""Google Play one-time consumable purchase verification and consumption adapters."""

from __future__ import annotations

import logging
from abc import ABC, abstractmethod
from dataclasses import dataclass
from datetime import UTC, datetime
from urllib.parse import quote

import httpx

from app.core.config import Settings
from app.core.exceptions import BadRequestError, ExternalServiceError
from app.modules.subscriptions.providers import (
    AccessTokenProvider,
    _default_google_access_token,
    hash_purchase_token,
    mask_purchase_token,
)

logger = logging.getLogger("techhub.credit_recharge.provider")

_ANDROID_PUBLISHER_BASE = "https://androidpublisher.googleapis.com/androidpublisher/v3"


@dataclass(frozen=True, slots=True)
class VerifiedProductPurchase:
    """Normalized server-verified Google Play one-time product purchase state."""

    provider: str
    package_name: str
    product_id: str
    purchase_state: str  # pending | purchased | canceled
    consumption_state: str  # not_consumed | consumed
    acknowledgement_state: str
    external_order_id: str | None = None
    purchased_at: datetime | None = None


class OneTimePurchaseProvider(ABC):
    """Provider-neutral contract for verifying and consuming one-time credit packs."""

    @abstractmethod
    async def verify_product_purchase(
        self,
        *,
        purchase_token: str,
        product_id: str,
        package_name: str,
    ) -> VerifiedProductPurchase:
        """Verify a consumable purchase token against the store API."""

    @abstractmethod
    async def consume_product_purchase(
        self,
        *,
        purchase_token: str,
        product_id: str,
        package_name: str,
    ) -> bool:
        """Consume a verified consumable purchase token idempotently."""


class MockOneTimePurchaseProvider(OneTimePurchaseProvider):
    """Deterministic offline provider strictly restricted to dev/test environments."""

    def __init__(self, settings: Settings) -> None:
        if settings.environment == "production":
            raise ExternalServiceError("Mock credit purchase provider is forbidden in production.")

    async def verify_product_purchase(
        self,
        *,
        purchase_token: str,
        product_id: str,
        package_name: str,
    ) -> VerifiedProductPurchase:
        tok = purchase_token.strip()
        if tok.startswith("invalid:"):
            raise BadRequestError("Invalid or unrecognized credit purchase token.")
        if tok.startswith("wrong_package:"):
            return VerifiedProductPurchase(
                provider="mock",
                package_name="com.other.fake_app",
                product_id=product_id,
                purchase_state="purchased",
                consumption_state="not_consumed",
                acknowledgement_state="ACKNOWLEDGEMENT_STATE_PENDING",
                external_order_id=f"mock_gp_{hash_purchase_token(tok)[:16]}",
                purchased_at=datetime.now(UTC),
            )
        if tok.startswith("wrong_product:"):
            return VerifiedProductPurchase(
                provider="mock",
                package_name=package_name,
                product_id="unexpected_pack",
                purchase_state="purchased",
                consumption_state="not_consumed",
                acknowledgement_state="ACKNOWLEDGEMENT_STATE_PENDING",
                external_order_id=f"mock_gp_{hash_purchase_token(tok)[:16]}",
                purchased_at=datetime.now(UTC),
            )
        if tok.startswith("pending:"):
            return VerifiedProductPurchase(
                provider="mock",
                package_name=package_name,
                product_id=product_id,
                purchase_state="pending",
                consumption_state="not_consumed",
                acknowledgement_state="ACKNOWLEDGEMENT_STATE_PENDING",
                external_order_id=f"mock_gp_{hash_purchase_token(tok)[:16]}",
                purchased_at=datetime.now(UTC),
            )
        if tok.startswith("canceled:"):
            return VerifiedProductPurchase(
                provider="mock",
                package_name=package_name,
                product_id=product_id,
                purchase_state="canceled",
                consumption_state="not_consumed",
                acknowledgement_state="ACKNOWLEDGEMENT_STATE_PENDING",
                external_order_id=f"mock_gp_{hash_purchase_token(tok)[:16]}",
                purchased_at=datetime.now(UTC),
            )
        if tok.startswith("already_consumed:"):
            return VerifiedProductPurchase(
                provider="mock",
                package_name=package_name,
                product_id=product_id,
                purchase_state="purchased",
                consumption_state="consumed",
                acknowledgement_state="ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED",
                external_order_id=f"mock_gp_{hash_purchase_token(tok)[:16]}",
                purchased_at=datetime.now(UTC),
            )
        return VerifiedProductPurchase(
            provider="mock",
            package_name=package_name,
            product_id=product_id,
            purchase_state="purchased",
            consumption_state="not_consumed",
            acknowledgement_state="ACKNOWLEDGEMENT_STATE_PENDING",
            external_order_id=f"mock_gp_{hash_purchase_token(tok)[:16]}",
            purchased_at=datetime.now(UTC),
        )

    async def consume_product_purchase(
        self,
        *,
        purchase_token: str,
        product_id: str,
        package_name: str,
    ) -> bool:
        return not purchase_token.strip().startswith("consume_fail:")


class GooglePlayOneTimePurchaseProvider(OneTimePurchaseProvider):
    """Google Play Developer API one-time product verify + consume adapter."""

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

    async def verify_product_purchase(
        self,
        *,
        purchase_token: str,
        product_id: str,
        package_name: str,
    ) -> VerifiedProductPurchase:
        bearer = await self._get_token()
        pkg = quote(package_name.strip(), safe="")
        prod = quote(product_id.strip(), safe="")
        tok = quote(purchase_token.strip(), safe="")
        url = (
            f"{_ANDROID_PUBLISHER_BASE}/applications/{pkg}/purchases/products/"
            f"{prod}/tokens/{tok}"
        )
        headers = {"Authorization": f"Bearer {bearer}", "Accept": "application/json"}
        try:
            if self._http_client is not None:
                resp = await self._http_client.get(url, headers=headers, timeout=15.0)
            else:
                async with httpx.AsyncClient(timeout=15.0) as client:
                    resp = await client.get(url, headers=headers)
        except httpx.HTTPError as exc:
            logger.warning(
                "Google Play product verify error token=%s", mask_purchase_token(purchase_token)
            )
            raise ExternalServiceError("Google Play verification service unavailable.") from exc

        if resp.status_code in {400, 404, 410}:
            raise BadRequestError("Invalid or expired Google Play product purchase token.")
        if resp.status_code in {401, 403}:
            raise ExternalServiceError("Google Play API authentication rejected.")
        if resp.status_code >= 500 or resp.status_code == 429:
            raise ExternalServiceError("Google Play verification temporarily unavailable.")
        if resp.status_code != 200:
            raise ExternalServiceError("Unexpected Google Play product verification response.")

        try:
            payload = resp.json()
        except ValueError as exc:
            raise ExternalServiceError("Malformed Google Play product response.") from exc
        if not isinstance(payload, dict):
            raise ExternalServiceError("Malformed Google Play product response.")

        # Official ProductPurchase states: 0=Purchased, 1=Canceled, 2=Pending
        raw_state = payload.get("purchaseState")
        state = {0: "purchased", 1: "canceled", 2: "pending"}.get(raw_state, "pending")
        # Official consumptionState: 0=Yet to be consumed, 1=Consumed
        cons_state = "consumed" if payload.get("consumptionState") == 1 else "not_consumed"
        ack = (
            "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED"
            if payload.get("acknowledgementState") == 1
            else "ACKNOWLEDGEMENT_STATE_PENDING"
        )
        order_id = payload.get("orderId")
        raw_ms = payload.get("purchaseTimeMillis")
        purchased_at = None
        if raw_ms is not None:
            try:
                purchased_at = datetime.fromtimestamp(int(raw_ms) / 1000.0, tz=UTC)
            except (TypeError, ValueError):
                purchased_at = None

        return VerifiedProductPurchase(
            provider="google_play",
            package_name=package_name,
            product_id=product_id,
            purchase_state=state,
            consumption_state=cons_state,
            acknowledgement_state=ack,
            external_order_id=str(order_id) if order_id else None,
            purchased_at=purchased_at,
        )

    async def consume_product_purchase(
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
            f"{_ANDROID_PUBLISHER_BASE}/applications/{pkg}/purchases/products/"
            f"{prod}/tokens/{tok}:consume"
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
                "Google Play consume transport error token=%s",
                mask_purchase_token(purchase_token),
            )
            return False
        return resp.status_code in {200, 204}


def get_one_time_purchase_provider(settings: Settings) -> OneTimePurchaseProvider:
    mode = settings.google_play_subscription_provider
    if mode == "mock":
        if settings.environment == "production":
            raise ExternalServiceError("Mock credit purchase provider is forbidden in production.")
        return MockOneTimePurchaseProvider(settings)
    if mode == "google_play":
        return GooglePlayOneTimePurchaseProvider(settings)
    raise ExternalServiceError("Google Play credit purchases are not configured yet.")
