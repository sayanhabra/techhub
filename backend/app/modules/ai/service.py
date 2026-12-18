"""AI utility execution with daily free-credit reset and cost audit logging."""

from datetime import UTC, datetime

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.core.exceptions import BadRequestError, QuotaExceededError
from app.modules.ai.models import AICreditBalance, AIUsageLog
from app.modules.ai.providers import get_ai_provider
from app.modules.ai.schemas import AICreditBalanceOut, AIUtilityResponse
from app.modules.auth.models import User


async def get_or_refresh_credits(db: AsyncSession, user: User) -> AICreditBalance:
    """Fetch user's AI credit balance and refresh free daily allowance if a new UTC day began."""
    settings = get_settings()
    today = datetime.now(UTC).date()

    result = await db.execute(select(AICreditBalance).where(AICreditBalance.user_id == user.id))
    balance = result.scalar_one_or_none()
    if balance is None:
        balance = AICreditBalance(
            user_id=user.id,
            free_daily_remaining=settings.ai_free_daily_credits,
            last_free_reset_date=today,
            paid_credits=0,
        )
        db.add(balance)
        await db.commit()
        await db.refresh(balance)
        return balance

    if balance.last_free_reset_date < today:
        balance.free_daily_remaining = settings.ai_free_daily_credits
        balance.last_free_reset_date = today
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


async def add_paid_credits(db: AsyncSession, user_id, credits: int) -> AICreditBalance:
    """Grant paid/bonus AI credits to a user (admin operation)."""
    settings = get_settings()
    today = datetime.now(UTC).date()
    result = await db.execute(select(AICreditBalance).where(AICreditBalance.user_id == user_id))
    balance = result.scalar_one_or_none()
    if balance is None:
        balance = AICreditBalance(
            user_id=user_id,
            free_daily_remaining=settings.ai_free_daily_credits,
            last_free_reset_date=today,
            paid_credits=credits,
        )
        db.add(balance)
    else:
        balance.paid_credits += credits
    await db.commit()
    await db.refresh(balance)
    return balance


async def run_ai_task(
    db: AsyncSession,
    user: User,
    *,
    task_type: str,
    system_prompt: str,
    user_prompt: str,
    credit_cost: int = 1,
) -> AIUtilityResponse:
    """Enforce input bounds and credits, call AI provider, and persist usage log."""
    settings = get_settings()
    if len(user_prompt) > settings.ai_max_input_chars:
        raise BadRequestError(
            f"Input exceeds maximum allowed length of {settings.ai_max_input_chars} characters"
        )

    balance = await get_or_refresh_credits(db, user)
    total_available = balance.free_daily_remaining + balance.paid_credits
    if total_available < credit_cost:
        raise QuotaExceededError("Insufficient AI credits. Try again tomorrow or add credits.")

    provider = get_ai_provider(settings)
    result = await provider.complete(system_prompt=system_prompt, user_prompt=user_prompt)

    # Deduct free daily credits first, then paid credits.
    remaining_to_charge = credit_cost
    if balance.free_daily_remaining >= remaining_to_charge:
        balance.free_daily_remaining -= remaining_to_charge
        remaining_to_charge = 0
    else:
        remaining_to_charge -= balance.free_daily_remaining
        balance.free_daily_remaining = 0
        balance.paid_credits -= remaining_to_charge

    db.add(
        AIUsageLog(
            user_id=user.id,
            task_type=task_type,
            provider=result.provider,
            model_name=result.model_name,
            input_chars=len(user_prompt),
            output_chars=len(result.output_text),
            credits_charged=credit_cost,
            estimated_cost_usd=result.estimated_cost_usd,
        )
    )
    await db.commit()
    await db.refresh(balance)

    return AIUtilityResponse(
        task_type=task_type,
        output_text=result.output_text,
        provider=result.provider,
        model_name=result.model_name,
        credits_charged=credit_cost,
        credits_remaining=balance.free_daily_remaining + balance.paid_credits,
    )
