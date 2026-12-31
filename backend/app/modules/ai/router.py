"""AI utilities API routes (optional, credit-gated)."""

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_request_settings
from app.core.database import get_db
from app.core.rate_limit import rate_limit
from app.core.security import get_current_user
from app.modules.ai.schemas import (
    AICaptionRequest,
    AICreditBalanceOut,
    AIEmailRequest,
    AIGrammarRequest,
    AISummarizeRequest,
    AITranslateRequest,
    AIUtilityResponse,
)
from app.modules.ai.service import (
    get_or_refresh_credits,
    get_reserved_credits,
    run_ai_task,
    to_credit_balance_out,
)
from app.modules.auth.models import User

router = APIRouter(prefix="/ai", tags=["AI Utilities"])
ai_rate_limit = rate_limit("ai_utility", lambda s: s.rate_limit_ai_per_minute)


@router.get("/credits", response_model=AICreditBalanceOut)
async def get_credits(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> AICreditBalanceOut:
    """Inspect current free daily and paid AI credit balances."""
    from app.modules.subscriptions.service import grant_due_monthly_subscription_credits

    await grant_due_monthly_subscription_credits(db, current_user.id, settings)
    balance = await get_or_refresh_credits(db, current_user, settings=settings)
    reserved = await get_reserved_credits(db, current_user.id)
    return to_credit_balance_out(balance, reserved_credits=reserved)


@router.post("/summarize", response_model=AIUtilityResponse, dependencies=[Depends(ai_rate_limit)])
async def summarize(
    payload: AISummarizeRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> AIUtilityResponse:
    return await run_ai_task(
        db,
        current_user,
        task_type="summarize",
        system_prompt=f"Summarize text clearly using {payload.style} style.",
        user_prompt=payload.text,
        settings=settings,
    )


@router.post("/translate", response_model=AIUtilityResponse, dependencies=[Depends(ai_rate_limit)])
async def translate(
    payload: AITranslateRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> AIUtilityResponse:
    source_hint = f"from {payload.source_language} " if payload.source_language else ""
    return await run_ai_task(
        db,
        current_user,
        task_type="translate",
        system_prompt=f"Translate text {source_hint}into {payload.target_language}.",
        user_prompt=payload.text,
        settings=settings,
    )


@router.post("/grammar", response_model=AIUtilityResponse, dependencies=[Depends(ai_rate_limit)])
async def grammar_check(
    payload: AIGrammarRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> AIUtilityResponse:
    return await run_ai_task(
        db,
        current_user,
        task_type="grammar",
        system_prompt=f"Correct grammar and spelling while keeping a {payload.tone} tone.",
        user_prompt=payload.text,
        settings=settings,
    )


@router.post("/caption", response_model=AIUtilityResponse, dependencies=[Depends(ai_rate_limit)])
async def generate_caption(
    payload: AICaptionRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> AIUtilityResponse:
    hashtags = "Include 3-5 relevant hashtags." if payload.include_hashtags else "No hashtags."
    return await run_ai_task(
        db,
        current_user,
        task_type="caption",
        system_prompt=f"Write a concise {payload.platform} caption. {hashtags}",
        user_prompt=payload.topic,
        settings=settings,
    )


@router.post(
    "/email-writer", response_model=AIUtilityResponse, dependencies=[Depends(ai_rate_limit)]
)
async def write_email(
    payload: AIEmailRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> AIUtilityResponse:
    return await run_ai_task(
        db,
        current_user,
        task_type="email_writer",
        system_prompt=(f"Draft a {payload.tone} email addressed to a {payload.recipient_role}."),
        user_prompt=payload.purpose,
        settings=settings,
    )
