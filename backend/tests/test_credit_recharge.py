"""Phase M.5 AI credit recharge and Google Play consumable purchase tests."""

import sqlite3
import uuid
from datetime import UTC, datetime, timedelta
from pathlib import Path

import httpx
import pytest
from alembic.config import Config
from httpx import ASGITransport, AsyncClient
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from alembic import command
from app.core.config import Settings
from app.core.database import get_db
from app.core.exceptions import BadRequestError, ExternalServiceError
from app.main import create_app
from app.modules.ai.models import AICreditBalance, AICreditLedgerEntry
from app.modules.ai.service import (
    get_or_refresh_credits,
    refund_ai_credits,
    reserve_ai_credits_detailed,
)
from app.modules.credit_recharge.models import CreditPack
from app.modules.credit_recharge.providers import GooglePlayOneTimePurchaseProvider
from app.modules.credit_recharge.service import (
    ensure_default_credit_packs,
    mark_credit_purchase_revoked,
)


def _cfg(**overrides) -> Settings:
    data: dict = {
        "_env_file": None,
        "environment": "test",
        "jwt_secret_key": "test-suite-secret-key-at-least-32-bytes-long",
        "database_url": "sqlite+aiosqlite:///:memory:",
        "ai_provider": "stub",
        "ai_free_daily_credits": 3,
        "google_play_subscription_provider": "mock",
        "google_play_package_name": "com.techhub.techhub_app",
    }
    data.update(overrides)
    return Settings(**data)


async def _make_client(db_engine, settings: Settings) -> AsyncClient:
    app = create_app(settings)
    maker = async_sessionmaker(bind=db_engine, class_=AsyncSession, expire_on_commit=False)

    async def override_get_db():
        async with maker() as s:
            yield s

    app.dependency_overrides[get_db] = override_get_db
    return AsyncClient(transport=ASGITransport(app=app), base_url="http://test")


@pytest.mark.asyncio
async def test_packs_catalog_and_auth_enforcement(db_engine):
    cfg = _cfg()
    async with await _make_client(db_engine, cfg) as ac:
        res = await ac.get("/api/v1/credits/packs")
        assert res.status_code == 200
        packs = res.json()
        assert [(p["google_play_product_id"], p["credits"]) for p in packs] == [
            ("techhub_credits_100", 100),
            ("techhub_credits_250", 250),
            ("techhub_credits_600", 600),
        ]
        assert (
            await ac.post(
                "/api/v1/credits/google-play/verify",
                json={"purchase_token": "tok_unauth_123", "product_id": "techhub_credits_100"},
            )
        ).status_code == 401
        assert (await ac.get("/api/v1/credits/purchases")).status_code == 401
        assert (await ac.get("/api/v1/credits/history")).status_code == 401


@pytest.mark.asyncio
async def test_free_user_purchase_duplicate_replay_and_history(
    db_engine, db_session, user_headers, admin_headers
):
    cfg = _cfg()
    async with await _make_client(db_engine, cfg) as ac:
        raw_tok = "tok_pack250_unique_01"
        r1 = await ac.post(
            "/api/v1/credits/google-play/verify",
            headers=user_headers,
            json={"purchase_token": raw_tok, "product_id": "techhub_credits_250"},
        )
        assert r1.status_code == 200
        body = r1.json()
        assert body["credits_granted"] == 250
        assert body["already_granted"] is False
        assert body["purchased_credits_balance"] == 250
        assert body["needs_consume_retry"] is False
        assert body["purchase"]["consumption_state"] == "consumed"
        assert raw_tok not in r1.text

        # Duplicate verify must NOT grant twice
        r2 = await ac.post(
            "/api/v1/credits/google-play/verify",
            headers=user_headers,
            json={"purchase_token": raw_tok, "product_id": "techhub_credits_250"},
        )
        assert r2.status_code == 200
        assert r2.json()["credits_granted"] == 0
        assert r2.json()["already_granted"] is True
        assert r2.json()["purchased_credits_balance"] == 250

        # Cross-user replay rejected with 409
        replay = await ac.post(
            "/api/v1/credits/google-play/verify",
            headers=admin_headers,
            json={"purchase_token": raw_tok, "product_id": "techhub_credits_250"},
        )
        assert replay.status_code == 409

        # History endpoints paginated and hide raw tokens
        pur_hist = await ac.get("/api/v1/credits/purchases?limit=10&offset=0", headers=user_headers)
        assert pur_hist.status_code == 200
        assert pur_hist.json()["total"] == 1
        assert raw_tok not in pur_hist.text

        led_hist = await ac.get("/api/v1/credits/history?limit=10&offset=0", headers=user_headers)
        assert led_hist.status_code == 200
        assert led_hist.json()["total"] >= 1

        # Safe RTDN revocation interface does not create negative balances
        pid = uuid.UUID(body["purchase"]["id"])
        rev = await mark_credit_purchase_revoked(db_session, pid, reason="refund_test")
        assert rev["already_revoked"] is False
        rev_dup = await mark_credit_purchase_revoked(db_session, pid, reason="refund_test")
        assert rev_dup["already_revoked"] is True


