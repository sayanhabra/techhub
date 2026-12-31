"""Unified AI credit wallet service with source-aware reserve, settle, refund, and ledger."""

from datetime import UTC, datetime

from sqlalchemy import func, select, update
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_settings
from app.core.exceptions import BadRequestError, QuotaExceededError
from app.modules.ai.models import (
    AICreditBalance,
    AICreditLedgerEntry,
    AICreditReservation,
    AIUsageLog,
)
from app.modules.ai.providers import get_ai_provider
from app.modules.ai.schemas import AICreditBalanceOut, AIUtilityResponse
from app.modules.auth.models import User

# Centralized deduction priority: expiring/free credits first, purchased last.
DEDUCTION_PRIORITY: tuple[str, ...] = (
    "free",
    "tester",
    "subscription",
    "bonus",
    "legacy_paid",
    "purchased",
)

SOURCE_TO_COLUMN: dict[str, str] = {
    "free": "free_daily_remaining",
    "tester": "tester_credits",
    "subscription": "subscription_credits",
    "bonus": "bonus_credits",
    "legacy_paid": "paid_credits",
    "purchased": "purchased_credits",
}


def _select_wallet_stmt(user_id, db: AsyncSession):
    stmt = select(AICreditBalance).where(AICreditBalance.user_id == user_id)
    bind = db.get_bind()
    if bind is not None and bind.dialect.name == "postgresql":
        stmt = stmt.with_for_update()
    return stmt


def _total_of(balance: AICreditBalance) -> int:
    return (
        int(balance.free_daily_remaining)
        + int(balance.tester_credits)
        + int(balance.subscription_credits)
        + int(balance.bonus_credits)
        + int(balance.paid_credits)
        + int(balance.purchased_credits)
    )


async def get_or_refresh_credits(
    db: AsyncSession,
    user: User,
    *,
    settings: Settings | None = None,
) -> AICreditBalance:
    """Fetch user's AI credit balance and refresh free daily allowance if a new UTC day began."""
    cfg = settings or get_settings()
    today = datetime.now(UTC).date()

    result = await db.execute(select(AICreditBalance).where(AICreditBalance.user_id == user.id))
    balance = result.scalar_one_or_none()
    if balance is None:
        try:
            async with db.begin_nested():
                balance = AICreditBalance(
                    user_id=user.id,
                    free_daily_remaining=cfg.ai_free_daily_credits,
                    last_free_reset_date=today,
                    paid_credits=0,
                    subscription_credits=0,
                    tester_credits=0,
                    bonus_credits=0,
                    purchased_credits=0,
                )
                db.add(balance)
                await db.flush()
            await db.commit()
            await db.refresh(balance)
            return balance
        except IntegrityError:
            balance = (
                await db.execute(select(AICreditBalance).where(AICreditBalance.user_id == user.id))
            ).scalar_one()

    if balance.last_free_reset_date < today:
        prev_free = int(balance.free_daily_remaining)
        prev_date = balance.last_free_reset_date
        updated = (
            await db.execute(
                update(AICreditBalance)
                .where(
                    AICreditBalance.user_id == user.id,
                    AICreditBalance.last_free_reset_date < today,
                )
                .values(
                    free_daily_remaining=cfg.ai_free_daily_credits,
                    last_free_reset_date=today,
                )
                .returning(AICreditBalance.free_daily_remaining)
            )
        ).first()
        if updated is not None:
            new_free = int(updated[0])
            db.add(
                AICreditLedgerEntry(
                    user_id=user.id,
                    reservation_id=None,
                    transaction_type="free_credit_reset",
                    credit_source="free",
                    amount=new_free - prev_free,
                    balance_before=prev_free,
                    balance_after=new_free,
                    idempotency_key=f"free_reset:{user.id}:{today.isoformat()}",
                    status="completed",
                    reason=f"daily_utc_reset:{prev_date.isoformat()}->{today.isoformat()}",
                )
            )
        await db.commit()
        await db.refresh(balance)

    return balance


async def get_reserved_credits(db: AsyncSession, user_id) -> int:
    """Return sum of currently reserved (in-flight) credits for a user."""
    total = (
        await db.execute(
            select(func.coalesce(func.sum(AICreditReservation.credit_cost), 0)).where(
                AICreditReservation.user_id == user_id,
                AICreditReservation.status == "reserved",
            )
        )
    ).scalar_one()
    return int(total or 0)


