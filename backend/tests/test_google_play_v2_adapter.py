"""Tests for real GooglePlaySubscriptionProvider HTTP adapter via httpx.MockTransport."""

import json

import httpx
import pytest

from app.core.config import Settings
from app.core.exceptions import BadRequestError, ConflictError, ExternalServiceError
from app.modules.subscriptions.models import UserSubscription
from app.modules.subscriptions.providers import (
    GooglePlaySubscriptionProvider,
    hash_purchase_token,
)
from app.modules.subscriptions.schemas import GooglePlayVerifyRequest, SubscriptionStatus
from app.modules.subscriptions.service import verify_and_sync_google_play_subscription


def _settings(**overrides) -> Settings:
    data: dict = {
        "_env_file": None,
        "environment": "test",
        "jwt_secret_key": "test-suite-secret-key-at-least-32-bytes-long",
        "database_url": "sqlite+aiosqlite:///:memory:",
        "ai_provider": "stub",
        "google_play_subscription_provider": "google_play",
        "google_play_package_name": "com.techhub.techhub_app",
        "techhub_premium_product_id": "techhub_premium",
        "techhub_premium_monthly_base_plan_id": "monthly",
        "techhub_premium_yearly_base_plan_id": "yearly",
    }
    data.update(overrides)
    return Settings(**data)


async def _fake_bearer() -> str:
    return "fake-oauth2-bearer-token"


def _v2_payload(
    *,
    state: str = "SUBSCRIPTION_STATE_ACTIVE",
    product_id: str = "techhub_premium",
    base_plan_id: str = "monthly",
    ack: str = "ACKNOWLEDGEMENT_STATE_PENDING",
    linked: str | None = None,
) -> dict:
    body: dict = {
        "subscriptionState": state,
        "startTime": "2026-12-01T00:00:00Z",
        "latestOrderId": "GPA.9999-1111",
        "acknowledgementState": ack,
        "lineItems": [
            {
                "productId": "other_addon",
                "expiryTime": "2027-01-01T00:00:00Z",
                "offerDetails": {"basePlanId": "addon"},
            },
            {
                "productId": product_id,
                "expiryTime": "2027-02-01T00:00:00Z",
                "autoRenewingPlan": {"autoRenewEnabled": True},
                "offerDetails": {"basePlanId": base_plan_id},
            },
        ],
    }
    if linked:
        body["linkedPurchaseToken"] = linked
    return body


@pytest.mark.asyncio
async def test_google_play_v2_verify_and_acknowledge_success():
    seen: list[tuple[str, str]] = []

    def handler(request: httpx.Request) -> httpx.Response:
        seen.append((request.method, str(request.url)))
        assert request.headers.get("Authorization") == "Bearer fake-oauth2-bearer-token"
        if request.method == "GET":
            return httpx.Response(200, json=_v2_payload())
        return httpx.Response(204)

    async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as http:
        provider = GooglePlaySubscriptionProvider(
            _settings(), http_client=http, access_token_provider=_fake_bearer
        )
        rec = await provider.verify_subscription(
            purchase_token="tok_live_123456",
            product_id="techhub_premium",
            base_plan_id="monthly",
            package_name="com.techhub.techhub_app",
        )
        assert rec.status == SubscriptionStatus.ACTIVE
        assert rec.product_id == "techhub_premium"
        assert rec.base_plan_id == "monthly"
        assert rec.auto_renewing is True
        assert rec.acknowledgement_state == "ACKNOWLEDGEMENT_STATE_PENDING"
        assert await provider.acknowledge_subscription(
            purchase_token="tok_live_123456",
            product_id="techhub_premium",
            package_name="com.techhub.techhub_app",
        )

    assert len(seen) == 2
    assert seen[0][0] == "GET"
    assert "/purchases/subscriptionsv2/tokens/tok_live_123456" in seen[0][1]
    assert seen[1][0] == "POST"
    assert ":acknowledge" in seen[1][1]


@pytest.mark.asyncio
@pytest.mark.parametrize(
    ("status_code", "body", "exc_cls"),
    [
        (404, {"error": "not found"}, BadRequestError),
        (410, {"error": "gone"}, BadRequestError),
        (401, {"error": "unauth"}, ExternalServiceError),
        (500, {"error": "boom"}, ExternalServiceError),
        (200, "not-json", ExternalServiceError),
        (200, json.dumps({"subscriptionState": "SUBSCRIPTION_STATE_ACTIVE"}), BadRequestError),
    ],
)
async def test_google_play_v2_error_mapping(status_code, body, exc_cls):
    def handler(_request: httpx.Request) -> httpx.Response:
        if isinstance(body, dict):
            return httpx.Response(status_code, json=body)
        return httpx.Response(status_code, text=body)

    async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as http:
        provider = GooglePlaySubscriptionProvider(
            _settings(), http_client=http, access_token_provider=_fake_bearer
        )
        with pytest.raises(exc_cls):
            await provider.verify_subscription(
                purchase_token="tok_err_123456",
                product_id="techhub_premium",
                base_plan_id="monthly",
                package_name="com.techhub.techhub_app",
            )


@pytest.mark.asyncio
async def test_linked_token_cross_user_rejected(db_session, regular_user, admin_user):
    cfg = _settings()
    prior_tok = "tok_owned_by_admin_12345"
    # Seed an existing subscription owned by admin_user
    from app.modules.subscriptions.service import ensure_default_plans

    plans = await ensure_default_plans(db_session, cfg)
    db_session.add(
        UserSubscription(
            user_id=admin_user.id,
            plan_id=plans[0].id,
            status="active",
            provider="google_play",
            purchase_token_hash=hash_purchase_token(prior_tok),
        )
    )
    await db_session.commit()

    def handler(_request: httpx.Request) -> httpx.Response:
        return httpx.Response(200, json=_v2_payload(linked=prior_tok))

    async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as http:
        provider = GooglePlaySubscriptionProvider(
            cfg, http_client=http, access_token_provider=_fake_bearer
        )
        with pytest.raises(ConflictError, match="Linked purchase token"):
            await verify_and_sync_google_play_subscription(
                db_session,
                regular_user,
                GooglePlayVerifyRequest(
                    purchase_token="tok_new_attacker_12345",
                    product_id="techhub_premium",
                ),
                cfg,
                provider=provider,
            )


@pytest.mark.asyncio
async def test_ack_failure_is_retryable_and_keeps_needs_ack(db_session, regular_user):
    cfg = _settings(google_play_subscription_provider="mock")
    res = await verify_and_sync_google_play_subscription(
        db_session,
        regular_user,
        GooglePlayVerifyRequest(
            purchase_token="ack_fail:tok_retry_12345",
            product_id="techhub_premium",
        ),
        cfg,
    )
    assert res.premium_enabled is True
    assert res.needs_acknowledgement is True
    assert res.subscription.acknowledgement_state == "ACKNOWLEDGEMENT_STATE_PENDING"
    assert res.credits_granted == 100


@pytest.mark.asyncio
async def test_missing_service_account_fails_closed():
    provider = GooglePlaySubscriptionProvider(_settings())
    with pytest.raises(ExternalServiceError, match="not configured"):
        await provider.verify_subscription(
            purchase_token="tok_unconf_12345",
            product_id="techhub_premium",
            base_plan_id="monthly",
            package_name="com.techhub.techhub_app",
        )
