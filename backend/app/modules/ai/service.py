"""AI utility execution with atomic credit reservation and cost audit logging."""

from datetime import UTC, datetime

from sqlalchemy import case, select, update
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_settings
from app.core.exceptions import BadRequestError, QuotaExceededError
from app.modules.ai.models import AICreditBalance, AIUsageLog
from app.modules.ai.providers import get_ai_provider
from app.modules.ai.schemas import AICreditBalanceOut, AIUtilityResponse
from app.modules.auth.models import User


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
        )
        await db.commit()
        await db.refresh(balance)

    return balance


def to_credit_balance_out(balance: AICreditBalance) -> AICreditBalanceOut:
    return AICreditBalanceOut(
        free_daily_remaining=balance.free_daily_remaining,
        last_free_reset_date=balance.last_free_reset_date,
        paid_credits=balance.paid_credits,
        total_available=balance.free_daily_remaining + balance.paid_credits,
    )


async def add_paid_credits(
    db: AsyncSession,
    user_id,
    credits: int,
    *,
    settings: Settings | None = None,
) -> AICreditBalance:
    """Grant paid/bonus AI credits to a user (admin operation)."""
    cfg = settings or get_settings()
    today = datetime.now(UTC).date()
    result = await db.execute(select(AICreditBalance).where(AICreditBalance.user_id == user_id))
    balance = result.scalar_one_or_none()
    if balance is None:
        balance = AICreditBalance(
            user_id=user_id,
            free_daily_remaining=cfg.ai_free_daily_credits,
            last_free_reset_date=today,
            paid_credits=credits,
        )
        db.add(balance)
    else:
        await db.execute(
            update(AICreditBalance)
            .where(AICreditBalance.user_id == user_id)
            .values(paid_credits=AICreditBalance.paid_credits + credits)
        )
    await db.commit()
    balance = (
        await db.execute(select(AICreditBalance).where(AICreditBalance.user_id == user_id))
    ).scalar_one()
    return balance


async def reserve_ai_credits(
    db: AsyncSession,
    user: User,
    *,
    credit_cost: int = 1,
    settings: Settings | None = None,
    in_transaction: bool = False,
) -> int:
    """In transaction mode the caller must refresh first and own commit/rollback."""
    cfg = settings or get_settings()
    if not in_transaction:
        await get_or_refresh_credits(db, user, settings=cfg)

    deduct_free = case(
        (AICreditBalance.free_daily_remaining >= credit_cost, credit_cost),
        else_=AICreditBalance.free_daily_remaining,
    )
    deduct_paid = credit_cost - deduct_free

    reserved = (
        await db.execute(
            update(AICreditBalance)
            .where(
                AICreditBalance.user_id == user.id,
                (AICreditBalance.free_daily_remaining + AICreditBalance.paid_credits)
                >= credit_cost,
            )
            .values(
                free_daily_remaining=AICreditBalance.free_daily_remaining - deduct_free,
                paid_credits=AICreditBalance.paid_credits - deduct_paid,
            )
            .returning(AICreditBalance.free_daily_remaining, AICreditBalance.paid_credits)
        )
    ).first()
    if not in_transaction:
        await db.commit()

    if reserved is None:
        raise QuotaExceededError("Insufficient AI credits. Try again tomorrow or add credits.")

    return int(reserved[0]) + int(reserved[1])


async def refund_ai_credits(
    db: AsyncSession,
    user: User,
    *,
    credit_cost: int = 1,
) -> None:
    """Refund previously reserved credits after a failed upstream operation."""
    await db.execute(
        update(AICreditBalance)
        .where(AICreditBalance.user_id == user.id)
        .values(paid_credits=AICreditBalance.paid_credits + credit_cost)
    )
    await db.commit()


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
    """Enforce input bounds and atomic credit reservation, call provider, and log usage."""
    cfg = settings or get_settings()
    if len(user_prompt) > cfg.ai_max_input_chars:
        raise BadRequestError(
            f"Input exceeds maximum allowed length of {cfg.ai_max_input_chars} characters"
        )

    remaining = await reserve_ai_credits(db, user, credit_cost=credit_cost, settings=cfg)

    provider = get_ai_provider(cfg)
    try:
        result = await provider.complete(system_prompt=system_prompt, user_prompt=user_prompt)
    except Exception:
        await refund_ai_credits(db, user, credit_cost=credit_cost)
        raise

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
