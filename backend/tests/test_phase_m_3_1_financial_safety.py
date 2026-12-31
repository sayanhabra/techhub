"""Phase M.3.1 financial safety, migration, delayed refund, and security tests."""

import asyncio
import sqlite3
import uuid
from datetime import UTC, datetime, timedelta
from pathlib import Path

import pytest
from alembic.config import Config
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker, create_async_engine

from alembic import command
from app.core.exceptions import QuotaExceededError
from app.modules.ai.models import AICreditBalance, AICreditLedgerEntry
from app.modules.ai.service import (
    expire_credits_for_source,
    get_or_refresh_credits,
    grant_credits_to_source,
    refund_ai_credits,
    reserve_ai_credits_detailed,
    settle_credit_reservation,
)
from app.modules.auth.models import User


@pytest.mark.asyncio
async def test_free_refund_after_daily_reset_does_not_inflate_allowance(db_session, regular_user):
    balance = await get_or_refresh_credits(db_session, regular_user)
    daily_cap = balance.free_daily_remaining
    assert daily_cap >= 2

    _, res = await reserve_ai_credits_detailed(
        db_session, regular_user, credit_cost=2, request_id="m31-free-before-reset"
    )
    assert res is not None
    # Simulate reservation having been created yesterday UTC before today's reset.
    res.created_at = datetime.now(UTC) - timedelta(days=1)
    balance.last_free_reset_date = datetime.now(UTC).date() - timedelta(days=1)
    await db_session.commit()

    # Daily reset happens today.
    refreshed = await get_or_refresh_credits(db_session, regular_user)
    assert refreshed.free_daily_remaining == daily_cap

    # Delayed refund of yesterday's free reservation must NOT exceed daily cap.
    assert await refund_ai_credits(db_session, regular_user, reservation=res) is True
    after = (
        await db_session.execute(
            select(AICreditBalance).where(AICreditBalance.user_id == regular_user.id)
        )
    ).scalar_one()
    assert after.free_daily_remaining == daily_cap

    skipped = (
        await db_session.execute(
            select(AICreditLedgerEntry).where(
                AICreditLedgerEntry.reservation_id == res.id,
                AICreditLedgerEntry.transaction_type == "refund",
            )
        )
    ).scalar_one()
    assert skipped.status == "skipped_expired"
    assert skipped.amount == 0


@pytest.mark.asyncio
@pytest.mark.parametrize(
    ("source", "col"),
    [("tester", "tester_credits"), ("subscription", "subscription_credits")],
)
async def test_delayed_refund_after_bucket_expiry_does_not_resurrect_credits(
    db_session, regular_user, source, col
):
    balance = await get_or_refresh_credits(db_session, regular_user)
    balance.free_daily_remaining = 0
    await db_session.commit()
    await grant_credits_to_source(db_session, regular_user.id, source=source, amount=10)

    _, res = await reserve_ai_credits_detailed(
        db_session, regular_user, credit_cost=3, request_id=f"m31-exp-{source}"
    )
    assert res is not None
    assert res.source_allocations_json == {source: 3}

    expired = await expire_credits_for_source(
        db_session,
        regular_user.id,
        source=source,
        reason="period_end",
        idempotency_key=f"m31-exp-key-{source}",
    )
    assert expired == 7

    assert await refund_ai_credits(db_session, regular_user, reservation=res) is True
    after = (
        await db_session.execute(
            select(AICreditBalance).where(AICreditBalance.user_id == regular_user.id)
        )
    ).scalar_one()
    assert getattr(after, col) == 0


@pytest.mark.asyncio
async def test_mixed_source_partial_expiry_and_purchased_delayed_refund(db_session, regular_user):
    balance = await get_or_refresh_credits(db_session, regular_user)
    balance.free_daily_remaining = 0
    balance.subscription_credits = 2
    balance.purchased_credits = 5
    await db_session.commit()

    # Reserves subscription(2) + purchased(2).
    _, res = await reserve_ai_credits_detailed(
        db_session, regular_user, credit_cost=4, request_id="m31-mixed-partial"
    )
    assert res is not None
    assert res.source_allocations_json == {"subscription": 2, "purchased": 2}

    # Log an expiration event for subscription bucket (even if remaining subscription is 0).
    db_session.add(
        AICreditLedgerEntry(
            user_id=regular_user.id,
            reservation_id=None,
            transaction_type="expiration",
            credit_source="subscription",
            amount=0,
            balance_before=0,
            balance_after=0,
            idempotency_key="m31-mixed-sub-exp",
            status="completed",
            reason="period_end",
        )
    )
    await db_session.commit()

    assert await refund_ai_credits(db_session, regular_user, reservation=res) is True
    after = (
        await db_session.execute(
            select(AICreditBalance).where(AICreditBalance.user_id == regular_user.id)
        )
    ).scalar_one()
    # Expired subscription is NOT resurrected; purchased IS restored to 5.
    assert after.subscription_credits == 0
    assert after.purchased_credits == 5


@pytest.mark.asyncio
async def test_settlement_after_refund_and_cross_user_refund_blocked(
    db_session, regular_user, admin_user
):
    await get_or_refresh_credits(db_session, regular_user)
    _, res = await reserve_ai_credits_detailed(
        db_session, regular_user, credit_cost=1, request_id="m31-cross-user"
    )
    assert res is not None

    # Another user cannot refund regular_user's reservation.
    assert await refund_ai_credits(db_session, admin_user, reservation=res) is False

    # Owner refunds -> status becomes refunded.
    assert await refund_ai_credits(db_session, regular_user, reservation=res) is True
    # Settlement after refund must remain a no-op.
    await settle_credit_reservation(db_session, res)
    await db_session.refresh(res)
    assert res.status == "refunded"


