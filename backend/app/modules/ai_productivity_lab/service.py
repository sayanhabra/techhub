import asyncio
from uuid import uuid5

from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings
from app.core.exceptions import (
    AppError,
    BadRequestError,
    ExternalServiceError,
    ForbiddenError,
    QuotaExceededError,
)
from app.modules.ai.models import AIUsageLog
from app.modules.ai.providers import get_ai_provider
from app.modules.ai.purchase_links import destination
from app.modules.ai.service import get_or_refresh_credits, reserve_ai_credits
from app.modules.auth.models import User
from app.modules.entitlements.service import has_effective_premium

from .decisions import DECISIONS, finish_decision
from .execution import EXECUTION, finish_execution
from .meetings import MEETINGS, validate_meeting
from .planning import validate_plan
from .quality import IncompleteResponse, decode, instruction, task_lines
from .registry import MAX_INPUT, TASK_PREFIX, TOOLS, ToolId, configured_tool
from .schemas import ALL_CONTRACTS, Activity, Catalog, GenerateRequest, GenerateResult, ToolInfo
from .telemetry import GenerationUsage


def catalog(settings: Settings) -> Catalog:
    return Catalog(
        upgrade_url=destination(settings.subscription_upgrade_url),
        credit_packs_url=destination(settings.ai_credit_packs_url),
        max_input_chars=min(MAX_INPUT, settings.ai_max_input_chars),
        tools=[
            ToolInfo(
                id=key,
                max_input_chars=min(spec.input_chars, settings.ai_max_input_chars),
                max_task_lines=task_lines(key),
                horizon_days=spec.horizon_days,
                category=spec.category,
                available=spec.available(settings),
                credits=spec.credits if spec.available(settings) else None,
                premium_only=spec.premium_only,
            )
            for key in TOOLS
            for spec in [configured_tool(key, settings)]
        ],
    )


async def recent(db: AsyncSession, user: User) -> list[Activity]:
    query = (
        select(AIUsageLog.task_type, AIUsageLog.created_at)
        .where(
            AIUsageLog.user_id == user.id,
            AIUsageLog.task_type.in_([TASK_PREFIX + key.value for key in TOOLS]),
        )
        .order_by(AIUsageLog.created_at.desc())
        .limit(5)
    )
    return [
        Activity(tool_id=ToolId(task.removeprefix(TASK_PREFIX)), created_at=created)
        for task, created in await db.execute(query)
    ]


async def generate(
    db: AsyncSession, user: User, settings: Settings, body: GenerateRequest
) -> GenerateResult:
    usage = GenerationUsage(body.tool_id)
    try:
        return await _generate(db, user, settings, body, usage)
    finally:
        usage.record(settings)


async def _generate(
    db: AsyncSession, user: User, settings: Settings, body: GenerateRequest, usage: GenerationUsage
) -> GenerateResult:
    spec = configured_tool(body.tool_id, settings)
    cost = spec.credits
    if not spec.available(settings) or cost is None:
        raise AppError("Tool unavailable", status_code=501, code="TOOL_UNAVAILABLE")
    if spec.premium_only and not await has_effective_premium(db, user, settings):
        raise ForbiddenError("Premium access required")
    if cost != body.expected_credits:
        raise AppError("Refresh the tool price", status_code=409, code="PRODUCTIVITY_PRICE_CHANGED")
    source = body.inputs
    input_type, _ = ALL_CONTRACTS[body.tool_id]
    if not isinstance(source, input_type):
        raise BadRequestError("Invalid productivity inputs")
    payload = source.model_dump_json(exclude_unset=True)
    cap = min(spec.input_chars, settings.ai_max_input_chars)
    if len(payload) > cap:
        raise BadRequestError("Input exceeds configured limit")

    provider = get_ai_provider(settings)
    system = instruction(body.tool_id, body.language, cap)
    # Refresh may commit. Claim a unique request in the existing usage ledger afterwards.
    await get_or_refresh_credits(db, user, settings=settings)
    key = uuid5(user.id, f"productivity:{body.request_id}")
    audit = AIUsageLog(
        id=key,
        user_id=user.id,
        task_type=TASK_PREFIX + body.tool_id.value,
        provider=settings.ai_provider,
        model_name=settings.ai_default_model[:80],
        input_chars=len(payload),
        credits_charged=cost,
    )
    try:
        db.add(audit)
        try:
            await db.flush()
        except IntegrityError:
            await db.rollback()
            if await db.get(AIUsageLog, key) is not None:
                usage.outcome = "duplicate"
                raise AppError(
                    "Request already processed",
                    status_code=409,
                    code="PRODUCTIVITY_ALREADY_SETTLED",
                ) from None
            raise
        remaining = await reserve_ai_credits(
            db, user, credit_cost=cost, settings=settings, in_transaction=True
        )
        usage.settlement = "reserved"
        usage.outcome = "provider_error"
        try:
            async with asyncio.timeout(30):
                usage.calls = 1
                completion = await provider.complete(
                    system_prompt=system,
                    user_prompt=payload,
                    max_tokens=spec.tokens,
                    temperature=0.3,
                )
            usage.observe(completion)
            usage.outcome = "invalid_output"
            plan = decode(body.tool_id, completion)
            if body.tool_id in EXECUTION:
                plan = finish_execution(source, plan)
            elif body.tool_id in DECISIONS:
                plan = finish_decision(source, plan)
            elif body.tool_id in MEETINGS:
                validate_meeting(source, plan)
            else:
                validate_plan(source, plan)
        except IncompleteResponse:
            usage.outcome = "incomplete_output"
            raise ExternalServiceError("Incomplete productivity response") from None
        except TimeoutError:
            usage.outcome = "timeout"
            raise ExternalServiceError("Productivity request timed out") from None
        except Exception:
            raise ExternalServiceError("Invalid or unavailable productivity response") from None

        usage.outcome = "settlement_error"
        audit.output_chars = len(completion.output_text)
        audit.model_name = completion.model_name[:80]
        audit.estimated_cost_usd = completion.estimated_cost_usd
        result = GenerateResult(
            tool_id=body.tool_id, data=plan, credits_used=cost, remaining_credits=remaining
        )
        usage.settlement = "unknown"
        usage.charged = None
        await db.commit()
        usage.settlement = "committed"
        usage.outcome = "success"
        usage.charged = cost
        return result
    except (Exception, asyncio.CancelledError) as exc:
        if isinstance(exc, QuotaExceededError):
            usage.outcome = "insufficient_credits"
        if isinstance(exc, asyncio.CancelledError):
            usage.outcome = "cancelled"
        reserved = usage.settlement == "reserved"
        if reserved:
            usage.settlement = "unknown"
            usage.charged = None
        await db.rollback()
        if reserved:
            usage.settlement = "rolled_back"
            usage.charged = 0
            if isinstance(exc, ExternalServiceError):
                raise AppError(
                    "Generation failed. Credit reservation released.",
                    status_code=502,
                    code="PRODUCTIVITY_ROLLED_BACK",
                ) from None
        raise