@pytest.mark.asyncio
async def test_pending_canceled_inactive_and_consume_failure(
    db_engine, db_session, user_headers
):
    cfg = _cfg()
    await ensure_default_credit_packs(db_session)
    pack_600 = (
        await db_session.execute(
            select(CreditPack).where(CreditPack.google_play_product_id == "techhub_credits_600")
        )
    ).scalar_one()
    pack_600.active = False
    await db_session.commit()

    async with await _make_client(db_engine, cfg) as ac:
        assert (
            await ac.post(
                "/api/v1/credits/google-play/verify",
                headers=user_headers,
                json={"purchase_token": "tok_inactive_123", "product_id": "techhub_credits_600"},
            )
        ).status_code == 400
        assert (
            await ac.post(
                "/api/v1/credits/google-play/verify",
                headers=user_headers,
                json={"purchase_token": "invalid:tok12345", "product_id": "techhub_credits_100"},
            )
        ).status_code == 400
        assert (
            await ac.post(
                "/api/v1/credits/google-play/verify",
                headers=user_headers,
                json={"purchase_token": "wrong_package:t1", "product_id": "techhub_credits_100"},
            )
        ).status_code == 400

        pend = await ac.post(
            "/api/v1/credits/google-play/verify",
            headers=user_headers,
            json={"purchase_token": "pending:tok12345", "product_id": "techhub_credits_100"},
        )
        assert pend.status_code == 200
        assert pend.json()["credits_granted"] == 0

        canc = await ac.post(
            "/api/v1/credits/google-play/verify",
            headers=user_headers,
            json={"purchase_token": "canceled:tok12345", "product_id": "techhub_credits_100"},
        )
        assert canc.status_code == 200
        assert canc.json()["credits_granted"] == 0

        cf = await ac.post(
            "/api/v1/credits/google-play/verify",
            headers=user_headers,
            json={"purchase_token": "consume_fail:t1234", "product_id": "techhub_credits_100"},
        )
        assert cf.status_code == 200
        assert cf.json()["credits_granted"] == 100
        assert cf.json()["needs_consume_retry"] is True
        assert cf.json()["purchase"]["consumption_state"] == "consume_pending_retry"


@pytest.mark.asyncio
async def test_purchased_credits_survive_daily_reset_and_refund_cleanly(
    db_session, regular_user
):
    cfg = _cfg()
    bal = await get_or_refresh_credits(db_session, regular_user, settings=cfg)
    bal.free_daily_remaining = 0
    bal.purchased_credits = 100
    bal.last_free_reset_date = datetime.now(UTC).date() - timedelta(days=1)
    await db_session.commit()

    refreshed = await get_or_refresh_credits(db_session, regular_user, settings=cfg)
    assert refreshed.purchased_credits == 100
    assert refreshed.free_daily_remaining == cfg.ai_free_daily_credits

    # Consume all free + 2 purchased, then refund -> purchased restored cleanly
    _, res = await reserve_ai_credits_detailed(
        db_session, regular_user, credit_cost=5, request_id="m5-pur-refund", settings=cfg
    )
    assert res is not None
    assert res.source_allocations_json == {"free": 3, "purchased": 2}
    assert await refund_ai_credits(db_session, regular_user, reservation=res) is True
    assert await refund_ai_credits(db_session, regular_user, reservation=res) is False

    after = (
        await db_session.execute(
            select(AICreditBalance).where(AICreditBalance.user_id == regular_user.id)
        )
    ).scalar_one()
    assert after.purchased_credits == 100

    led = (
        await db_session.execute(
            select(AICreditLedgerEntry).where(
                AICreditLedgerEntry.reservation_id == res.id,
                AICreditLedgerEntry.credit_source == "purchased",
                AICreditLedgerEntry.transaction_type == "refund",
            )
        )
    ).scalars().all()
    assert len(led) == 1


