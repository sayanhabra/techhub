"""DailyVibe FastAPI routes mounted under /api/v1/daily-vibe."""

import uuid

from fastapi import APIRouter, Depends, Path, Query
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_request_settings
from app.core.database import get_db
from app.core.rate_limit import rate_limit
from app.core.security import get_current_user, get_optional_current_user, require_admin
from app.modules.auth.models import User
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
    QuoteLanguageLiteral,
    QuoteOut,
    QuoteReportRequest,
    QuoteReportResponse,
)
from app.modules.daily_vibe.service import (
    create_generation_job,
    generate_batch_candidates,
    get_feed,
    get_quote_by_id,
    get_random_quote,
    list_categories,
    list_reports,
    list_review_queue,
    review_quote,
    review_report,
    submit_quote_report,
)

router = APIRouter(prefix="/daily-vibe", tags=["DailyVibe"])

ai_generate_rate_limit = rate_limit("daily_vibe_generate", lambda s: s.rate_limit_ai_per_minute)
report_rate_limit = rate_limit("daily_vibe_report", lambda s: s.rate_limit_public_action_per_minute)
read_rate_limit = rate_limit("daily_vibe_read", lambda s: max(60, s.rate_limit_public_action_per_minute * 2))


@router.get(
    "/feed",
    response_model=QuoteFeedResponse,
    dependencies=[Depends(read_rate_limit)],
)
async def feed(
    lang: QuoteLanguageLiteral = Query(default="en"),
    category: str | None = Query(default=None, max_length=40),
    tone: str | None = Query(default=None, max_length=32),
    q: str | None = Query(default=None, max_length=120),
    limit: int = Query(default=20, ge=1, le=50),
    offset: int = Query(default=0, ge=0),
    db: AsyncSession = Depends(get_db),
) -> QuoteFeedResponse:
    """Public read-only DailyVibe quote feed with deterministic daily highlight."""
    return await get_feed(
        db,
        lang=lang,
        category=category,
        tone=tone,
        q=q,
        limit=limit,
        offset=offset,
    )


@router.get(
    "/random",
    response_model=QuoteOut,
    dependencies=[Depends(read_rate_limit)],
)
async def random_quote(
    lang: QuoteLanguageLiteral = Query(default="en"),
    category: str | None = Query(default=None, max_length=40),
    db: AsyncSession = Depends(get_db),
) -> QuoteOut:
    """Return a random published DailyVibe quote (no AI credits consumed)."""
    return await get_random_quote(db, lang=lang, category=category)


@router.get("/categories", response_model=list[QuoteCategoryOut])
async def categories(
    lang: QuoteLanguageLiteral = Query(default="en"),
    db: AsyncSession = Depends(get_db),
) -> list[QuoteCategoryOut]:
    """List active DailyVibe categories with published quote counts."""
    return await list_categories(db, lang=lang)


@router.get("/quotes/{quote_id}", response_model=QuoteOut)
async def quote_detail(
    quote_id: uuid.UUID = Path(...),
    lang: QuoteLanguageLiteral | None = Query(default=None),
    db: AsyncSession = Depends(get_db),
) -> QuoteOut:
    """Fetch a single published DailyVibe quote by UUID."""
    return await get_quote_by_id(db, quote_id, lang=lang)


@router.post(
    "/generate",
    response_model=QuoteGenerateResponse,
    dependencies=[Depends(ai_generate_rate_limit)],
)
async def generate_quote(
    payload: QuoteGenerateRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> QuoteGenerateResponse:
    """Authenticated, idempotent, credit-controlled AI quote generation."""
    return await create_generation_job(db, user=current_user, payload=payload, settings=settings)


@router.post(
    "/quotes/{quote_id}/report",
    response_model=QuoteReportResponse,
    dependencies=[Depends(report_rate_limit)],
)
async def report_quote(
    payload: QuoteReportRequest,
    quote_id: uuid.UUID = Path(...),
    reporter: User | None = Depends(get_optional_current_user),
    db: AsyncSession = Depends(get_db),
) -> QuoteReportResponse:
    """Submit a quality/safety report for a DailyVibe quote."""
    return await submit_quote_report(
        db,
        quote_id=quote_id,
        payload=payload,
        reporter=reporter,
    )


# ---------------------------------------------------------------------------
# Protected Admin Moderation & Batch Content Pipeline Endpoints
# ---------------------------------------------------------------------------


@router.get(
    "/admin/review-queue",
    response_model=list[QuoteOut],
    dependencies=[Depends(require_admin)],
)
async def admin_review_queue(
    limit: int = Query(default=50, ge=1, le=200),
    db: AsyncSession = Depends(get_db),
) -> list[QuoteOut]:
    return await list_review_queue(db, limit=limit)


@router.post(
    "/admin/quotes/{quote_id}/review",
    response_model=QuoteOut,
)
async def admin_review_quote(
    payload: AdminQuoteReviewRequest,
    quote_id: uuid.UUID = Path(...),
    admin_user: User = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
) -> QuoteOut:
    return await review_quote(db, quote_id=quote_id, payload=payload, reviewer=admin_user)


@router.post(
    "/admin/batch-generate",
    response_model=BatchGenerateResponse,
    dependencies=[Depends(require_admin)],
)
async def admin_batch_generate(
    payload: BatchGenerateRequest,
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> BatchGenerateResponse:
    return await generate_batch_candidates(db, payload=payload, settings=settings)


@router.get(
    "/admin/reports",
    response_model=list[AdminReportOut],
    dependencies=[Depends(require_admin)],
)
async def admin_list_reports(
    status: str | None = Query(default=None, max_length=24),
    db: AsyncSession = Depends(get_db),
) -> list[AdminReportOut]:
    return await list_reports(db, status_filter=status)


@router.post(
    "/admin/reports/{report_id}/review",
    response_model=AdminReportOut,
    dependencies=[Depends(require_admin)],
)
async def admin_review_report(
    payload: AdminReportReviewRequest,
    report_id: uuid.UUID = Path(...),
    db: AsyncSession = Depends(get_db),
) -> AdminReportOut:
    return await review_report(db, report_id=report_id, payload=payload)
