"""Phase M.6 Google Play RTDN tests (mocked Pub/Sub OIDC auth & Google Play API)."""

import base64
import json
import sqlite3
from datetime import UTC, datetime, timedelta
from pathlib import Path

import pytest
from alembic.config import Config
from httpx import ASGITransport, AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from alembic import command
from app.core.config import Settings
from app.core.database import get_db
from app.main import create_app
from app.modules.ai.service import get_or_refresh_credits
from app.modules.credit_recharge.models import CreditPurchase
from app.modules.credit_recharge.service import ensure_default_credit_packs
from app.modules.rtdn.auth import verify_pubsub_oidc_token
from app.modules.rtdn.schemas import PubSubMessage, PubSubPushEnvelope
from app.modules.rtdn.service import get_reconciliation_summary, process_rtdn_push
from app.modules.subscriptions.models import UserSubscription
from app.modules.subscriptions.providers import MockSubscriptionProvider, hash_purchase_token
from app.modules.subscriptions.service import ensure_default_plans


def _rtdn_settings(**overrides) -> Settings:
    data: dict = {
        "_env_file": None,
        "environment": "test",
        "jwt_secret_key": "test-suite-secret-key-at-least-32-bytes-long",
        "database_url": "sqlite+aiosqlite:///:memory:",
        "ai_provider": "stub",
        "google_play_subscription_provider": "mock",
        "google_play_rtdn_enabled": True,
        "google_play_rtdn_package_name": "com.techhub.techhub_app",
        "google_play_pubsub_audience": "https://api.techhub.in/api/v1/monetization/google-play/rtdn",
        "google_play_pubsub_service_account_email": "pubsub-rtdn@techhub.iam.gserviceaccount.com",
    }
    data.update(overrides)
    return Settings(**data)


def _envelope(msg_id: str, payload: dict) -> PubSubPushEnvelope:
    encoded = base64.b64encode(json.dumps(payload).encode("utf-8")).decode("ascii")
    return PubSubPushEnvelope(
        message=PubSubMessage(data=encoded, messageId=msg_id),
        subscription="projects/techhub/subscriptions/rtdn-push",
    )


def test_production_rtdn_fails_closed_without_oidc_config():
    with pytest.raises(ValueError, match="GOOGLE_PLAY_PUBSUB_AUDIENCE"):
        Settings(
            _env_file=None,
            environment="production",
            debug=False,
            jwt_secret_key="X9!kL2#mP8$qR4&vW7*zB5^nC1@tY6+uJ",
            cors_origins=["https://api.techhub.in"],
            database_url="postgresql+asyncpg://produser:StrongProdPass99@db.internal:5432/techhub",
            migration_database_url=None,
            google_play_rtdn_enabled=True,
        )


@pytest.mark.asyncio
async def test_webhook_rejects_missing_auth_and_accepts_verified_oidc(db_engine):
    cfg = _rtdn_settings()
    app = create_app(cfg)
    maker = async_sessionmaker(bind=db_engine, class_=AsyncSession, expire_on_commit=False)

    async def override_db():
        async with maker() as s:
            yield s

    app.dependency_overrides[get_db] = override_db
    env_payload = _envelope(
        "msg-test-001",
        {
            "version": "1.0",
            "packageName": "com.techhub.techhub_app",
            "eventTimeMillis": str(int(datetime.now(UTC).timestamp() * 1000)),
            "testNotification": {"version": "1.0"},
        },
    ).model_dump(by_alias=True)

    async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test") as ac:
        # Missing Authorization header rejected
        unauth = await ac.post("/api/v1/monetization/google-play/rtdn", json=env_payload)
        assert unauth.status_code == 401

        # With verified Pub/Sub OIDC dependency injected
        app.dependency_overrides[verify_pubsub_oidc_token] = lambda: {
            "email": "pubsub-rtdn@techhub.iam.gserviceaccount.com",
            "email_verified": True,
        }
        ok = await ac.post("/api/v1/monetization/google-play/rtdn", json=env_payload)
        assert ok.status_code == 200
        assert ok.json()["status"] == "ignored_test"
        assert ok.json()["duplicate"] is False

        # Duplicate delivery is idempotent
        dup = await ac.post("/api/v1/monetization/google-play/rtdn", json=env_payload)
        assert dup.status_code == 200
        assert dup.json()["duplicate"] is True


