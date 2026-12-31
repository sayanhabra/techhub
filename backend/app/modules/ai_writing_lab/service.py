"""Atomic, content-free usage accounting for Writing Lab."""

import asyncio
import logging
import time
from datetime import UTC, datetime
from uuid import UUID, uuid5

from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings
from app.core.exceptions import (
    AppError,
    BadRequestError,
    ExternalServiceError,
    ForbiddenError,
)
from app.modules.ai.models import AIUsageLog
from app.modules.ai.providers import AIProvider
from app.modules.ai.service import get_or_refresh_credits, reserve_ai_credits
from app.modules.auth.models import User
from app.modules.entitlements.service import has_effective_premium

from .catalog import catalog_for
from .communication import FORMATS, render_draft
from .creative import TOOLS, Translation, parse_creative
from .creator import CREATORS, parse_creator
from .marketing import FIELDS, parse_marketing
from .policy import enforce_access, enforce_counts, fingerprint, price, remember, replay
from .prompts import build_prompts
from .registry import effective_max_output_tokens, get_tool_spec
from .schemas import (
    EDIT_OUTPUTS,
    Availability,
    ContentOutput,
    GenerationResponse,
    SummaryOutput,
    WritingOutput,
    WritingRequest,
    validate_edit,
    validate_summary,
)
from .validation import extract_json_payload, validate_completion_envelope

logger = logging.getLogger(__name__)
# Process-local per-user concurrency guard preventing overlapping paid requests.
# Multi-instance production deployments should replace this with Redis/advisory locks.
_in_flight_users: set[UUID] = set()


def json_payload(text: str) -> str:
    """Backwards-compatible alias for safe JSON payload extraction."""
    return extract_json_payload(text)


async def generate(
    db: AsyncSession, user: User, settings: Settings, provider: AIProvider, body: WritingRequest
) -> GenerationResponse:
    spec = get_tool_spec(body.tool_id)
    feature = next((t for t in catalog_for(settings).tools if t.id == body.tool_id), None)
    if spec is None or feature is None:
        raise BadRequestError("Unknown writing tool")
    if feature.availability != Availability.AVAILABLE:
        raise ForbiddenError("Writing tool unavailable")

    owner = user.id
    key = uuid5(owner, f"writing:{body.request_id}")
    signature = fingerprint(settings, owner, body)
    if existing := await db.get(AIUsageLog, key):
        return replay(existing, owner, signature)
    has_premium = await has_effective_premium(db, user, settings)
    enforce_access(settings, user, body, has_premium=has_premium)
    max_input = min(spec.max_input_chars, settings.ai_writing_max_input_chars)
    if len(body.input_text) > max_input:
        raise BadRequestError("Writing input exceeds configured limit")
    if body.language not in spec.supported_languages:
        raise BadRequestError("Unsupported writing language")
    if owner in _in_flight_users:
        raise AppError(
            "A writing request is already in progress. Please wait.",
            status_code=429,
            code="CONCURRENT_REQUEST",
        )
    _in_flight_users.add(owner)
    try:
        return await _execute_generation(
            db, user, owner, key, signature, spec, feature, settings, provider, body
        )
    finally:
        _in_flight_users.discard(owner)