def test_historical_pre_0010_migration_safety_and_0011_roundtrip(tmp_path: Path, monkeypatch):
    db_file = tmp_path / "m31_mig.db"
    db_url = f"sqlite+aiosqlite:///{db_file.as_posix()}"
    monkeypatch.setenv("DATABASE_URL", db_url)

    backend_dir = Path(__file__).resolve().parent.parent
    cfg = Config(str(backend_dir / "alembic.ini"))
    cfg.set_main_option("script_location", str(backend_dir / "alembic"))
    cfg.set_main_option("sqlalchemy.url", db_url)

    command.upgrade(cfg, "0009_deactivate_removed_catalog")

    user_id = uuid.uuid4().hex
    wallet_id = uuid.uuid4().hex
    now_iso = datetime.now(UTC).isoformat()
    today_iso = datetime.now(UTC).date().isoformat()
    conn = sqlite3.connect(db_file)
    try:
        conn.execute(
            """
            INSERT INTO users (id, email, password_hash, full_name, role, is_active, is_premium,
                               created_at, updated_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (user_id, "legacy@example.com", "hash", "Legacy User", "user", 1, 0, now_iso, now_iso),
        )
        conn.execute(
            """
            INSERT INTO ai_credit_balances (id, user_id, free_daily_remaining, last_free_reset_date,
                                            paid_credits, created_at, updated_at)
            VALUES (?, ?, ?, ?, ?, ?, ?)
            """,
            (wallet_id, user_id, 3, today_iso, 42, now_iso, now_iso),
        )
        conn.commit()
    finally:
        conn.close()

    command.upgrade(cfg, "0010_unified_credit_wallet")
    command.upgrade(cfg, "0011_subscription_foundation")

    conn = sqlite3.connect(db_file)
    try:
        row = conn.execute(
            """
            SELECT free_daily_remaining, paid_credits, subscription_credits,
                   tester_credits, bonus_credits, purchased_credits
            FROM ai_credit_balances WHERE id = ?
            """,
            (wallet_id,),
        ).fetchone()
        assert row == (3, 42, 0, 0, 0, 0)
        ledger_count = conn.execute("SELECT COUNT(*) FROM ai_credit_ledger").fetchone()[0]
        assert ledger_count == 0
        tables = {
            r[0]
            for r in conn.execute("SELECT name FROM sqlite_master WHERE type='table'").fetchall()
        }
        assert "subscription_plans" in tables
        assert "user_subscriptions" in tables
    finally:
        conn.close()

    # Safe downgrade 0011 -> 0010 -> re-upgrade 0011 preserves legacy wallet.
    command.downgrade(cfg, "0010_unified_credit_wallet")
    command.upgrade(cfg, "0011_subscription_foundation")

    conn = sqlite3.connect(db_file)
    try:
        paid = conn.execute(
            "SELECT paid_credits FROM ai_credit_balances WHERE id = ?", (wallet_id,)
        ).fetchone()[0]
        assert paid == 42
    finally:
        conn.close()


@pytest.mark.asyncio
async def test_sqlite_concurrent_two_4_credit_reservations_against_5(tmp_path: Path):
    db_file = tmp_path / "m31_conc.db"
    engine = create_async_engine(f"sqlite+aiosqlite:///{db_file.as_posix()}", future=True)
    async with engine.begin() as conn:
        await conn.run_sync(User.metadata.create_all)

    maker = async_sessionmaker(engine, class_=AsyncSession, expire_on_commit=False)
    async with maker() as s:
        user = User(
            email="conc@example.com",
            password_hash="x",
            full_name="Conc User",
            role="user",
            is_active=True,
            is_premium=False,
        )
        s.add(user)
        await s.commit()
        await s.refresh(user)
        bal = await get_or_refresh_credits(s, user)
        bal.free_daily_remaining = 5
        bal.paid_credits = 0
        await s.commit()
        user_id = user.id

    async def attempt(tag: str) -> bool:
        async with maker() as s:
            u = await s.get(User, user_id)
            try:
                await reserve_ai_credits_detailed(
                    s, u, credit_cost=4, request_id=f"conc-{tag}", reason="race"
                )
                return True
            except QuotaExceededError:
                return False

    results = await asyncio.gather(attempt("a"), attempt("b"))
    assert results.count(True) == 1
    assert results.count(False) == 1

    async with maker() as s:
        bal = (
            await s.execute(select(AICreditBalance).where(AICreditBalance.user_id == user_id))
        ).scalar_one()
        assert bal.free_daily_remaining == 1

    await engine.dispose()


@pytest.mark.asyncio
async def test_normal_user_cannot_grant_credits_or_escalate_premium(
    client, regular_user, user_headers
):
    patch_resp = await client.patch(
        "/api/v1/users/me",
        headers=user_headers,
        json={"full_name": "Updated Name", "is_premium": True, "role": "admin"},
    )
    assert patch_resp.status_code == 200
    body = patch_resp.json()
    assert body["is_premium"] is False
    assert body["role"] == "user"

    grant_resp = await client.post(
        f"/api/v1/admin/users/{regular_user.id}/ai-credits",
        headers=user_headers,
        json={"credits": 100},
    )
    assert grant_resp.status_code == 403

    tester_grant_resp = await client.post(
        f"/api/v1/admin/internal-testers/{uuid.uuid4()}/grant-credits",
        headers=user_headers,
    )
    assert tester_grant_resp.status_code == 403
