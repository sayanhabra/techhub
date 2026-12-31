"""Phase M.4 Google Play Premium Subscription backend tests (mocked store API)."""

from datetime import UTC, datetime, timedelta

import pytest
from httpx import ASGITransport, AsyncClient
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from app.core.config import Settings
from app.core.database import get_db
from app.main import create_app
from app.modules.ai.models import AICreditBalance
from app.modules.ai.service import get_or_refresh_credits
from app.modules.entitlements.models import InternalTester
from app.modules.entitlements.schemas import AccessLevel
from app.modules.entitlements.service import resolve_entitlements
from app.modules.subscriptions.providers import (
    hash_purchase_token,
    mask_purchase_token,
    parse_google_play_subscription_v2,
)
from app.modules.subscriptions.schemas import SubscriptionStatus


def _mock_settings() -> Settings:
    return Settings(
        _env_file=None,
        environment="test",
        jwt_secret_key="test-suite-secret-key-at-least-32-bytes-long",
        database_url="sqlite+aiosqlite:///:memory:",
        ai_provider="stub",
        ai_free_daily_credits=3,
        google_play_subscription_provider="mock",
        google_play_package_name="com.techhub.techhub_app",
        techhub_premium_product_id="techhub_premium",
        techhub_premium_monthly_base_plan_id="monthly",
        techhub_premium_yearly_base_plan_id="yearly",
        premium_monthly_ai_credits=100,
        premium_yearly_monthly_ai_credits=100,
        internal_tester_entitlements_enabled=True,
    )


async def _make_client(db_engine, settings: Settings) -> AsyncClient:
    app = create_app(settings)
    maker = async_sessionmaker(bind=db_engine, class_=AsyncSession, expire_on_commit=False)

    async def override_get_db():
        async with maker() as s:
            yield s

    app.dependency_overrides[get_db] = override_get_db
    return AsyncClient(transport=ASGITransport(app=app), base_url="http://test")


@pytest.mark.asyncio
async def test_plans_and_unauthorized_access(db_engine, user_headers):
    cfg = _mock_settings()
    async with await _make_client(db_engine, cfg) as ac:
        plans_res = await ac.get("/api/v1/subscriptions/plans")
        assert plans_res.status_code == 200
        plans = plans_res.json()
        assert len(plans) == 2
        codes = {p["code"] for p in plans}
        assert codes == {"premium_monthly", "premium_yearly"}
        for p in plans:
            assert p["google_play_product_id"] == "techhub_premium"
            assert p["monthly_ai_credits"] == 100
            assert p["configured"] is True

        # Unauthenticated calls rejected
        assert (await ac.get("/api/v1/subscriptions/current")).status_code == 401
        assert (
            await ac.post(
                "/api/v1/subscriptions/google-play/verify",
                json={"purchase_token": "valid_monthly:t1", "product_id": "techhub_premium"},
            )
        ).status_code == 401

        cur = await ac.get("/api/v1/subscriptions/current", headers=user_headers)
        assert cur.status_code == 200
        assert cur.json()["has_active_subscription"] is False
        assert cur.json()["effective_access_level"] == "free"


@pytest.mark.asyncio
async def test_monthly_yearly_grants_duplicate_and_restore(
    db_engine, db_session, regular_user, user_headers
):
    cfg = _mock_settings()
    headers = user_headers
    async with await _make_client(db_engine, cfg) as ac:
        # Monthly verify grants 100 credits once
        r1 = await ac.post(
            "/api/v1/subscriptions/google-play/verify",
            headers=headers,
            json={
                "purchase_token": "valid_monthly:abc12345",
                "product_id": "techhub_premium",
                "base_plan_id": "monthly",
            },
        )
        assert r1.status_code == 200
        body = r1.json()
        assert body["premium_enabled"] is True
        assert body["credits_granted"] == 100
        assert body["already_granted"] is False
        assert body["needs_acknowledgement"] is False
        assert body["subscription"]["acknowledgement_state"] == (
            "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED"
        )
        assert "valid_monthly:abc12345" not in r1.text

        # Duplicate verify must NOT grant credits twice
        r2 = await ac.post(
            "/api/v1/subscriptions/google-play/verify",
            headers=headers,
            json={"purchase_token": "valid_monthly:abc12345", "product_id": "techhub_premium"},
        )
        assert r2.status_code == 200
        assert r2.json()["credits_granted"] == 0
        assert r2.json()["already_granted"] is True

        # Restore must NOT grant credits twice
        r3 = await ac.post(
            "/api/v1/subscriptions/google-play/restore",
            headers=headers,
            json={"purchase_token": "valid_monthly:abc12345", "product_id": "techhub_premium"},
        )
        assert r3.status_code == 200
        assert r3.json()["credits_granted"] == 0
        assert r3.json()["already_granted"] is True

        # Yearly plan grants 100 monthly credits, NOT 1200 upfront
        y1 = await ac.post(
            "/api/v1/subscriptions/google-play/verify",
            headers=headers,
            json={
                "purchase_token": "valid_yearly:yr999999",
                "product_id": "techhub_premium",
                "base_plan_id": "yearly",
            },
        )
        assert y1.status_code == 200
        assert y1.json()["credits_granted"] == 100
        assert y1.json()["subscription"]["base_plan_id"] == "yearly"