async def _execute_generation(
    db: AsyncSession,
    user: User,
    owner: UUID,
    key: UUID,
    signature: str,
    spec,
    feature,
    settings: Settings,
    provider: AIProvider,
    body: WritingRequest,
) -> GenerationResponse:
    system, data = build_prompts(body)
    if len(data) > settings.ai_max_input_chars or len(data.encode("utf-8")) > 16000:
        raise BadRequestError("Writing input and options exceed the configured limit")

    mock = settings.ai_provider == "stub"
    cost=price(feature,body)
    if body.expected_credits is not None and cost!=body.expected_credits:
        raise AppError("Refresh writing prices",status_code=409,code="PRICE_CHANGED")
    # Refresh can commit. Complete it before inserting the unique request claim.
    await get_or_refresh_credits(db, user, settings=settings)
    audit = AIUsageLog(
        id=key,
        writing_fingerprint=signature,
        created_at=datetime.now(UTC),
        user_id=user.id,
        task_type=f"writing:{body.tool_id}",
        provider=settings.ai_provider,
        model_name=settings.ai_default_model[:80],
        input_chars=len(data),
        credits_charged=cost,
    )
    try:
        db.add(audit)
        try:
            await db.flush()
        except IntegrityError:
            await db.rollback()
            if existing:=await db.get(AIUsageLog,key):
                return replay(existing,owner,signature)
            raise

        remaining = await reserve_ai_credits(
            db, user, credit_cost=cost, settings=settings, in_transaction=True
        )
        has_premium = await has_effective_premium(db, user, settings)
        await enforce_counts(db, settings, user, audit, has_premium=has_premium)
        max_output_tokens = effective_max_output_tokens(
            spec,
            settings.ai_writing_max_output_tokens,
            length=body.length,
            input_chars=len(body.input_text),
        )
        started_at = time.monotonic()
        latency_ms = 0
        try:
            async with asyncio.timeout(30):
                completion = await provider.complete(
                    system_prompt=system,
                    user_prompt=data,
                    max_tokens=max_output_tokens,
                    temperature=spec.temperature,
                )
            latency_ms = int((time.monotonic() - started_at) * 1000)
            validate_completion_envelope(
                output_text=completion.output_text,
                finish_reason=completion.finish_reason,
                truncated=completion.truncated,
                completion_tokens=completion.completion_tokens,
                max_output_tokens=max_output_tokens,
            )
            summary = None
            draft = {}
            marketing = None
            creative = None
            if body.tool_id in TOOLS:
                creative, plain = parse_creative(
                    body.tool_id,
                    json_payload(completion.output_text),
                    body.input_text,
                    body.options,
                    mock,
                )
                output = WritingOutput(result=plain, suggestions=[])
            elif body.tool_id in CREATORS:
                marketing, plain = parse_creator(
                    body.tool_id,
                    json_payload(completion.output_text),
                    body.input_text,
                    body.options,
                    body.language,
                    mock,
                )
                output = WritingOutput(result=plain, suggestions=[])
            elif body.tool_id in FIELDS:
                marketing, plain = parse_marketing(
                    body.tool_id,
                    json_payload(completion.output_text),
                    body.input_text,
                    body.options,
                    body.length,
                    mock,
                )
                output = WritingOutput(result=plain, suggestions=[])
            elif body.tool_id in FORMATS:
                draft = render_draft(
                    body.tool_id,
                    json_payload(completion.output_text),
                    body.input_text,
                    body.options,
                    body.language,
                    mock,
                )
                output = WritingOutput(result=draft["body"], suggestions=[])
            elif body.tool_id == "text_summarizer":
                if mock:
                    summary = SummaryOutput(
                        title=body.input_text[:80],
                        summary=body.input_text[:500],
                        key_points=[],
                        suggested_actions=[],
                    )
                else:
                    summary = validate_summary(body, json_payload(completion.output_text))
                output = WritingOutput(result=summary.summary, suggestions=[])
            elif body.tool_id == "content_writer":
                if mock:
                    hint = {"en": "Review the draft.", "bn": "খসড়াটি দেখুন।", "hi": "मसौदा जांचें।"}[
                        body.language
                    ]
                    output = ContentOutput(
                        suggested_title=body.input_text[:100],
                        result=body.input_text,
                        suggestions=[hint],
                    )
                else:
                    output = ContentOutput.model_validate_json(
                        json_payload(completion.output_text), strict=True
                    )
            elif body.tool_id in EDIT_OUTPUTS:
                if mock:
                    output = WritingOutput(result=body.input_text, suggestions=[])
                else:
                    output = validate_edit(body, json_payload(completion.output_text))
            elif mock:
                output = WritingOutput(result=f"[Preview] {body.input_text[:500]}", suggestions=[])
            else:
                output = WritingOutput.model_validate_json(completion.output_text, strict=True)
        except TimeoutError:
            raise ExternalServiceError("Writing provider timed out") from None
        except Exception:
            # Never propagate provider errors or validation excerpts containing source text.
            raise ExternalServiceError(
                "Writing provider failed or returned invalid output"
            ) from None

        if isinstance(creative, Translation) and creative.source_language == body.language:
            raise AppError("Choose another translation target", code="SAME_LANGUAGE")

        audit.model_name = completion.model_name[:80]
        audit.output_chars = len(completion.output_text)
        audit.estimated_cost_usd = completion.estimated_cost_usd
        response = GenerationResponse(
            generation_id=key,
            tool_id=body.tool_id,
            language=body.language,
            prompt_version=spec.prompt_version,
            truncated=completion.truncated,
            input_tokens=completion.prompt_tokens,
            output_tokens=completion.completion_tokens,
            **output.model_dump(),
            **draft,
            marketing=marketing,
            creative=creative,
            **(summary.model_dump() if summary else {}),
            provider=settings.ai_provider,
            model=audit.model_name,
            is_mock=mock,
            credits_used=cost,
            remaining_credits=remaining,
            created_at=datetime.now(UTC),
        )
        await db.commit()
        remember(response, signature)
        logger.info(
            "writing_generation_complete tool_id=%s provider=%s model=%s prompt_version=%s "
            "latency_ms=%d input_tokens=%s output_tokens=%s estimated_cost_usd=%.6f "
            "credits_used=%d status=ok",
            body.tool_id,
            settings.ai_provider,
            audit.model_name,
            spec.prompt_version,
            latency_ms,
            completion.prompt_tokens,
            completion.completion_tokens,
            completion.estimated_cost_usd,
            cost,
        )
        return response
    except (Exception, asyncio.CancelledError) as exc:
        # Release both the request claim and the original free/paid reservation.
        await db.rollback()
        logger.info(
            "writing_generation_aborted tool_id=%s provider=%s prompt_version=%s "
            "latency_ms=%d error_type=%s credits_refunded=%d status=error",
            body.tool_id,
            settings.ai_provider,
            spec.prompt_version,
            int((time.monotonic() - started_at) * 1000) if "started_at" in locals() else 0,
            type(exc).__name__,
            cost,
        )
        raise
