"""PostgreSQL-only wallet concurrency and race verification tests.

Skipped automatically when TEST_DATABASE_URL is not configured with a PostgreSQL URL.
Never point TEST_DATABASE_URL at a production database (e.g. Neon neondb).
"""

import asyncio
import os
import uuid
from datetime import UTC, datetime, timedelta
from urllib.parse import urlparse

import pytest
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker, create_async_engine

from app.core.config import get_settings
from app.core.exceptions import QuotaExceededError
from app.modules.ai.models import AICreditBalance, AICreditLedgerEntry, AICreditReservation
from app.modules.ai.service import (
    expire_credits_for_source,
    get_or_refresh_credits,
    grant_credits_to_source,
    refund_ai_credits,
    reserve_ai_credits_detailed,
    settle_credit_reservation,
)
from app.modules.auth.models import User
from app.modules.entitlements.models import InternalTester
from app.modules.entitlements.service import grant_monthly_tester_credits
from app.modules.subscriptions.models import SubscriptionPlan, UserSubscription
from app.modules.subscriptions.schemas import BillingPeriod
from app.modules.subscriptions.service import grant_subscription_period_credits

PG_URL = os.getenv("TEST_DATABASE_URL", "")
requires_pg = pytest.mark.skipif(
    not PG_URL.startswith(("postgresql+asyncpg://", "postgresql://")),
    reason="TEST_DATABASE_URL PostgreSQL database is not configured in this environment",
)


def _assert_isolated_test_pg_url(raw_url: str) -> str:
    """Abort immediately if TEST_DATABASE_URL could point at production or a remote DB."""
    url = raw_url.replace("postgresql://", "postgresql+asyncpg://", 1)
    parsed = urlparse(url)
    host = (parsed.hostname or "").lower()
    db_name = (parsed.path or "").lstrip("/")
    if host not in {"127.0.0.1", "localhost"}:
        raise RuntimeError(
            f"Refusing to run PostgreSQL concurrency tests against non-local host: {host!r}"
        )
    if db_name not in {"techhub_m34_test", "techhub_m33_test", "techhub_test"}:
        raise RuntimeError(
            f"Refusing to run PostgreSQL concurrency tests against non-test database: {db_name!r}"
        )
    return url


async def _make_pg_engine():
    url = _assert_isolated_test_pg_url(PG_URL)
    return create_async_engine(url, future=True)


async def _seed_user(maker) -> uuid.UUID:
    async with maker() as s:
        user = User(
            email=f"pg-{uuid.uuid4().hex}@example.com",
            password_hash="x",
            full_name="PG Test User",
            role="user",
            is_active=True,
            is_premium=False,
        )
        s.add(user)
        await s.commit()
        await s.refresh(user)
        return user.id