@pytest.mark.asyncio
async def test_invalid_payloads_unsupported_and_unmatched(db_session):
    cfg = _rtdn_settings()
    bad_b64 = PubSubPushEnvelope(message=PubSubMessage(data="!!!bad!!!", messageId="m-bad"))
    with pytest.raises(Exception, match="base64|JSON"):
        await process_rtdn_push(db_session, bad_b64, cfg)

    wrong_pkg = _envelope(
        "m-wrong-pkg",
        {"packageName": "com.evil.other", "testNotification": {"version": "1.0"}},
    )
    with pytest.raises(Exception, match="packageName"):
        await process_rtdn_push(db_session, wrong_pkg, cfg)

    unsup = await process_rtdn_push(
        db_session,
        _envelope("m-unsup", {"packageName": "com.techhub.techhub_app"}),
        cfg,
    )
    assert unsup.status == "unsupported"

    unmatched = await process_rtdn_push(
        db_session,
        _envelope(
            "m-unmatched",
            {
                "packageName": "com.techhub.techhub_app",
                "subscriptionNotification": {
                    "notificationType": 2,
                    "purchaseToken": "unknown_sub_token_999",
                    "subscriptionId": "techhub_premium",
                },
            },
        ),
        cfg,
        sub_provider=MockSubscriptionProvider(cfg),
    )
    assert unmatched.status == "unmatched"


@pytest.mark.asyncio
async def test_subscription_renewal_and_voided_credit_purchase(db_session, regular_user):
    cfg = _rtdn_settings()
    plans = await ensure_default_plans(db_session, cfg)
    sub_tok = "renew:rtdn_sub_tok_123"
    sub = UserSubscription(
        user_id=regular_user.id,
        plan_id=plans[0].id,
        status="active",
        provider="mock",
        google_play_product_id="techhub_premium",
        base_plan_id="monthly",
        purchase_token_hash=hash_purchase_token(sub_tok),
        current_period_start=datetime.now(UTC) - timedelta(days=30),
        current_period_end=datetime.now(UTC) + timedelta(days=5),
    )
    db_session.add(sub)
    await db_session.commit()

    sub_res = await process_rtdn_push(
        db_session,
        _envelope(
            "m-sub-renew",
            {
                "packageName": "com.techhub.techhub_app",
                "eventTimeMillis": str(int(datetime.now(UTC).timestamp() * 1000)),
                "subscriptionNotification": {
                    "notificationType": 2,
                    "purchaseToken": sub_tok,
                    "subscriptionId": "techhub_premium",
                },
            },
        ),
        cfg,
        sub_provider=MockSubscriptionProvider(cfg),
    )
    assert sub_res.status == "processed"
    bal = await get_or_refresh_credits(db_session, regular_user, settings=cfg)
    assert bal.subscription_credits == 100

    # Voided credit purchase marks reconciliation_required without negative balance
    packs = await ensure_default_credit_packs(db_session)
    cp_tok = "tok_voided_credit_pack_1"
    db_session.add(
        CreditPurchase(
            user_id=regular_user.id,
            pack_id=packs[0].id,
            google_play_product_id=packs[0].google_play_product_id,
            provider="mock",
            purchase_token_hash=hash_purchase_token(cp_tok),
            purchase_state="purchased",
            consumption_state="consumed",
            granted_credits=100,
        )
    )
    await db_session.commit()

    void_res = await process_rtdn_push(
        db_session,
        _envelope(
            "m-void-cp",
            {
                "packageName": "com.techhub.techhub_app",
                "voidedPurchaseNotification": {
                    "purchaseToken": cp_tok,
                    "orderId": "GPA.VOID-1",
                    "productType": 2,
                },
            },
        ),
        cfg,
    )
    assert void_res.status == "reconciliation_required"
    # Duplicate voided event is strictly idempotent
    void_dup = await process_rtdn_push(
        db_session,
        _envelope(
            "m-void-cp",
            {
                "packageName": "com.techhub.techhub_app",
                "voidedPurchaseNotification": {
                    "purchaseToken": cp_tok,
                    "orderId": "GPA.VOID-1",
                    "productType": 2,
                },
            },
        ),
        cfg,
    )
    assert void_dup.duplicate is True

    summary = await get_reconciliation_summary(db_session)
    assert summary["rtdn_reconciliation_required"] == 1


def test_migration_0014_to_0015_roundtrip(tmp_path: Path, monkeypatch):
    db_file = tmp_path / "m6_mig.db"
    db_url = f"sqlite+aiosqlite:///{db_file.as_posix()}"
    monkeypatch.setenv("DATABASE_URL", db_url)
    monkeypatch.setenv("MIGRATION_DATABASE_URL", db_url)

    backend_dir = Path(__file__).resolve().parent.parent
    cfg = Config(str(backend_dir / "alembic.ini"))
    cfg.set_main_option("script_location", str(backend_dir / "alembic"))
    cfg.set_main_option("sqlalchemy.url", db_url)

    command.upgrade(cfg, "0014_ai_credit_recharge")
    command.upgrade(cfg, "0015_google_play_rtdn_events")
    command.downgrade(cfg, "0014_ai_credit_recharge")
    command.upgrade(cfg, "0015_google_play_rtdn_events")

    conn = sqlite3.connect(db_file)
    try:
        tables = {
            r[0]
            for r in conn.execute("SELECT name FROM sqlite_master WHERE type='table'").fetchall()
        }
        assert "google_play_rtdn_events" in tables
    finally:
        conn.close()