def to_credit_balance_out(
    balance: AICreditBalance,
    *,
    reserved_credits: int = 0,
) -> AICreditBalanceOut:
    return AICreditBalanceOut(
        free_daily_remaining=balance.free_daily_remaining,
        last_free_reset_date=balance.last_free_reset_date,
        paid_credits=balance.paid_credits,
        subscription_credits=balance.subscription_credits,
        tester_credits=balance.tester_credits,
        bonus_credits=balance.bonus_credits,
        purchased_credits=balance.purchased_credits,
        reserved_credits=reserved_credits,
        total_available=_total_of(balance),
    )


async def expire_credits_for_source(
    db: AsyncSession,
    user_id,
    *,
    source: str,
    reason: str = "credit_expiration",
    idempotency_key: str | None = None,
) -> int:
    """Idempotently expire remaining credits in a single source bucket.

    Returns the number of credits expired (0 if bucket was already empty or key reused).
    """
    if source not in SOURCE_TO_COLUMN:
        raise BadRequestError(f"Unsupported credit source: {source}")
    if source == "purchased":
        raise BadRequestError("Purchased credits cannot be expired via generic expiry helper")

    if idempotency_key is not None:
        existing_entry = (
            await db.execute(
                select(AICreditLedgerEntry).where(
                    AICreditLedgerEntry.idempotency_key == idempotency_key
                )
            )
        ).scalar_one_or_none()
        if existing_entry is not None:
            return 0

    balance = (await db.execute(_select_wallet_stmt(user_id, db))).scalar_one_or_none()
    if balance is None:
        return 0

    column_name = SOURCE_TO_COLUMN[source]
    before = int(getattr(balance, column_name))
    if before <= 0:
        return 0

    setattr(balance, column_name, 0)
    db.add(
        AICreditLedgerEntry(
            user_id=user_id,
            reservation_id=None,
            transaction_type="expiration",
            credit_source=source,
            amount=-before,
            balance_before=before,
            balance_after=0,
            idempotency_key=idempotency_key,
            status="completed",
            reason=reason,
        )
    )
    await db.commit()
    return before


async def reconcile_user_wallet(db: AsyncSession, user_id) -> dict[str, object]:
    """Read-only wallet consistency check. Never mutates balances or ledger rows."""
    balance = (
        await db.execute(select(AICreditBalance).where(AICreditBalance.user_id == user_id))
    ).scalar_one_or_none()
    if balance is None:
        return {
            "ok": True,
            "wallet_exists": False,
            "issues": [],
            "buckets": {},
            "total_available": 0,
            "reserved_credits": 0,
            "ledger_entry_count": 0,
        }

    issues: list[str] = []
    buckets: dict[str, int] = {}
    for source, col in SOURCE_TO_COLUMN.items():
        value = int(getattr(balance, col))
        buckets[source] = value
        if value < 0:
            issues.append(f"negative_balance:{source}={value}")

    reserved = await get_reserved_credits(db, user_id)
    if reserved < 0:
        issues.append(f"negative_reserved:{reserved}")

    ledger_entries = (
        await db.execute(
            select(AICreditLedgerEntry)
            .where(AICreditLedgerEntry.user_id == user_id)
            .order_by(AICreditLedgerEntry.created_at.asc())
        )
    ).scalars().all()

    open_reservations = (
        await db.execute(
            select(AICreditReservation).where(
                AICreditReservation.user_id == user_id,
                AICreditReservation.status == "reserved",
            )
        )
    ).scalars().all()

    for res in open_reservations:
        alloc_sum = sum(int(v) for v in (res.source_allocations_json or {}).values())
        if alloc_sum != int(res.credit_cost):
            issues.append(
                f"reservation_allocation_mismatch:{res.id}:{alloc_sum}!={res.credit_cost}"
            )

    return {
        "ok": len(issues) == 0,
        "wallet_exists": True,
        "issues": issues,
        "buckets": buckets,
        "total_available": _total_of(balance),
        "reserved_credits": reserved,
        "open_reservation_count": len(open_reservations),
        "ledger_entry_count": len(ledger_entries),
    }


