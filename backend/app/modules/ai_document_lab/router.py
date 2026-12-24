"""API routes for AI Document Lab feature catalog and AI PDF Summary."""

from fastapi import APIRouter, Depends, File, Form, UploadFile
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_request_settings
from app.core.database import get_db
from app.core.exceptions import NotFoundError
from app.core.rate_limit import rate_limit
from app.core.security import get_current_user
from app.modules.ai_document_lab.jobs import document_job_store
from app.modules.ai_document_lab.pdf_summary_service import summarize_pdf_document
from app.modules.ai_document_lab.schemas import (
    DocumentJobOut,
    DocumentLabFeaturesResponse,
    PdfSummaryResponse,
    SummaryLanguage,
    SummaryMode,
)
from app.modules.ai_document_lab.service import get_document_lab_features
from app.modules.auth.models import User

router = APIRouter(prefix="/ai/document", tags=["AI Document Lab"])
features_rate_limit = rate_limit(
    "ai_document_features",
    lambda s: s.rate_limit_public_action_per_minute,
)
ai_doc_rate_limit = rate_limit(
    "ai_document_summary",
    lambda s: s.rate_limit_ai_per_minute,
)


@router.get(
    "/features",
    response_model=DocumentLabFeaturesResponse,
    dependencies=[Depends(features_rate_limit)],
)
async def get_features(
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> DocumentLabFeaturesResponse:
    """Return AI Document Lab module status, categories, and all planned tool definitions."""
    return await get_document_lab_features(db, settings=settings)


@router.post(
    "/pdf-summary",
    response_model=PdfSummaryResponse,
    dependencies=[Depends(ai_doc_rate_limit)],
)
async def create_pdf_summary(
    file: UploadFile = File(...),
    summary_mode: SummaryMode = Form(default="short"),
    output_language: SummaryLanguage = Form(default="en"),
    custom_instruction: str | None = Form(default=None),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> PdfSummaryResponse:
    """Upload a PDF explicitly, extract & chunk text, and return a structured AI summary.

    Temporary PDF files are deleted immediately after processing.
    """
    # Bound memory read to max_file_mb + 1 byte to reject oversized uploads safely.
    max_bytes = settings.ai_pdf_summary_max_file_mb * 1024 * 1024
    pdf_bytes = await file.read(max_bytes + 1)
    return await summarize_pdf_document(
        db,
        current_user,
        file_name=file.filename,
        content_type=file.content_type,
        pdf_bytes=pdf_bytes,
        summary_mode=summary_mode,
        output_language=output_language,
        custom_instruction=custom_instruction,
        settings=settings,
    )


@router.get(
    "/jobs/{job_id}",
    response_model=DocumentJobOut,
    dependencies=[Depends(features_rate_limit)],
)
async def get_document_job(
    job_id: str,
    current_user: User = Depends(get_current_user),
) -> DocumentJobOut:
    """Inspect status/result of a user-owned AI Document Lab job."""
    job = document_job_store.get_for_user(job_id=job_id, owner_user_id=current_user.id)
    if job is None:
        raise NotFoundError("Document job not found or expired.")
    return job
