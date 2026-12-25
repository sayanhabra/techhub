"""Orchestration service for AI PDF Summary inside AI Document Lab.

Separates PDF extraction from AI provider execution, reuses existing atomic
credit reservation/refund/audit helpers from `app.modules.ai.service`, and
guarantees temporary file cleanup on every exit path.
"""

import json
import re
import uuid
from datetime import UTC, datetime
from pathlib import Path
from typing import Any

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_settings
from app.core.exceptions import (
    AppError,
    BadRequestError,
    ExternalServiceError,
    ForbiddenError,
)
from app.modules.ai.providers import AIProviderResult, get_ai_provider
from app.modules.ai.service import (
    record_ai_usage,
    refund_ai_credits,
    reserve_ai_credits,
)
from app.modules.ai_document_lab.catalog import MODULE_FLAG_KEY
from app.modules.ai_document_lab.jobs import document_job_store
from app.modules.ai_document_lab.pdf_extractor import (
    DocumentChunk,
    chunk_extracted_pages,
    cleanup_temp_file,
    extract_pdf_document,
    save_temp_pdf,
    validate_pdf_upload_metadata,
)
from app.modules.ai_document_lab.prompts import (
    PDF_SUMMARY_PROMPT_VERSION,
    build_chunk_summary_prompt,
    build_consolidation_prompt,
)
from app.modules.ai_document_lab.schemas import (
    DocumentJobOut,
    PdfDocumentMetadataOut,
    PdfSummaryResponse,
    PdfSummaryUsageOut,
    SummaryLanguage,
    SummaryMode,
    SummarySectionOut,
)
from app.modules.auth.models import User
from app.modules.catalog.models import FeatureFlag

PDF_SUMMARY_TOOL_ID = "ai-doc-pdf-summary"
PDF_SUMMARY_FLAG_KEY = "ai_doc_pdf_summary_enabled"
MAX_CUSTOM_INSTRUCTION_CHARS = 300


def _strip_json_fences(raw_text: str) -> str:
    cleaned = raw_text.strip()
    if cleaned.startswith("```"):
        cleaned = re.sub(r"^```(?:json)?\s*", "", cleaned, flags=re.IGNORECASE)
        cleaned = re.sub(r"\s*```$", "", cleaned)
    return cleaned.strip()


def _sanitize_page_refs(raw_refs: Any, *, max_page: int) -> list[int]:
    if not isinstance(raw_refs, list):
        return []
    valid: list[int] = []
    seen: set[int] = set()
    for item in raw_refs:
        if isinstance(item, int) and 1 <= item <= max_page and item not in seen:
            seen.add(item)
            valid.append(item)
    return sorted(valid)


def _validate_structured_summary(
    raw_text: str,
    *,
    fallback_title: str,
    page_count: int,
) -> tuple[str, str, list[SummarySectionOut], list[str], str | None]:
    """Parse and strictly validate JSON summary returned by a real AI provider."""
    cleaned = _strip_json_fences(raw_text)
    try:
        parsed = json.loads(cleaned)
    except json.JSONDecodeError as exc:
        raise ExternalServiceError(
            "The AI model returned an invalid summary structure. Please try again."
        ) from exc

    if not isinstance(parsed, dict):
        raise ExternalServiceError("Unexpected AI summary response format.")

    overview = str(parsed.get("overview") or "").strip()
    if not overview:
        raise ExternalServiceError("AI summary response was missing an overview.")

    title = str(parsed.get("title") or fallback_title).strip()[:160] or fallback_title

    raw_sections = parsed.get("sections")
    sections: list[SummarySectionOut] = []
    if isinstance(raw_sections, list):
        for entry in raw_sections[:12]:
            if not isinstance(entry, dict):
                continue
            heading = str(entry.get("heading") or "").strip()[:140]
            body = str(entry.get("body") or "").strip()
            if not body:
                continue
            sections.append(
                SummarySectionOut(
                    heading=heading or "Summary",
                    body=body,
                    page_references=_sanitize_page_refs(
                        entry.get("page_references"),
                        max_page=page_count,
                    ),
                )
            )

    raw_takeaways = parsed.get("key_takeaways")
    takeaways: list[str] = []
    if isinstance(raw_takeaways, list):
        for item in raw_takeaways[:12]:
            text = str(item).strip()
            if text:
                takeaways.append(text[:400])

    raw_uncertainty = parsed.get("uncertainty_notes")
    uncertainty = str(raw_uncertainty).strip() if raw_uncertainty else None
    if uncertainty and uncertainty.lower() in {"null", "none", "n/a"}:
        uncertainty = None

    return title, overview, sections, takeaways, uncertainty


