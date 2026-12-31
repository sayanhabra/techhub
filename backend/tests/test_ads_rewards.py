"""Phase M.8 rewarded AdMob SSV foundation tests."""

import sqlite3
from datetime import UTC, datetime, timedelta
from pathlib import Path

import pytest
from alembic.config import Config
from httpx import ASGITransport, AsyncClient
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from alembic import command
from app.core.config import Settings
from app.core.database import get_db
from app.core.exceptions import BadRequestError, ForbiddenError, QuotaExceededError
from app.main import create_app
from app.modules.ads_rewards.models import AdRewardAttempt
from app.modules.ads_rewards.service import (
    create_reward_attempt,
    process_verified_ssv_reward,
)
from app.modules.ai.models import AICreditBalance


def _cfg(**overrides) -> Settings:
    data: dict = {
        "_env_file": None,
        "environment": "test",
        "jwt_secret_key": "test-suite-secret-key-at-least-32-bytes-long",
        "database_url": "sqlite+aiosqlite:///:memory:",
        "ai_provider": "stub",
        "ad_rewarded_enabled": True,
        "ad_rewarded_credit_amount": 2,
        "ad_rewarded_daily_limit": 3,
        "ad_rewarded_daily_credit_cap": 6,
    }
    data.update(overrides)
    return Settings(**data)


@pytest.mark.asyncio
async def test_reward_attempt_policy_and_auth(db_engine, user_headers):
    cfg = _cfg()
    app = create_app(cfg)
    maker = async_sessionmaker(bind=db_engine, class_=AsyncSession, expire_on_commit=False)

    async def override_db():
        async with maker() as s:
            yield s

    app.dependency_overrides[get_db] = override_db
    async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test") as ac:
        assert (await ac.get("/api/v1/ads/reward-policy")).status_code == 401
        pol = await ac.get("/api/v1/ads/reward-policy", headers=user_headers)
        assert pol.status_code == 200
        assert pol.json()["reward_credit_amount"] == 2
        assert pol.json()["remaining_today"] == 3

        att = await ac.post("/api/v1/ads/reward-attempts", headers=user_headers)
        assert att.status_code == 200
        aid = att.json()["id"]
        st = await ac.get(f"/api/v1/ads/reward-status/{aid}", headers=user_headers)
        assert st.status_code == 200
        assert st.json()["status"] == "pending"


@pytest.mark.asyncio
async def test_ssv_grants_bonus_once_enforces_daily_limit_and_expiry(db_session, regular_user):
    cfg = _cfg(ad_rewarded_daily_limit=2)
    a1 = await create_reward_attempt(db_session, regular_user, cfg)
    r1 = await process_verified_ssv_reward(
        db_session, attempt_id=a1.id, verified_transaction_id="tx-1", settings=cfg
    )
    assert r1["credited"] is True
    assert r1["credit_source"] == "bonus"
    assert r1["amount"] == 2

    # Duplicate transaction_id is strictly idempotent
    r1_dup = await process_verified_ssv_reward(
        db_session, attempt_id=a1.id, verified_transaction_id="tx-1", settings=cfg
    )
    assert r1_dup["status"] == "duplicate"
    assert r1_dup["credited"] is False

    # Second reward reaches daily limit (2)
    a2 = await create_reward_attempt(db_session, regular_user, cfg)
    r2 = await process_verified_ssv_reward(
        db_session, attempt_id=a2.id, verified_transaction_id="tx-2", settings=cfg
    )
    assert r2["credited"] is True

    with pytest.raises(QuotaExceededError):
        await create_reward_attempt(db_session, regular_user, cfg)

    bal = (
        await db_session.execute(
            select(AICreditBalance).where(AICreditBalance.user_id == regular_user.id)
        )
    ).scalar_one()
    assert bal.bonus_credits == 4
    assert bal.purchased_credits == 0

    # Expired attempt rejected
    a_exp = AdRewardAttempt(
        user_id=regular_user.id,
        expected_credit_amount=2,
        status="pending",
        expires_at=datetime.now(UTC) - timedelta(minutes=1),
    )
    db_session.add(a_exp)
    await db_session.commit()
    with pytest.raises(BadRequestError, match="expired"):
        await process_verified_ssv_reward(
            db_session, attempt_id=a_exp.id, verified_transaction_id="tx-exp", settings=cfg
        )


def test_migration_0015_to_0016_roundtrip(tmp_path: Path, monkeypatch):
    db_file = tmp_path / "m8_mig.db"
    db_url = f"sqlite+aiosqlite:///{db_file.as_posix()}"
    monkeypatch.setenv("DATABASE_URL", db_url)
    monkeypatch.setenv("MIGRATION_DATABASE_URL", db_url)

    backend_dir = Path(__file__).resolve().parent.parent
    cfg = Config(str(backend_dir / "alembic.ini"))
    cfg.set_main_option("script_location", str(backend_dir / "alembic"))
    cfg.set_main_option("sqlalchemy.url", db_url)

    command.upgrade(cfg, "0015_google_play_rtdn_events")
    command.upgrade(cfg, "0016_ad_reward_ssv")
    command.downgrade(cfg, "0015_google_play_rtdn_events")
    command.upgrade(cfg, "0016_ad_reward_ssv")

    conn = sqlite3.connect(db_file)
    try:
        tables = {
            r[0]
            for r in conn.execute("SELECT name FROM sqlite_master WHERE type='table'").fetchall()
        }
        assert "ad_reward_attempts" in tables
        assert "ad_reward_events" in tables
    finally:
        conn.close()


@pytest.mark.asyncio
async def test_premium_and_tester_rejected_from_reward_attempts(
    db_session, regular_user, admin_user
):
    from app.modules.entitlements.models import InternalTester

    cfg = _cfg(internal_tester_entitlements_enabled=True)
    regular_user.is_premium = True
    await db_session.commit()
    with pytest.raises(ForbiddenError):
        await create_reward_attempt(db_session, regular_user, cfg)

    regular_user.is_premium = False
    db_session.add(
        InternalTester(
            user_id=regular_user.id,
            enabled=True,
            expires_at=datetime.now(UTC) + timedelta(days=30),
            ai_credit_allowance=100,
            created_by=admin_user.id,
        )
    )
    await db_session.commit()
    with pytest.raises(ForbiddenError):
        await create_reward_attempt(db_session, regular_user, cfg)