@pytest.mark.asyncio
async def test_google_play_one_time_http_adapter():
    seen: list[tuple[str, str]] = []

    def handler(request: httpx.Request) -> httpx.Response:
        seen.append((request.method, str(request.url)))
        if request.method == "GET":
            return httpx.Response(
                200,
                json={
                    "purchaseState": 0,
                    "consumptionState": 0,
                    "acknowledgementState": 0,
                    "orderId": "GPA.5555-6666",
                    "purchaseTimeMillis": "1735689600000",
                },
            )
        return httpx.Response(204)

    async def fake_tok() -> str:
        return "fake-bearer"

    async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as http:
        provider = GooglePlayOneTimePurchaseProvider(
            _cfg(google_play_subscription_provider="google_play"),
            http_client=http,
            access_token_provider=fake_tok,
        )
        ver = await provider.verify_product_purchase(
            purchase_token="tok_otp_123456",
            product_id="techhub_credits_100",
            package_name="com.techhub.techhub_app",
        )
        assert ver.purchase_state == "purchased"
        assert ver.consumption_state == "not_consumed"
        assert ver.external_order_id == "GPA.5555-6666"
        assert await provider.consume_product_purchase(
            purchase_token="tok_otp_123456",
            product_id="techhub_credits_100",
            package_name="com.techhub.techhub_app",
        )

    assert seen[0][0] == "GET"
    assert "/purchases/products/techhub_credits_100/tokens/tok_otp_123456" in seen[0][1]
    assert seen[1][0] == "POST"
    assert ":consume" in seen[1][1]

    def err_404(_request: httpx.Request) -> httpx.Response:
        return httpx.Response(404, json={"error": "not found"})

    def err_500(_request: httpx.Request) -> httpx.Response:
        return httpx.Response(500, json={"error": "boom"})

    async with httpx.AsyncClient(transport=httpx.MockTransport(err_404)) as http:
        p = GooglePlayOneTimePurchaseProvider(
            _cfg(google_play_subscription_provider="google_play"),
            http_client=http,
            access_token_provider=fake_tok,
        )
        with pytest.raises(BadRequestError):
            await p.verify_product_purchase(
                purchase_token="bad",
                product_id="techhub_credits_100",
                package_name="com.techhub.techhub_app",
            )

    async with httpx.AsyncClient(transport=httpx.MockTransport(err_500)) as http:
        p = GooglePlayOneTimePurchaseProvider(
            _cfg(google_play_subscription_provider="google_play"),
            http_client=http,
            access_token_provider=fake_tok,
        )
        with pytest.raises(ExternalServiceError):
            await p.verify_product_purchase(
                purchase_token="bad",
                product_id="techhub_credits_100",
                package_name="com.techhub.techhub_app",
            )


def test_migration_0013_to_0014_roundtrip(tmp_path: Path, monkeypatch):
    db_file = tmp_path / "m5_mig.db"
    db_url = f"sqlite+aiosqlite:///{db_file.as_posix()}"
    monkeypatch.setenv("DATABASE_URL", db_url)
    monkeypatch.setenv("MIGRATION_DATABASE_URL", db_url)

    backend_dir = Path(__file__).resolve().parent.parent
    cfg = Config(str(backend_dir / "alembic.ini"))
    cfg.set_main_option("script_location", str(backend_dir / "alembic"))
    cfg.set_main_option("sqlalchemy.url", db_url)

    command.upgrade(cfg, "0013_sub_token_encryption")
    command.upgrade(cfg, "0014_ai_credit_recharge")
    command.downgrade(cfg, "0013_sub_token_encryption")
    command.upgrade(cfg, "0014_ai_credit_recharge")

    conn = sqlite3.connect(db_file)
    try:
        tables = {
            r[0]
            for r in conn.execute("SELECT name FROM sqlite_master WHERE type='table'").fetchall()
        }
        assert "credit_packs" in tables
        assert "credit_purchases" in tables
    finally:
        conn.close()