async def grant_credits_to_source(
    db: AsyncSession,
    user_id,
    *,
    source: str,
    amount: int,
    reason: str = "credit_grant",
    idempotency_key: str | None = None,
    settings: Settings | None = None,
) -> AICreditBalance:
    """Grant credits into a specific source bucket with append-only ledger entry."""
    if source not in SOURCE_TO_COLUMN:
        raise BadRequestError(f"Unsupported credit source: {source}")
    if amount <= 0:
        raise BadRequestError("Credit grant amount must be positive")

    cfg = settings or get_settings()
    today = datetime.now(UTC).date()
    column_name = SOURCE_TO_COLUMN[source]

    if idempotency_key is not None:
        existing_entry = (
            await db.execute(
                select(AICreditLedgerEntry).where(
                    AICreditLedgerEntry.idempotency_key == idempotency_key
                )
            )
        ).scalar_one_or_none()
        if existing_entry is not None:
            return (
                await db.execute(select(AICreditBalance).where(AICreditBalance.user_id == user_id))
            ).scalar_one()

    balance = (await db.execute(_select_wallet_stmt(user_id, db))).scalar_one_or_none()
    if balance is None:
        balance = AICreditBalance(
            user_id=user_id,
            free_daily_remaining=cfg.ai_free_daily_credits,
            last_free_reset_date=today,
            paid_credits=0,
            subscription_credits=0,
            tester_credits=0,
            bonus_credits=0,
            purchased_credits=0,
        )
        db.add(balance)
        await db.flush()

    before = int(getattr(balance, column_name))
    after = before + amount
    setattr(balance, column_name, after)

    db.add(
        AICreditLedgerEntry(
            user_id=user_id,
            reservation_id=None,
            transaction_type="allocation",
            credit_source=source,
            amount=amount,
            balance_before=before,
            balance_after=after,
            idempotency_key=idempotency_key,
            status="completed",
            reason=reason,
        )
    )
    await db.commit()
    await db.refresh(balance)
    return balance


async def add_paid_credits(
    db: AsyncSession,
    user_id,
    credits: int,
    *,
    settings: Settings | None = None,
) -> AICreditBalance:
    """Grant legacy paid/bonus AI credits to a user (admin operation)."""
    return await grant_credits_to_source(
        db,
        user_id,
        source="legacy_paid",
        amount=credits,
        reason="admin_manual_grant",
        settings=settings,
    )


async def reserve_ai_credits_detailed(
    db: AsyncSession,
    user: User,
    *,
    credit_cost: int = 1,
    request_id: str | None = None,
    reason: str = "ai_generation",
    settings: Settings | None = None,
    in_transaction: bool = False,
) -> tuple[int, AICreditReservation | None]:
    """Atomically reserve credits across sources and record exact per-source allocation."""
    cfg = settings or get_settings()
    if credit_cost <= 0:
        balance = await get_or_refresh_credits(db, user, settings=cfg)
        return _total_of(balance), None

    if request_id is not None:
        existing = (
            await db.execute(
                select(AICreditReservation).where(AICreditReservation.request_id == request_id)
            )
        ).scalar_one_or_none()
        if existing is not None:
            balance = (
                await db.execute(select(AICreditBalance).where(AICreditBalance.user_id == user.id))
            ).scalar_one()
            return _total_of(balance), existing

    if not in_transaction:
        from app.modules.subscriptions.service import grant_due_monthly_subscription_credits

        await get_or_refresh_credits(db, user, settings=cfg)
        await grant_due_monthly_subscription_credits(db, user.id, cfg)

    remaining_total = 0
    allocations: dict[str, int] = {}
    ledger_entries: list[AICreditLedgerEntry] = []

    for _attempt in range(5):
        balance = (await db.execute(_select_wallet_stmt(user.id, db))).scalar_one_or_none()
        if balance is None:
            raise QuotaExceededError("Insufficient AI credits. Try again tomorrow or add credits.")

        total_before = _total_of(balance)
        if total_before < credit_cost:
            raise QuotaExceededError("Insufficient AI credits. Try again tomorrow or add credits.")

        remaining_to_deduct = credit_cost
        allocations = {}
        ledger_entries = []

        for source in DEDUCTION_PRIORITY:
            if remaining_to_deduct <= 0:
                break
            col = SOURCE_TO_COLUMN[source]
            available = int(getattr(balance, col))
            if available <= 0:
                continue
            take = min(available, remaining_to_deduct)
            allocations[source] = take
            remaining_to_deduct -= take
            ledger_entries.append(
                AICreditLedgerEntry(
                    user_id=user.id,
                    reservation_id=None,
                    transaction_type="reservation",
                    credit_source=source,
                    amount=-take,
                    balance_before=available,
                    balance_after=available - take,
                    status="reserved",
                    reason=reason,
                )
            )

        # Atomic conditional UPDATE prevents overspend even without row-level FOR UPDATE (SQLite).
        update_vals = {
            SOURCE_TO_COLUMN[src]: getattr(AICreditBalance, SOURCE_TO_COLUMN[src]) - take
            for src, take in allocations.items()
        }
        claimed = (
            await db.execute(
                update(AICreditBalance)
                .where(
                    AICreditBalance.user_id == user.id,
                    *(
                        getattr(AICreditBalance, SOURCE_TO_COLUMN[src]) >= take
                        for src, take in allocations.items()
                    ),
                )
                .values(**update_vals)
                .returning(
                    AICreditBalance.free_daily_remaining,
                    AICreditBalance.tester_credits,
                    AICreditBalance.subscription_credits,
                    AICreditBalance.bonus_credits,
                    AICreditBalance.paid_credits,
                    AICreditBalance.purchased_credits,
                )
            )
        ).first()
        if claimed is not None:
            remaining_total = sum(int(v) for v in claimed)
            break
    else:
        raise QuotaExceededError("Insufficient AI credits. Try again tomorrow or add credits.")

    reservation = AICreditReservation(
        user_id=user.id,
        request_id=request_id,
        credit_cost=credit_cost,
        status="reserved",
        source_allocations_json=allocations,
        reason=reason,
    )
    db.add(reservation)
    await db.flush()

    for entry in ledger_entries:
        entry.reservation_id = reservation.id
        db.add(entry)

    if not in_transaction:
        await db.commit()
        await db.refresh(reservation)

    return remaining_total, reservation


