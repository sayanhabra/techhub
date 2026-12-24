"""Business logic for the DailyVibe module."""

import asyncio
import hashlib
import secrets
import uuid
from datetime import UTC, datetime

from sqlalchemy import case, func, select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings
from app.core.exceptions import (
    BadRequestError,
    ExternalServiceError,
    NotFoundError,
    QuotaExceededError,
)
from app.modules.ai.models import AICreditBalance, AIUsageLog
from app.modules.ai.providers import get_ai_provider
from app.modules.ai.service import get_or_refresh_credits
from app.modules.auth.models import User
from app.modules.daily_vibe.cache import (
    DailyVibeCache,
    build_feed_cache_key,
    default_daily_vibe_cache,
)
from app.modules.daily_vibe.models import (
    Quote,
    QuoteCategory,
    QuoteGenerationJob,
    QuoteReport,
)
from app.modules.daily_vibe.moderation import moderate_quote_text, normalize_quote_text
from app.modules.daily_vibe.schemas import (
    AdminQuoteReviewRequest,
    AdminReportOut,
    AdminReportReviewRequest,
    BatchGenerateRequest,
    BatchGenerateResponse,
    QuoteCategoryOut,
    QuoteFeedResponse,
    QuoteGenerateRequest,
    QuoteGenerateResponse,
    QuoteOut,
    QuoteReportRequest,
    QuoteReportResponse,
)
from app.modules.daily_vibe.seed_data import compute_content_hash

GLOBAL_DAILY_GEN_CAP = 5000
QUOTE_CREDIT_COST = 1


def _localize_category_name(category: QuoteCategory, lang: str) -> str:
    if lang == "bn":
        return category.name_bn
    if lang == "hi":
        return category.name_hi
    return category.name_en


def _serialize_quote(quote: Quote, category: QuoteCategory | None, lang: str) -> QuoteOut:
    cat_name = _localize_category_name(category, lang) if category else quote.category_slug
    return QuoteOut(
        id=quote.id,
        text=quote.text,
        language=quote.language,  # type: ignore[arg-type]
        category_slug=quote.category_slug,
        category_name=cat_name,
        tone=quote.tone,
        author_name=quote.author_name,
        source_type=quote.source_type,
        publication_status=quote.publication_status,
        published_at=quote.published_at,
        created_at=quote.created_at,
    )


async def list_categories(db: AsyncSession, *, lang: str = "en") -> list[QuoteCategoryOut]:
    categories = (
        await db.execute(
            select(QuoteCategory)
            .where(QuoteCategory.is_active.is_(True))
            .order_by(QuoteCategory.sort_order.asc(), QuoteCategory.slug.asc())
        )
    ).scalars().all()

    counts_rows = (
        await db.execute(
            select(Quote.category_id, func.count(Quote.id))
            .where(
                Quote.publication_status == "published",
                Quote.moderation_status == "clean",
                Quote.language == lang,
            )
            .group_by(Quote.category_id)
        )
    ).all()
    counts = {row[0]: int(row[1]) for row in counts_rows}

    return [
        QuoteCategoryOut(
            id=cat.id,
            slug=cat.slug,
            name=_localize_category_name(cat, lang),
            name_en=cat.name_en,
            name_bn=cat.name_bn,
            name_hi=cat.name_hi,
            description=cat.description,
            icon_name=cat.icon_name,
            accent_hex=cat.accent_hex,
            sort_order=cat.sort_order,
            quote_count=counts.get(cat.id, 0),
        )
        for cat in categories
    ]