def _build_mock_summary(
    *,
    file_name: str,
    summary_mode: SummaryMode,
    output_language: SummaryLanguage,
    chunks: list[DocumentChunk],
    page_count: int,
    was_truncated: bool,
) -> tuple[str, str, list[SummarySectionOut], list[str], str | None]:
    """Generate an explicitly labeled development mock summary from real extracted structure."""
    title = Path(file_name).stem.replace("_", " ").replace("-", " ").strip() or file_name
    overview = (
        f"[Mock AI preview — language: {output_language}, mode: {summary_mode}] "
        f"Processed {page_count} page(s) across {len(chunks)} text chunk(s). "
        "Configure an upstream AI provider on the server to generate full semantic summaries."
    )
    sections = [
        SummarySectionOut(
            heading=f"Mock excerpt overview (Pages {chunk.start_page}-{chunk.end_page})",
            body=(
                f"Detected approximately {chunk.estimated_tokens} token(s) in this section. "
                "Real model synthesis is skipped because AI_PROVIDER=stub."
            ),
            page_references=list(
                range(chunk.start_page, min(chunk.end_page, page_count) + 1)
            )[:10],
        )
        for chunk in chunks[:6]
    ]
    takeaways = [
        f"Document contains {page_count} page(s) split into {len(chunks)} chunk(s).",
        "PDF text extraction succeeded; this preview uses the development stub provider.",
    ]
    uncertainty = (
        "Mock mode is active (AI_PROVIDER=stub). Output does not represent a live AI analysis."
    )
    if was_truncated:
        uncertainty += " Some trailing content exceeded the configured chunk cap."
    return title, overview, sections, takeaways, uncertainty


async def _ensure_pdf_summary_enabled(db: AsyncSession, cfg: Settings) -> None:
    if not cfg.ai_document_lab_enabled:
        raise ForbiddenError("AI Document Lab is currently disabled.")

    rows = (
        await db.execute(
            select(FeatureFlag).where(
                FeatureFlag.key.in_([MODULE_FLAG_KEY, PDF_SUMMARY_FLAG_KEY])
            )
        )
    ).scalars().all()
    flags = {row.key: row.is_enabled for row in rows}

    if flags.get(MODULE_FLAG_KEY) is False:
        raise ForbiddenError("AI Document Lab is currently disabled.")
    if flags.get(PDF_SUMMARY_FLAG_KEY) is False:
        raise ForbiddenError("AI PDF Summary is currently disabled.")


