"""Phase M.4.2 tests: fail-closed prod config, yearly monthly grants, and migration 0013."""

import sqlite3
import uuid
from datetime import UTC, datetime, timedelta
from pathlib import Path

import pytest
from alembic.config import Config
from sqlalchemy import select

from alembic import command
from app.core.config import Settings
from app.modules.ai.models import AICreditBalance
from app.modules.subscriptions.models import UserSubscription
from app.modules.subscriptions.service import (
    ensure_default_plans,
    grant_due_monthly_subscription_credits,
)


def _test_cfg(**overrides) -> Settings:
    data: dict = {
        "_env_file": None,
        "environment": "test",
        "jwt_secret_key": "test-suite-secret-key-at-least-32-bytes-long",
        "database_url": "sqlite+aiosqlite:///:memory:",
        "ai_provider": "stub",
        "google_play_subscription_provider": "mock",
        "premium_monthly_ai_credits": 100,
        "premium_yearly_monthly_ai_credits": 100,
    }
    data.update(overrides)
    return Settings(**data)


def test_production_fails_closed_without_google_play_credentials_or_encryption_key():
    # Missing service account JSON
    with pytest.raises(ValueError, match="GOOGLE_PLAY_SERVICE_ACCOUNT_JSON"):
        Settings(
            _env_file=None,
            environment="production",
            debug=False,
            jwt_secret_key="X9!kL2#mP8$qR4&vW7*zB5^nC1@tY6+uJ",
            cors_origins=["https://api.techhub.in"],
            database_url="postgresql+asyncpg://produser:StrongProdPass99@db.internal:5432/techhub",
            migration_database_url=None,
            google_play_subscription_provider="google_play",
            subscription_token_encryption_key="dummy-key",
        )

    # Missing token encryption key
    with pytest.raises(ValueError, match="SUBSCRIPTION_TOKEN_ENCRYPTION_KEY"):
        Settings(
            _env_file=None,
            environment="production",
            debug=False,
            jwt_secret_key="X9!kL2#mP8$qR4&vW7*zB5^nC1@tY6+uJ",
            cors_origins=["https://api.techhub.in"],
            database_url="postgresql+asyncpg://produser:StrongProdPass99@db.internal:5432/techhub",
            migration_database_url=None,
            google_play_subscription_provider="google_play",
            google_play_service_account_json='{"type":"service_account"}',
        )


@pytest.mark.asyncio
async def test_yearly_monthly_grants_across_month_year_and_leap_boundaries(
    db_session, regular_user
):
    cfg = _test_cfg()
    plans = await ensure_default_plans(db_session, cfg)
    yearly = next(p for p in plans if p.code == "premium_yearly")
    start = datetime(2026, 12, 1, tzinfo=UTC)
    sub = UserSubscription(
        user_id=regular_user.id,
        plan_id=yearly.id,
        status="active",
        provider="mock",
        current_period_start=start,
        current_period_end=datetime(2028, 12, 1, tzinfo=UTC),
        auto_renewing=True,
    )
    db_session.add(sub)
    await db_session.commit()

    # Dec 2026: grant 100 once, duplicate grant returns 0
    g1 = await grant_due_monthly_subscription_credits(
        db_session, regular_user.id, cfg, now=datetime(2026, 12, 15, tzinfo=UTC)
    )
    g1_dup = await grant_due_monthly_subscription_credits(
        db_session, regular_user.id, cfg, now=datetime(2026, 12, 31, 23, 59, tzinfo=UTC)
    )
    assert g1 is not None and g1.credits_granted == 100
    assert g1_dup is not None and g1_dup.already_granted is True and g1_dup.credits_granted == 0

    # Jan 2027 (year boundary), Feb 2027, Feb 2028 (leap year)
    for dt in (
        datetime(2027, 1, 1, 0, 1, tzinfo=UTC),
        datetime(2027, 2, 28, tzinfo=UTC),
        datetime(2028, 2, 29, tzinfo=UTC),
    ):
        res = await grant_due_monthly_subscription_credits(
            db_session, regular_user.id, cfg, now=dt
        )
        assert res is not None and res.credits_granted == 100

    bal = (
        await db_session.execute(
            select(AICreditBalance).where(AICreditBalance.user_id == regular_user.id)
        )
    ).scalar_one()
    assert bal.subscription_credits == 400


def test_migration_0012_to_0013_roundtrip_preserves_existing_rows(tmp_path: Path, monkeypatch):
    db_file = tmp_path / "m42_mig.db"
    db_url = f"sqlite+aiosqlite:///{db_file.as_posix()}"
    monkeypatch.setenv("DATABASE_URL", db_url)
    monkeypatch.setenv("MIGRATION_DATABASE_URL", db_url)

    backend_dir = Path(__file__).resolve().parent.parent
    cfg = Config(str(backend_dir / "alembic.ini"))
    cfg.set_main_option("script_location", str(backend_dir / "alembic"))
    cfg.set_main_option("sqlalchemy.url", db_url)

    command.upgrade(cfg, "0012_google_play_sub_fields")

    now = datetime.now(UTC)
    uid = uuid.uuid4().hex
    pid = uuid.uuid4().hex
    sid = uuid.uuid4().hex
    tok_hash = "a" * 64
    conn = sqlite3.connect(db_file)
    try:
        conn.execute(
            "INSERT INTO users (id, email, password_hash, full_name, role, is_active, is_premium,"
            " created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?)",
            (
                uid,
                "sub@example.com",
                "x",
                "Sub User",
                "user",
                1,
                0,
                now.isoformat(),
                now.isoformat(),
            ),
        )
        conn.execute(
            "INSERT INTO subscription_plans (id, code, display_name, description,"
            " monthly_ai_credits, billing_period, active, created_at, updated_at)"
            " VALUES (?,?,?,?,?,?,?,?,?)",
            (pid, "p1", "Plan", "", 100, "monthly", 1, now.isoformat(), now.isoformat()),
        )
        conn.execute(
            "INSERT INTO user_subscriptions (id, user_id, plan_id, status, provider,"
            " purchase_token_hash, auto_renewing, current_period_start, current_period_end,"
            " created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?)",
            (
                sid,
                uid,
                pid,
                "active",
                "google_play",
                tok_hash,
                1,
                now.isoformat(),
                (now + timedelta(days=30)).isoformat(),
                now.isoformat(),
                now.isoformat(),
            ),
        )
        conn.commit()
    finally:
        conn.close()

    command.upgrade(cfg, "0013_sub_token_encryption")
    command.downgrade(cfg, "0012_google_play_sub_fields")
    command.upgrade(cfg, "0013_sub_token_encryption")

    conn = sqlite3.connect(db_file)
    try:
        row = conn.execute(
            "SELECT purchase_token_hash, purchase_token_encrypted, purchase_token_key_id"
            " FROM user_subscriptions WHERE id = ?",
            (sid,),
        ).fetchone()
        assert row == (tok_hash, None, None)
    finally:
        conn.close()
