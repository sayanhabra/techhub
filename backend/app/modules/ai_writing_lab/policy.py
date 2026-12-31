"""Authoritative pricing, entitlement checks and usage caps for shared AI credits."""

import asyncio
import hmac
import json
from collections import OrderedDict
from datetime import UTC, timedelta
from uuid import UUID

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings
from app.core.exceptions import AppError, ConflictError
from app.modules.ai.models import AIUsageLog
from app.modules.auth.models import User

from .schemas import GenerationResponse, WritingFeature, WritingRequest


def price(feature: WritingFeature, body: WritingRequest) -> int:
    if (
        feature.short_input_cost is not None
        and feature.short_input_chars is not None
        and len(body.input_text) <= feature.short_input_chars
    ):
        return feature.short_input_cost
    return feature.length_costs.get(body.length, feature.estimated_credits)


def enforce_access(
    settings: Settings,
    user: User,
    body: WritingRequest,
    *,
    has_premium: bool | None = None,
) -> None:
    effective_premium = bool(user.is_premium) if has_premium is None else has_premium
    if effective_premium:
        return
    selectors = {
        "length": body.length,
        "tone": body.tone,
        "language": body.language,
        **{
            k: v
            for k, v in body.options.items()
            if k in {"mode", "format", "style", "emoji", "explain"}
        },
    }
    keys={body.tool_id,*(f"{body.tool_id}:{k}:{v}" for k,v in selectors.items())}
    if keys & settings.ai_writing_premium_options:
        raise AppError("Premium access required",status_code=403,code="PREMIUM_REQUIRED")


def fingerprint(settings:Settings,owner:UUID,body:WritingRequest)->str:
    data=body.model_dump(exclude={"request_id","expected_credits"})
    message=json.dumps([str(owner),data],sort_keys=True,ensure_ascii=False).encode()
    return hmac.digest(
        settings.jwt_secret_key.encode(), b"writing-usage-v1\x00" + message, "sha256"
    ).hex()


async def enforce_counts(
    db: AsyncSession,
    settings: Settings,
    user: User,
    audit: AIUsageLog,
    *,
    has_premium: bool | None = None,
) -> None:
    # Shared balance UPDATE holds the account lock. This statement sees prior
    # commits and our own pending usage row, which is excluded from both counts.
    effective_premium = bool(user.is_premium) if has_premium is None else has_premium
    cap = settings.ai_writing_daily_generations
    if effective_premium and settings.ai_writing_premium_daily_generations is not None:
        cap = settings.ai_writing_premium_daily_generations
    repeats=settings.ai_writing_daily_regenerations
    if cap is None and repeats is None:
        return
    start=audit.created_at.astimezone(UTC).replace(hour=0,minute=0,second=0,microsecond=0)
    total,same=(await db.execute(select(
        func.count(AIUsageLog.id),
        func.count(AIUsageLog.id).filter(AIUsageLog.writing_fingerprint==audit.writing_fingerprint)
    ).where(AIUsageLog.user_id==user.id,AIUsageLog.task_type.startswith("writing:"),
            AIUsageLog.id!=audit.id,AIUsageLog.created_at>=start,
            AIUsageLog.created_at<start+timedelta(days=1)))).one()
    if cap is not None and total>=cap:
        raise AppError("Daily generation limit reached",status_code=429,code="GENERATION_LIMIT")
    if repeats is not None and same>repeats:
        raise AppError("Regeneration limit reached",status_code=429,code="REGENERATION_LIMIT")


# Short-lived same-worker response replay. Persistent owner-scoped usage IDs
# prevent a second debit even after eviction, restart or worker changes.
_recent: OrderedDict[UUID,tuple[float,str,GenerationResponse]]=OrderedDict()


def remember(response:GenerationResponse,signature:str)->None:
    loop=asyncio.get_running_loop()
    key=response.generation_id
    expiry=loop.time()+120
    _recent[key]=(expiry,signature,response)
    if len(_recent)>128:
        _recent.popitem(last=False)
    def expire()->None:
        entry=_recent.get(key)
        if entry and entry[0]==expiry:
            _recent.pop(key,None)
    loop.call_later(120,expire)


def replay(audit:AIUsageLog,owner:UUID,signature:str)->GenerationResponse:
    if audit.user_id!=owner or audit.writing_fingerprint!=signature:
        raise ConflictError("Request ID already used")
    entry=_recent.get(audit.id)
    if entry and entry[1]==signature and entry[0]>asyncio.get_running_loop().time():
        return entry[2].model_copy(update={"idempotent_replay":True})
    raise ConflictError("Writing request already completed", details={
        "generation_id":str(audit.id),"credits_used":audit.credits_charged})