async def get_feed(
    db: AsyncSession,
    *,
    lang: str = "en",
    category: str | None = None,
    tone: str | None = None,
    q: str | None = None,
    limit: int = 20,
    offset: int = 0,
    cache: DailyVibeCache | None = None,
) -> QuoteFeedResponse:
    date_key = datetime.now(UTC).date().isoformat()
    active_cache = cache or default_daily_vibe_cache
    search_term = (q or "").strip()
    use_cache = not search_term

    cache_key = build_feed_cache_key(
        language=lang,
        category=category,
        tone=tone,
        date_key=date_key,
        limit=limit,
        offset=offset,
    )

    if use_cache:
        cached = await active_cache.get(cache_key)
        if isinstance(cached, QuoteFeedResponse):
            return cached.model_copy(update={"cache_hit": True})

    filters = [
        Quote.publication_status == "published",
        Quote.moderation_status == "clean",
        Quote.language == lang,
    ]
    if category:
        filters.append(Quote.category_slug == category.strip().lower())
    if tone:
        filters.append(Quote.tone == tone.strip().lower())
    if search_term:
        # Never log search_term; apply parameterized substring filter only.
        filters.append(Quote.text.ilike(f"%{search_term}%"))

    total = int(
        (await db.execute(select(func.count(Quote.id)).where(*filters))).scalar_one()
    )
    rows = (
        await db.execute(
            select(Quote, QuoteCategory)
            .join(QuoteCategory, QuoteCategory.id == Quote.category_id)
            .where(*filters)
            .order_by(Quote.published_at.desc(), Quote.created_at.desc(), Quote.id.asc())
            .limit(limit)
            .offset(offset)
        )
    ).all()

    items = [_serialize_quote(quote_row, cat, lang) for quote_row, cat in rows]

    daily_quote: QuoteOut | None = None
    if total > 0 and not search_term:
        seed_input = f"{date_key}:{lang}:{(category or 'all').lower()}:{(tone or 'all').lower()}"
        seed = int(hashlib.sha256(seed_input.encode()).hexdigest(), 16)
        pick_offset = seed % total
        pick_row = (
            await db.execute(
                select(Quote, QuoteCategory)
                .join(QuoteCategory, QuoteCategory.id == Quote.category_id)
                .where(*filters)
                .order_by(Quote.id.asc())
                .limit(1)
                .offset(pick_offset)
            )
        ).first()
        if pick_row is not None:
            daily_quote = _serialize_quote(pick_row[0], pick_row[1], lang)

    response = QuoteFeedResponse(
        language=lang,  # type: ignore[arg-type]
        date_key=date_key,
        daily_quote=daily_quote,
        items=items,
        total=total,
        limit=limit,
        offset=offset,
        cache_hit=False,
    )
    if use_cache:
        await active_cache.set(cache_key, response, ttl_seconds=900)
    return response


async def get_random_quote(
    db: AsyncSession,
    *,
    lang: str = "en",
    category: str | None = None,
) -> QuoteOut:
    filters = [
        Quote.publication_status == "published",
        Quote.moderation_status == "clean",
        Quote.language == lang,
    ]
    if category:
        filters.append(Quote.category_slug == category.strip().lower())

    total = int(
        (await db.execute(select(func.count(Quote.id)).where(*filters))).scalar_one()
    )
    if total <= 0:
        raise NotFoundError("No published quotes found for the selected filter")

    pick_offset = secrets.randbelow(total)
    row = (
        await db.execute(
            select(Quote, QuoteCategory)
            .join(QuoteCategory, QuoteCategory.id == Quote.category_id)
            .where(*filters)
            .order_by(Quote.id.asc())
            .limit(1)
            .offset(pick_offset)
        )
    ).first()
    if row is None:
        raise NotFoundError("No published quotes found")
    return _serialize_quote(row[0], row[1], lang)


async def get_quote_by_id(
    db: AsyncSession,
    quote_id: uuid.UUID,
    *,
    lang: str | None = None,
) -> QuoteOut:
    row = (
        await db.execute(
            select(Quote, QuoteCategory)
            .join(QuoteCategory, QuoteCategory.id == Quote.category_id)
            .where(
                Quote.id == quote_id,
                Quote.publication_status == "published",
                Quote.moderation_status == "clean",
            )
        )
    ).first()
    if row is None:
        raise NotFoundError("Quote not found")
    quote, category = row
    return _serialize_quote(quote, category, lang or quote.language)


async def submit_quote_report(
    db: AsyncSession,
    *,
    quote_id: uuid.UUID,
    payload: QuoteReportRequest,
    reporter: User | None,
) -> QuoteReportResponse:
    exists = (
        await db.execute(select(Quote.id).where(Quote.id == quote_id))
    ).scalar_one_or_none()
    if exists is None:
        raise NotFoundError("Quote not found")

    report = QuoteReport(
        quote_id=quote_id,
        reporter_user_id=reporter.id if reporter is not None else None,
        reason=payload.reason,
        details=payload.details.strip() if payload.details else None,
        status="open",
    )
    db.add(report)
    await db.commit()
    await db.refresh(report)
    return QuoteReportResponse(
        id=report.id,
        quote_id=report.quote_id,
        status=report.status,
        created_at=report.created_at,
    )