@requires_pg
@pytest.mark.asyncio
async def test_pg_concurrent_two_4_credit_reservations_against_5():
    engine = await _make_pg_engine()
    maker = async_sessionmaker(engine, class_=AsyncSession, expire_on_commit=False)
    user_id = await _seed_user(maker)
    async with maker() as s:
        user = await s.get(User, user_id)
        bal = await get_or_refresh_credits(s, user)
        bal.free_daily_remaining = 5
        bal.paid_credits = 0
        await s.commit()

    barrier = asyncio.Barrier(2)

    async def attempt(tag: str) -> bool:
        async with maker() as s:
            u = await s.get(User, user_id)
            await barrier.wait()
            try:
                await reserve_ai_credits_detailed(
                    s, u, credit_cost=4, request_id=f"pg-race-{user_id}-{tag}"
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


@requires_pg
@pytest.mark.asyncio
async def test_pg_ten_concurrent_requests_and_duplicate_idempotency():
    engine = await _make_pg_engine()
    maker = async_sessionmaker(engine, class_=AsyncSession, expire_on_commit=False)
    user_id = await _seed_user(maker)
    async with maker() as s:
        user = await s.get(User, user_id)
        bal = await get_or_refresh_credits(s, user)
        bal.free_daily_remaining = 3
        bal.paid_credits = 0
        await s.commit()

    barrier = asyncio.Barrier(10)

    async def hit(idx: int) -> bool:
        async with maker() as s:
            u = await s.get(User, user_id)
            await barrier.wait()
            try:
                await reserve_ai_credits_detailed(
                    s, u, credit_cost=1, request_id=f"pg-10-{user_id}-{idx}"
                )
                return True
            except QuotaExceededError:
                return False

    outcomes = await asyncio.gather(*(hit(i) for i in range(10)))
    assert outcomes.count(True) == 3
    assert outcomes.count(False) == 7

    async with maker() as s:
        bal = (
            await s.execute(select(AICreditBalance).where(AICreditBalance.user_id == user_id))
        ).scalar_one()
        assert bal.free_daily_remaining == 0

    await engine.dispose()


@requires_pg
@pytest.mark.asyncio
async def test_pg_concurrent_wallet_creation_and_daily_reset():
    engine = await _make_pg_engine()
    maker = async_sessionmaker(engine, class_=AsyncSession, expire_on_commit=False)
    user_id = await _seed_user(maker)

    barrier = asyncio.Barrier(4)

    async def create_wallet():
        async with maker() as s:
            u = await s.get(User, user_id)
            await barrier.wait()
            return await get_or_refresh_credits(s, u)

    await asyncio.gather(*(create_wallet() for _ in range(4)))

    async with maker() as s:
        bal = (
            await s.execute(select(AICreditBalance).where(AICreditBalance.user_id == user_id))
        ).scalar_one()
        bal.free_daily_remaining = 0
        bal.last_free_reset_date = datetime.now(UTC).date() - timedelta(days=1)
        await s.commit()

    barrier2 = asyncio.Barrier(4)

    async def trigger_reset():
        async with maker() as s:
            u = await s.get(User, user_id)
            await barrier2.wait()
            return await get_or_refresh_credits(s, u)

    await asyncio.gather(*(trigger_reset() for _ in range(4)))

    async with maker() as s:
        resets = (
            await s.execute(
                select(AICreditLedgerEntry).where(
                    AICreditLedgerEntry.user_id == user_id,
                    AICreditLedgerEntry.transaction_type == "free_credit_reset",
                )
            )
        ).scalars().all()
        assert len(resets) == 1

    await engine.dispose()


@requires_pg
@pytest.mark.asyncio
async def test_pg_concurrent_duplicate_refund_and_settlement_race():
    engine = await _make_pg_engine()
    maker = async_sessionmaker(engine, class_=AsyncSession, expire_on_commit=False)
    user_id = await _seed_user(maker)
    async with maker() as s:
        user = await s.get(User, user_id)
        await get_or_refresh_credits(s, user)
        _, res = await reserve_ai_credits_detailed(
            s, user, credit_cost=2, request_id=f"pg-ref-{user_id}"
        )
        res_id = res.id

    barrier = asyncio.Barrier(2)

    async def do_refund() -> bool:
        async with maker() as s:
            u = await s.get(User, user_id)
            r = await s.get(AICreditReservation, res_id)
            await barrier.wait()
            return await refund_ai_credits(s, u, reservation=r)

    outcomes = await asyncio.gather(do_refund(), do_refund())
    assert outcomes.count(True) == 1
    assert outcomes.count(False) == 1

    async with maker() as s:
        await settle_credit_reservation(s, await s.get(AICreditReservation, res_id))
        final_res = await s.get(AICreditReservation, res_id)
        assert final_res.status == "refunded"

    await engine.dispose()


@requires_pg
@pytest.mark.asyncio
async def test_pg_concurrent_expiry_and_grants():
    engine = await _make_pg_engine()
    maker = async_sessionmaker(engine, class_=AsyncSession, expire_on_commit=False)
    user_id = await _seed_user(maker)
    cfg = get_settings().model_copy(update={"internal_tester_entitlements_enabled": True})
    async with maker() as s:
        user = await s.get(User, user_id)
        await get_or_refresh_credits(s, user)
        await grant_credits_to_source(s, user_id, source="bonus", amount=20)
        tester = InternalTester(
            user_id=user_id,
            enabled=True,
            expires_at=datetime.now(UTC) + timedelta(days=30),
            ai_credit_allowance=100,
        )
        plan = SubscriptionPlan(
            code=f"pg-{uuid.uuid4().hex[:8]}",
            display_name="PG Plan",
            billing_period=BillingPeriod.MONTHLY.value,
            monthly_ai_credits=150,
            active=True,
        )
        s.add_all([tester, plan])
        await s.commit()
        await s.refresh(tester)
        await s.refresh(plan)
        sub = UserSubscription(
            user_id=user_id,
            plan_id=plan.id,
            status="active",
            provider="manual_test",
            current_period_start=datetime.now(UTC) - timedelta(days=1),
            current_period_end=datetime.now(UTC) + timedelta(days=30),
        )
        s.add(sub)
        await s.commit()
        await s.refresh(sub)
        tester_id, sub_id = tester.id, sub.id

    async def do_expire() -> int:
        async with maker() as s:
            return await expire_credits_for_source(
                s, user_id, source="bonus", idempotency_key=f"pg-exp-{user_id}"
            )

    exp_res = await asyncio.gather(do_expire(), do_expire())
    assert sorted(exp_res) == [0, 20]

    async def do_tester_grant() -> int:
        async with maker() as s:
            r = await grant_monthly_tester_credits(s, tester_id, cfg)
            return r.credits_granted

    t_res = await asyncio.gather(do_tester_grant(), do_tester_grant())
    assert sorted(t_res) == [0, 100]

    async def do_sub_grant() -> int:
        async with maker() as s:
            r = await grant_subscription_period_credits(s, sub_id, "2026-12", settings=cfg)
            return r.credits_granted

    s_res = await asyncio.gather(do_sub_grant(), do_sub_grant())
    assert sorted(s_res) == [0, 150]

    await engine.dispose()