async def summarize_pdf_document(
    db: AsyncSession,
    user: User,
    *,
    file_name: str | None,
    content_type: str | None,
    pdf_bytes: bytes,
    summary_mode: SummaryMode,
    output_language: SummaryLanguage,
    custom_instruction: str | None = None,
    settings: Settings | None = None,
) -> PdfSummaryResponse:
    """Validate, extract, chunk, summarize, validate output, and clean temp PDF files."""
    cfg = settings or get_settings()
    await _ensure_pdf_summary_enabled(db, cfg)

    if cfg.ai_provider == "stub" and cfg.environment == "production":
        raise ExternalServiceError(
            "AI PDF Summary is not configured with a live AI provider in production."
        )

    cleaned_instruction = (custom_instruction or "").strip() or None
    if cleaned_instruction and len(cleaned_instruction) > MAX_CUSTOM_INSTRUCTION_CHARS:
        raise BadRequestError(
            f"Custom instruction must be {MAX_CUSTOM_INSTRUCTION_CHARS} characters or fewer."
        )

    max_file_bytes = cfg.ai_pdf_summary_max_file_mb * 1024 * 1024
    safe_name = validate_pdf_upload_metadata(
        file_name=file_name,
        content_type=content_type,
        size_bytes=len(pdf_bytes),
        max_file_bytes=max_file_bytes,
    )

    job_id = str(uuid.uuid4())
    created_at = datetime.now(UTC)
    temp_path: Path | None = None
    credits_reserved = False
    credit_cost = cfg.ai_pdf_summary_credit_cost
    credits_remaining = 0

    try:
        temp_path = save_temp_pdf(pdf_bytes)
        extracted = await extract_pdf_document(
            temp_path,
            file_name=safe_name,
            file_size_bytes=len(pdf_bytes),
            max_pages=cfg.ai_pdf_summary_max_pages,
        )
        chunks, was_truncated = chunk_extracted_pages(
            extracted.pages,
            max_chunks=cfg.ai_pdf_summary_max_chunks,
        )
        if not chunks:
            raise AppError(
                "No readable text chunks could be extracted from this PDF.",
                status_code=422,
                code="PDF_NO_TEXT",
            )

        # Single atomic credit reservation via existing AI service helper.
        credits_remaining = await reserve_ai_credits(
            db,
            user,
            credit_cost=credit_cost,
            settings=cfg,
        )
        credits_reserved = True

        provider = get_ai_provider(cfg)
        is_mock = cfg.ai_provider == "stub"
        total_input_chars = sum(len(chunk.text) for chunk in chunks)
        total_output_chars = 0
        total_cost_usd = 0.0
        provider_name = "stub" if is_mock else cfg.ai_provider
        model_name = "techhub-stub-v1" if is_mock else cfg.ai_default_model

        if is_mock:
            # Run stub deterministically so development previews remain clearly labeled.
            stub_result: AIProviderResult = await provider.complete(
                system_prompt=build_consolidation_prompt(
                    summary_mode=summary_mode,
                    output_language=output_language,
                    page_count=extracted.page_count,
                    custom_instruction=cleaned_instruction,
                ),
                user_prompt=chunks[0].text[:1200],
            )
            provider_name = stub_result.provider
            model_name = stub_result.model_name
            total_cost_usd = stub_result.estimated_cost_usd
            title, overview, sections, takeaways, uncertainty = _build_mock_summary(
                file_name=safe_name,
                summary_mode=summary_mode,
                output_language=output_language,
                chunks=chunks,
                page_count=extracted.page_count,
                was_truncated=was_truncated,
            )
            total_output_chars = len(overview) + sum(len(s.body) for s in sections)
        else:
            # Real provider: chunk summarization -> consolidation if multiple chunks.
            if len(chunks) == 1:
                consolidation_input = chunks[0].text
            else:
                chunk_summaries: list[str] = []
                for chunk in chunks:
                    chunk_result = await provider.complete(
                        system_prompt=build_chunk_summary_prompt(
                            summary_mode=summary_mode,
                            output_language=output_language,
                            start_page=chunk.start_page,
                            end_page=chunk.end_page,
                            custom_instruction=cleaned_instruction,
                        ),
                        user_prompt=chunk.text,
                    )
                    total_cost_usd += float(chunk_result.estimated_cost_usd)
                    total_output_chars += len(chunk_result.output_text)
                    chunk_summaries.append(
                        f"[Pages {chunk.start_page}-{chunk.end_page}]\n{chunk_result.output_text}"
                    )
                consolidation_input = "\n\n".join(chunk_summaries)

            final_result = await provider.complete(
                system_prompt=build_consolidation_prompt(
                    summary_mode=summary_mode,
                    output_language=output_language,
                    page_count=extracted.page_count,
                    custom_instruction=cleaned_instruction,
                ),
                user_prompt=consolidation_input,
            )
            provider_name = final_result.provider
            model_name = final_result.model_name
            total_cost_usd += float(final_result.estimated_cost_usd)
            total_output_chars += len(final_result.output_text)

            title, overview, sections, takeaways, uncertainty = (
                _validate_structured_summary(
                    final_result.output_text,
                    fallback_title=Path(safe_name).stem or safe_name,
                    page_count=extracted.page_count,
                )
            )
            if was_truncated:
                trunc_note = (
                    f"Only the first {cfg.ai_pdf_summary_max_chunks} document chunk(s) "
                    "were summarized due to configured limits."
                )
                uncertainty = f"{uncertainty} {trunc_note}".strip() if uncertainty else trunc_note

        # Aggregate unique page references across sections.
        all_pages: set[int] = set()
        for section in sections:
            all_pages.update(section.page_references)
        if not all_pages:
            for chunk in chunks:
                all_pages.update(range(chunk.start_page, chunk.end_page + 1))

        warnings = list(extracted.warnings or [])
        if was_truncated:
            warnings.append(
                f"Document exceeded the {cfg.ai_pdf_summary_max_chunks}-chunk limit; "
                "trailing sections were omitted."
            )

        await record_ai_usage(
            db,
            user,
            task_type="pdf_summary",
            provider=provider_name,
            model_name=model_name,
            input_chars=total_input_chars,
            output_chars=total_output_chars,
            credits_charged=credit_cost,
            estimated_cost_usd=round(total_cost_usd, 6),
        )

        response = PdfSummaryResponse(
            job_id=job_id,
            status="completed",
            summary_mode=summary_mode,
            output_language=output_language,
            title=title,
            overview=overview,
            sections=sections,
            key_takeaways=takeaways,
            page_references=sorted(all_pages),
            uncertainty_notes=uncertainty,
            metadata=PdfDocumentMetadataOut(
                file_name=safe_name,
                file_size_bytes=len(pdf_bytes),
                page_count=extracted.page_count,
                extracted_chars=extracted.total_chars,
                chunks_processed=len(chunks),
                is_scanned_likely=extracted.is_scanned_likely,
                ocr_used=extracted.ocr_used,
                was_truncated=was_truncated,
                warnings=warnings,
            ),
            usage=PdfSummaryUsageOut(
                provider=provider_name,
                model_name=model_name,
                is_mock=is_mock,
                prompt_version=PDF_SUMMARY_PROMPT_VERSION,
                input_chars=total_input_chars,
                output_chars=total_output_chars,
                estimated_cost_usd=round(total_cost_usd, 6),
                credits_charged=credit_cost,
                credits_remaining=credits_remaining,
            ),
            created_at=created_at,
        )

        document_job_store.put(
            owner_user_id=user.id,
            job=DocumentJobOut(
                job_id=job_id,
                tool_id=PDF_SUMMARY_TOOL_ID,
                status="completed",
                created_at=created_at,
                completed_at=datetime.now(UTC),
                result=response,
            ),
        )
        return response
    except Exception as exc:
        if credits_reserved:
            await refund_ai_credits(db, user, credit_cost=credit_cost)
        error_code = exc.code if isinstance(exc, AppError) else "SUMMARY_FAILED"
        error_message = (
            exc.message
            if isinstance(exc, AppError)
            else "PDF summarization failed unexpectedly."
        )
        document_job_store.put(
            owner_user_id=user.id,
            job=DocumentJobOut(
                job_id=job_id,
                tool_id=PDF_SUMMARY_TOOL_ID,
                status="failed",
                created_at=created_at,
                completed_at=datetime.now(UTC),
                error_code=error_code,
                error_message=error_message,
            ),
        )
        raise
    finally:
        # Always remove temporary PDF file, including error/cancellation paths.
        cleanup_temp_file(temp_path)