@pytest.mark.asyncio
async def test_invalid_product_package_token_and_cross_user_replay(
    db_engine, regular_user, admin_user, user_headers, admin_headers
):
    cfg = _mock_settings()
    h_user = user_headers
    h_admin = admin_headers
    async with await _make_client(db_engine, cfg) as ac:
        assert (
            await ac.post(
                "/api/v1/subscriptions/google-play/verify",
                headers=h_user,
                json={"purchase_token": "invalid:badtoken", "product_id": "techhub_premium"},
            )
        ).status_code == 400
        assert (
            await ac.post(
                "/api/v1/subscriptions/google-play/verify",
                headers=h_user,
                json={"purchase_token": "valid_monthly:t1", "product_id": "other_product"},
            )
        ).status_code == 400
        assert (
            await ac.post(
                "/api/v1/subscriptions/google-play/verify",
                headers=h_user,
                json={"purchase_token": "wrong_package:t1", "product_id": "techhub_premium"},
            )
        ).status_code == 400

        # User 1 claims token
        ok = await ac.post(
            "/api/v1/subscriptions/google-play/verify",
            headers=h_user,
            json={"purchase_token": "valid_monthly:sharedtok", "product_id": "techhub_premium"},
        )
        assert ok.status_code == 200

        # User 2 cannot replay or restore User 1's purchase token
        replay = await ac.post(
            "/api/v1/subscriptions/google-play/verify",
            headers=h_admin,
            json={"purchase_token": "valid_monthly:sharedtok", "product_id": "techhub_premium"},
        )
        assert replay.status_code == 409
        restore_replay = await ac.post(
            "/api/v1/subscriptions/google-play/restore",
            headers=h_admin,
            json={"purchase_token": "valid_monthly:sharedtok", "product_id": "techhub_premium"},
        )
        assert restore_replay.status_code == 409


@pytest.mark.asyncio
async def test_lifecycle_states_and_wallet_survival(
    db_engine, db_session, regular_user, user_headers
):
    cfg = _mock_settings()
    headers = user_headers
    bal = await get_or_refresh_credits(db_session, regular_user, settings=cfg)
    bal.purchased_credits = 25
    bal.paid_credits = 7
    await db_session.commit()

    async with await _make_client(db_engine, cfg) as ac:
        for prefix, expected_status, expected_premium in [
            ("account_hold:", "account_hold", False),
            ("paused:", "paused", False),
            ("expired:", "expired", False),
            ("revoked:", "revoked", False),
            ("pending:", "pending", False),
            ("cancelled:", "cancelled", True),
            ("grace:", "grace_period", True),
        ]:
            res = await ac.post(
                "/api/v1/subscriptions/google-play/verify",
                headers=headers,
                json={"purchase_token": f"{prefix}tok12345", "product_id": "techhub_premium"},
            )
            assert res.status_code == 200
            data = res.json()
            assert data["subscription"]["status"] == expected_status
            assert data["premium_enabled"] is expected_premium

    after = (
        await db_session.execute(
            select(AICreditBalance).where(AICreditBalance.user_id == regular_user.id)
        )
    ).scalar_one()
    assert after.purchased_credits == 25
    assert after.paid_credits == 7
    assert after.free_daily_remaining == cfg.ai_free_daily_credits


@pytest.mark.asyncio
async def test_tester_preserved_and_production_rejects_mock(db_session, regular_user, admin_user):
    cfg = _mock_settings()
    tester = InternalTester(
        user_id=regular_user.id,
        enabled=True,
        expires_at=datetime.now(UTC) + timedelta(days=30),
        ai_credit_allowance=200,
        created_by=admin_user.id,
    )
    db_session.add(tester)
    await db_session.commit()

    ent = await resolve_entitlements(db_session, regular_user, cfg)
    assert ent.access_level == AccessLevel.INTERNAL_TESTER
    assert ent.ads_enabled is False

    # Production MUST reject mock subscription provider
    with pytest.raises(ValueError, match="Mock Google Play"):
        Settings(
            _env_file=None,
            environment="production",
            debug=False,
            jwt_secret_key="X9!kL2#mP8$qR4&vW7*zB5^nC1@tY6+uJ",
            cors_origins=["https://api.techhub.in"],
            database_url="postgresql+asyncpg://produser:StrongProdPass99@db.internal:5432/techhub",
            migration_database_url=None,
            google_play_subscription_provider="mock",
        )


def test_google_play_v2_parser_and_token_masking():
    assert mask_purchase_token("abcdefghijklmnop") == "abcd...mnop"
    assert mask_purchase_token("short") == "***"
    assert len(hash_purchase_token("secret_tok")) == 64

    parsed = parse_google_play_subscription_v2(
        {
            "subscriptionState": "SUBSCRIPTION_STATE_ACTIVE",
            "startTime": "2026-12-01T00:00:00Z",
            "latestOrderId": "GPA.1234-5678",
            "acknowledgementState": "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED",
            "lineItems": [
                {
                    "productId": "techhub_premium",
                    "expiryTime": "2027-01-01T00:00:00Z",
                    "autoRenewingPlan": {"autoRenewEnabled": True},
                    "offerDetails": {"basePlanId": "monthly"},
                }
            ],
        },
        package_name="com.techhub.techhub_app",
        fallback_product_id="techhub_premium",
        fallback_base_plan_id="monthly",
    )
    assert parsed.status == SubscriptionStatus.ACTIVE
    assert parsed.auto_renewing is True
    assert parsed.external_order_id == "GPA.1234-5678"
    assert parsed.base_plan_id == "monthly"