async def reserve_ai_credits(
    db: AsyncSession,
    user: User,
    *,
    credit_cost: int = 1,
    settings: Settings | None = None,
    in_transaction: bool = False,
) -> int:
    """Backward-compatible wrapper returning remaining total after source-aware reservation."""
    remaining, _ = await reserve_ai_credits_detailed(
        db,
        user,
        credit_cost=credit_cost,
        settings=settings,
        in_transaction=in_transaction,
    )
    return remaining


async def settle_credit_reservation(
    db: AsyncSession,
    reservation: AICreditReservation | None,
) -> None:
    """Atomically settle a reserved credit hold (idempotent)."""
    if reservation is None:
        return
    now = datetime.now(UTC)
    updated = (
        await db.execute(
            update(AICreditReservation)
            .where(
                AICreditReservation.id == reservation.id,
                AICreditReservation.status == "reserved",
            )
            .values(status="settled", resolved_at=now)
            .returning(AICreditReservation.id)
        )
    ).first()
    if updated is None:
        return
    for source, amount in reservation.source_allocations_json.items():
        if amount <= 0 or source not in SOURCE_TO_COLUMN:
            continue
        balance = (
            await db.execute(
                select(AICreditBalance).where(AICreditBalance.user_id == reservation.user_id)
            )
        ).scalar_one_or_none()
        current_val = int(getattr(balance, SOURCE_TO_COLUMN[source])) if balance else 0
        db.add(
            AICreditLedgerEntry(
                user_id=reservation.user_id,
                reservation_id=reservation.id,
                transaction_type="settlement",
                credit_source=source,
                amount=-int(amount),
                balance_before=current_val,
                balance_after=current_val,
                status="settled",
                reason=reservation.reason,
            )
        )
    await db.commit()