def _build_quote_system_prompt(language: str, category_slug: str, tone: str, length: str) -> str:
    length_guide = {
        "short": "1 brief sentence (under 14 words)",
        "medium": "1 to 2 balanced sentences (under 30 words)",
        "long": "2 to 3 reflective sentences (under 55 words)",
    }.get(length, "1 to 2 balanced sentences")
    lang_name = {"en": "English", "bn": "Bengali", "hi": "Hindi"}.get(language, "English")
    return (
        f"Write one original, unattributed quote in {lang_name} "
        f"about {category_slug} with a {tone} tone. "
        f"Length: {length_guide}. "
        "Do NOT attribute it to any real person, do NOT add quotation marks, "
        "and do NOT include unsafe or harmful instructions."
    )


async def _refund_credits(db: AsyncSession, user_id: uuid.UUID, amount: int) -> None:
    if amount <= 0:
        return
    await db.execute(
        update(AICreditBalance)
        .where(AICreditBalance.user_id == user_id)
        .values(paid_credits=AICreditBalance.paid_credits + amount)
    )
    await db.commit()


async def create_generation_job(
    db: AsyncSession,
    *,
    user: User,
    payload: QuoteGenerateRequest,
    settings: Settings,
) -> QuoteGenerateResponse:
    """Idempotent, credit-controlled AI quote generation with moderation and refund policy.

    Credit policy:
    - Replays with an identical `(user_id, idempotency_key)` that already completed
      return the original result with `credits_charged = 0`.
    - Failed, timed-out, or moderation-rejected generations automatically refund
      the reserved credit back to `AICreditBalance`.
    - Private `topic_hint` text is NEVER persisted (only `prompt_chars`).
    """
    cat_slug = payload.category_slug.strip().lower()
    category = (
        await db.execute(
            select(QuoteCategory).where(
                QuoteCategory.slug == cat_slug,
                QuoteCategory.is_active.is_(True),
            )
        )
    ).scalar_one_or_none()
    if category is None:
        raise BadRequestError("Unknown DailyVibe category slug")

    if payload.idempotency_key:
        existing_job = (
            await db.execute(
                select(QuoteGenerationJob).where(
                    QuoteGenerationJob.user_id == user.id,
                    QuoteGenerationJob.idempotency_key == payload.idempotency_key,
                )
            )
        ).scalar_one_or_none()
        if existing_job is not None and existing_job.status == "completed":
            quote_out: QuoteOut | None = None
            if existing_job.result_quote_id is not None:
                q_row = (
                    await db.execute(
                        select(Quote).where(Quote.id == existing_job.result_quote_id)
                    )
                ).scalar_one_or_none()
                if q_row is not None:
                    quote_out = _serialize_quote(q_row, category, payload.language)
            balance = await get_or_refresh_credits(db, user, settings=settings)
            return QuoteGenerateResponse(
                job_id=existing_job.id,
                status="completed",
                credits_charged=0,
                credits_remaining=balance.free_daily_remaining + balance.paid_credits,
                provider=existing_job.provider,
                model_name=existing_job.model_name,
                idempotent_replay=True,
                quote=quote_out,
                message="Returned cached idempotent generation result.",
            )

    today_start = datetime.now(UTC).replace(hour=0, minute=0, second=0, microsecond=0)
    daily_count = int(
        (
            await db.execute(
                select(func.count(QuoteGenerationJob.id)).where(
                    QuoteGenerationJob.created_at >= today_start
                )
            )
        ).scalar_one()
        or 0
    )
    if daily_count >= GLOBAL_DAILY_GEN_CAP:
        raise QuotaExceededError("Daily AI quote generation budget reached. Try again later.")

    await get_or_refresh_credits(db, user, settings=settings)
    deduct_free = case(
        (AICreditBalance.free_daily_remaining >= QUOTE_CREDIT_COST, QUOTE_CREDIT_COST),
        else_=AICreditBalance.free_daily_remaining,
    )
    deduct_paid = QUOTE_CREDIT_COST - deduct_free
    reserved = (
        await db.execute(
            update(AICreditBalance)
            .where(
                AICreditBalance.user_id == user.id,
                (AICreditBalance.free_daily_remaining + AICreditBalance.paid_credits)
                >= QUOTE_CREDIT_COST,
            )
            .values(
                free_daily_remaining=AICreditBalance.free_daily_remaining - deduct_free,
                paid_credits=AICreditBalance.paid_credits - deduct_paid,
            )
            .returning(AICreditBalance.free_daily_remaining, AICreditBalance.paid_credits)
        )
    ).first()
    await db.commit()
    if reserved is None:
        raise QuotaExceededError("Insufficient AI credits. Try again tomorrow or add credits.")

    remaining_credits = int(reserved[0]) + int(reserved[1])
    user_prompt = (payload.topic_hint or f"A {payload.tone} thought on {cat_slug}").strip()

    job = QuoteGenerationJob(
        user_id=user.id,
        idempotency_key=payload.idempotency_key,
        language=payload.language,
        category_slug=cat_slug,
        tone=payload.tone,
        quote_length=payload.quote_length,
        status="pending",
        credits_charged=QUOTE_CREDIT_COST,
        prompt_chars=len(payload.topic_hint or ""),
    )
    db.add(job)
    await db.commit()
    await db.refresh(job)

    provider = get_ai_provider(settings)
    sys_prompt = _build_quote_system_prompt(
        payload.language, cat_slug, payload.tone, payload.quote_length
    )

    try:
        ai_result = await asyncio.wait_for(
            provider.complete(system_prompt=sys_prompt, user_prompt=user_prompt),
            timeout=25.0,
        )
    except TimeoutError as exc:
        await _refund_credits(db, user.id, QUOTE_CREDIT_COST)
        job.status = "failed"
        job.credits_charged = 0
        job.error_code = "PROVIDER_TIMEOUT"
        await db.commit()
        raise ExternalServiceError("AI quote generation timed out. Credit refunded.") from exc
    except Exception:
        await _refund_credits(db, user.id, QUOTE_CREDIT_COST)
        job.status = "failed"
        job.credits_charged = 0
        job.error_code = "PROVIDER_ERROR"
        await db.commit()
        raise

    cleaned_text = normalize_quote_text(ai_result.output_text)
    existing_hashes_rows = (
        await db.execute(select(Quote.content_hash).where(Quote.language == payload.language))
    ).all()
    existing_hashes = {r[0] for r in existing_hashes_rows}
    mod = moderate_quote_text(
        cleaned_text,
        language=payload.language,
        existing_hashes=existing_hashes,
    )

    if mod.status == "rejected":
        await _refund_credits(db, user.id, QUOTE_CREDIT_COST)
        job.status = "failed"
        job.credits_charged = 0
        job.provider = ai_result.provider
        job.model_name = ai_result.model_name
        job.error_code = "MODERATION_REJECTED"
        await db.commit()
        raise BadRequestError(
            "Generated quote did not pass safety or originality checks. Credit refunded.",
            details={"flags": list(mod.flags)},
        )

    digest = compute_content_hash(cleaned_text, payload.language)
    quote = Quote(
        text=cleaned_text,
        language=payload.language,
        category_id=category.id,
        category_slug=category.slug,
        tone=payload.tone,
        author_name=None,
        source_type="ai_generated",
        publication_status="pending_review",
        moderation_status=mod.status,
        moderation_flags_json=list(mod.flags),
        content_hash=digest,
    )
    db.add(quote)
    await db.flush()

    approx_tokens = max(1, (len(user_prompt) + len(cleaned_text)) // 4)
    job.status = "completed"
    job.provider = ai_result.provider
    job.model_name = ai_result.model_name
    job.tokens_used = approx_tokens
    job.estimated_cost_usd = ai_result.estimated_cost_usd
    job.result_quote_id = quote.id

    db.add(
        AIUsageLog(
            user_id=user.id,
            task_type="daily_vibe_quote",
            provider=ai_result.provider,
            model_name=ai_result.model_name,
            input_chars=len(user_prompt),
            output_chars=len(cleaned_text),
            credits_charged=QUOTE_CREDIT_COST,
            estimated_cost_usd=ai_result.estimated_cost_usd,
        )
    )
    await db.commit()
    await db.refresh(quote)

    return QuoteGenerateResponse(
        job_id=job.id,
        status="completed",
        credits_charged=QUOTE_CREDIT_COST,
        credits_remaining=remaining_credits,
        provider=ai_result.provider,
        model_name=ai_result.model_name,
        moderation_status=mod.status,
        quote=_serialize_quote(quote, category, payload.language),
        message="Original AI quote generated (queued pending review before public feed).",
    )


async def generate_batch_candidates(
    db: AsyncSession,
    *,
    payload: BatchGenerateRequest,
    settings: Settings,
) -> BatchGenerateResponse:
    """Admin batch content pipeline generating moderated candidate quotes into `pending_review`."""
    provider = get_ai_provider(settings)
    created_ids: list[uuid.UUID] = []
    flagged_count = 0
    rejected_dups = 0

    for item in payload.batches:
        cat_slug = item.category_slug.strip().lower()
        category = (
            await db.execute(
                select(QuoteCategory).where(QuoteCategory.slug == cat_slug)
            )
        ).scalar_one_or_none()
        if category is None:
            continue

        existing_rows = (
            await db.execute(
                select(Quote.content_hash, Quote.text).where(Quote.language == item.language)
            )
        ).all()
        existing_hashes = {r[0] for r in existing_rows}
        existing_texts = [r[1] for r in existing_rows]

        sys_prompt = _build_quote_system_prompt(
            item.language, cat_slug, item.tone, item.quote_length
        )
        for _ in range(item.count):
            ai_res = await asyncio.wait_for(
                provider.complete(
                    system_prompt=sys_prompt,
                    user_prompt=f"Fresh {item.tone} reflection for {cat_slug}",
                ),
                timeout=25.0,
            )
            cleaned = normalize_quote_text(ai_res.output_text)
            mod = moderate_quote_text(
                cleaned,
                language=item.language,
                existing_hashes=existing_hashes,
                existing_texts=existing_texts,
            )
            if mod.status == "rejected":
                rejected_dups += 1
                continue
            if mod.status == "flagged":
                flagged_count += 1

            digest = compute_content_hash(cleaned, item.language)
            quote = Quote(
                text=cleaned,
                language=item.language,
                category_id=category.id,
                category_slug=cat_slug,
                tone=item.tone,
                author_name=None,
                source_type="ai_generated",
                publication_status="pending_review",
                moderation_status=mod.status,
                moderation_flags_json=list(mod.flags),
                content_hash=digest,
            )
            db.add(quote)
            await db.flush()
            existing_hashes.add(digest)
            existing_texts.append(cleaned)
            created_ids.append(quote.id)

    await db.commit()
    return BatchGenerateResponse(
        created_candidates=len(created_ids),
        flagged_count=flagged_count,
        rejected_duplicates=rejected_dups,
        candidate_ids=created_ids,
    )


async def list_review_queue(db: AsyncSession, *, limit: int = 50) -> list[QuoteOut]:
    rows = (
        await db.execute(
            select(Quote, QuoteCategory)
            .join(QuoteCategory, QuoteCategory.id == Quote.category_id)
            .where(Quote.publication_status.in_(("pending_review", "flagged", "draft")))
            .order_by(Quote.created_at.desc())
            .limit(limit)
        )
    ).all()
    return [_serialize_quote(q, cat, q.language) for q, cat in rows]


async def review_quote(
    db: AsyncSession,
    *,
    quote_id: uuid.UUID,
    payload: AdminQuoteReviewRequest,
    reviewer: User,
) -> QuoteOut:
    row = (
        await db.execute(
            select(Quote, QuoteCategory)
            .join(QuoteCategory, QuoteCategory.id == Quote.category_id)
            .where(Quote.id == quote_id)
        )
    ).first()
    if row is None:
        raise NotFoundError("Quote not found")
    quote, category = row
    now = datetime.now(UTC)

    match payload.action:
        case "approve":
            quote.publication_status = "approved"
            quote.moderation_status = "clean"
        case "publish":
            quote.publication_status = "published"
            quote.moderation_status = "clean"
            quote.published_at = now
        case "reject":
            quote.publication_status = "rejected"
            quote.moderation_status = "rejected"
        case "flag":
            quote.publication_status = "flagged"
            quote.moderation_status = "flagged"

    quote.reviewed_by_user_id = reviewer.id
    quote.reviewed_at = now
    await db.commit()
    await default_daily_vibe_cache.invalidate_prefix("daily_vibe:feed:")
    return _serialize_quote(quote, category, quote.language)


async def list_reports(db: AsyncSession, *, status_filter: str | None = None) -> list[AdminReportOut]:
    stmt = select(QuoteReport).order_by(QuoteReport.created_at.desc()).limit(100)
    if status_filter:
        stmt = stmt.where(QuoteReport.status == status_filter)
    rows = (await db.execute(stmt)).scalars().all()
    return [
        AdminReportOut(
            id=r.id,
            quote_id=r.quote_id,
            reporter_user_id=r.reporter_user_id,
            reason=r.reason,
            details=r.details,
            status=r.status,
            created_at=r.created_at,
        )
        for r in rows
    ]


async def review_report(
    db: AsyncSession,
    *,
    report_id: uuid.UUID,
    payload: AdminReportReviewRequest,
) -> AdminReportOut:
    report = (
        await db.execute(select(QuoteReport).where(QuoteReport.id == report_id))
    ).scalar_one_or_none()
    if report is None:
        raise NotFoundError("Report not found")
    report.status = payload.status
    await db.commit()
    await db.refresh(report)
    return AdminReportOut(
        id=report.id,
        quote_id=report.quote_id,
        reporter_user_id=report.reporter_user_id,
        reason=report.reason,
        details=report.details,
        status=report.status,
        created_at=report.created_at,
    )