async def refund_ai_credits(
    db: AsyncSession,
    user: User,
    *,
    credit_cost: int = 1,
    reservation: AICreditReservation | None = None,
) -> bool:
    """Refund reserved credits back to the EXACT original source buckets (idempotent).

    Returns True if a refund was applied, False if already refunded/settled.
    """
    target_res = reservation
    if target_res is None:
        target_res = (
            await db.execute(
                select(AICreditReservation)
                .where(
                    AICreditReservation.user_id == user.id,
                    AICreditReservation.status == "reserved",
                    AICreditReservation.credit_cost == credit_cost,
                )
                .order_by(AICreditReservation.created_at.desc())
                .limit(1)
            )
        ).scalar_one_or_none()

    if target_res is None:
        # No open reservation to refund — refuse to mint unbacked paid_credits.
        return False

    now = datetime.now(UTC)
    claimed = (
        await db.execute(
            update(AICreditReservation)
            .where(
                AICreditReservation.id == target_res.id,
                AICreditReservation.user_id == user.id,
                AICreditReservation.status == "reserved",
            )
            .values(status="refunded", resolved_at=now)
            .returning(
                AICreditReservation.source_allocations_json,
                AICreditReservation.created_at,
            )
        )
    ).first()
    if claimed is None:
        # Duplicate refund or already settled — strictly no-op.
        return False

    allocations: dict[str, int] = claimed[0] or {}
    res_created_at: datetime | None = claimed[1]
    res_created_utc = (
        res_created_at.replace(tzinfo=UTC)
        if res_created_at is not None and res_created_at.tzinfo is None
        else res_created_at
    )
    balance = (await db.execute(_select_wallet_stmt(user.id, db))).scalar_one_or_none()
    if balance is None:
        await db.commit()
        return False

    for source, raw_amount in allocations.items():
        amount = int(raw_amount)
        if amount <= 0 or source not in SOURCE_TO_COLUMN:
            continue
        col = SOURCE_TO_COLUMN[source]
        before = int(getattr(balance, col))

        # Do not inflate free credits after a daily UTC reset has already occurred.
        if (
            source == "free"
            and res_created_utc is not None
            and res_created_utc.date() < balance.last_free_reset_date
        ):
            db.add(
                AICreditLedgerEntry(
                    user_id=user.id,
                    reservation_id=target_res.id,
                    transaction_type="refund",
                    credit_source=source,
                    amount=0,
                    balance_before=before,
                    balance_after=before,
                    status="skipped_expired",
                    reason=f"refund_skipped_after_reset:orig={amount}:{target_res.reason}"[:120],
                )
            )
            continue

        # Do not resurrect tester/subscription credits into a bucket expired after reservation.
        if source in {"tester", "subscription"} and res_created_utc is not None:
            expired_after = (
                await db.execute(
                    select(AICreditLedgerEntry.id)
                    .where(
                        AICreditLedgerEntry.user_id == user.id,
                        AICreditLedgerEntry.credit_source == source,
                        AICreditLedgerEntry.transaction_type == "expiration",
                        AICreditLedgerEntry.created_at >= res_created_at,
                    )
                    .limit(1)
                )
            ).scalar_one_or_none()
            if expired_after is not None:
                db.add(
                    AICreditLedgerEntry(
                        user_id=user.id,
                        reservation_id=target_res.id,
                        transaction_type="refund",
                        credit_source=source,
                        amount=0,
                        balance_before=before,
                        balance_after=before,
                        status="skipped_expired",
                        reason=(
                            f"refund_skipped_after_expiry:orig={amount}:{target_res.reason}"[:120]
                        ),
                    )
                )
                continue

        after = before + amount
        setattr(balance, col, after)
        db.add(
            AICreditLedgerEntry(
                user_id=user.id,
                reservation_id=target_res.id,
                transaction_type="refund",
                credit_source=source,
                amount=amount,
                balance_before=before,
                balance_after=after,
                status="refunded",
                reason=f"refund:{target_res.reason}",
            )
        )

    await db.commit()
    return True


async def record_ai_usage(
    db: AsyncSession,
    user: User,
    *,
    task_type: str,
    provider: str,
    model_name: str,
    input_chars: int,
    output_chars: int,
    credits_charged: int,
    estimated_cost_usd: float,
) -> None:
    """Persist cost-control audit log without storing prompt or document content."""
    db.add(
        AIUsageLog(
            user_id=user.id,
            task_type=task_type,
            provider=provider,
            model_name=model_name,
            input_chars=input_chars,
            output_chars=output_chars,
            credits_charged=credits_charged,
            estimated_cost_usd=estimated_cost_usd,
        )
    )
    await db.commit()


async def run_ai_task(
    db: AsyncSession,
    user: User,
    *,
    task_type: str,
    system_prompt: str,
    user_prompt: str,
    credit_cost: int = 1,
    settings: Settings | None = None,
) -> AIUtilityResponse:
    """Enforce input bounds and atomic source-aware reservation, call provider, and settle."""
    cfg = settings or get_settings()
    if len(user_prompt) > cfg.ai_max_input_chars:
        raise BadRequestError(
            f"Input exceeds maximum allowed length of {cfg.ai_max_input_chars} characters"
        )

    remaining, reservation = await reserve_ai_credits_detailed(
        db,
        user,
        credit_cost=credit_cost,
        reason=task_type,
        settings=cfg,
    )

    provider = get_ai_provider(cfg)
    try:
        result = await provider.complete(system_prompt=system_prompt, user_prompt=user_prompt)
    except Exception:
        await refund_ai_credits(db, user, credit_cost=credit_cost, reservation=reservation)
        raise

    await settle_credit_reservation(db, reservation)
    await record_ai_usage(
        db,
        user,
        task_type=task_type,
        provider=result.provider,
        model_name=result.model_name,
        input_chars=len(user_prompt),
        output_chars=len(result.output_text),
        credits_charged=credit_cost,
        estimated_cost_usd=result.estimated_cost_usd,
    )

    return AIUtilityResponse(
        task_type=task_type,
        output_text=result.output_text,
        provider=result.provider,
        model_name=result.model_name,
        credits_charged=credit_cost,
        credits_remaining=remaining,
    )
