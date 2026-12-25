"""Orchestration service for Phase 14.4 Important Point Extractor.

Reuses:
- Phase 14.2 PDF extraction & chunking (`pdf_extractor.py`)
- Phase 14.3 user-scoped extracted session chunks (`document_chat_store`)
- Existing atomic AI credit reservation/refund/audit helpers (`app.modules.ai.service`)
- Shared bounded job metadata store (`document_job_store`)

Guarantees:
- Temporary PDF files are deleted immediately in `finally`.
- Never logs document content or extracted personal information.
- Refuses silent mock answers when `environment == "production"` and `ai_provider == "stub"`.
- Returns empty categories honestly when a requested mode has no supported items.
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
    NotFoundError,
)
from app.modules.ai.providers import AIProviderResult, get_ai_provider
from app.modules.ai.service import (
    record_ai_usage,
    refund_ai_credits,
    reserve_ai_credits,
)
from app.modules.ai_document_lab.catalog import MODULE_FLAG_KEY
from app.modules.ai_document_lab.chat_pdf_service import document_chat_store
from app.modules.ai_document_lab.jobs import document_job_store
from app.modules.ai_document_lab.pdf_extractor import (
    DocumentChunk,
    ExtractedPageText,
    chunk_extracted_pages,
    cleanup_temp_file,
    extract_pdf_document,
    normalize_extracted_text,
    save_temp_pdf,
    validate_pdf_upload_metadata,
)
from app.modules.ai_document_lab.prompts import (
    EXTRACT_POINTS_PROMPT_VERSION,
    build_extract_points_prompt,
)
from app.modules.ai_document_lab.schemas import (
    DocumentJobOut,
    ExtractedCategoryOut,
    ExtractedItemOut,
    ExtractionConfidence,
    ExtractionInputType,
    ExtractionMode,
    ExtractionSourceRefOut,
    ExtractPointsResponse,
    ExtractPointsSourceInfoOut,
    ExtractPointsUsageOut,
    SummaryLanguage,
)
from app.modules.auth.models import User
from app.modules.catalog.models import FeatureFlag

KEY_POINTS_TOOL_ID = "ai-doc-key-points"
KEY_POINTS_FLAG_KEY = "ai_doc_key_points_enabled"
MAX_CUSTOM_INSTRUCTION_CHARS = 400
MAX_ITEMS_PER_CATEGORY = 20
MAX_EXCERPT_CHARS = 180

_VALID_MODES: tuple[ExtractionMode, ...] = (
    "key_points",
    "facts_and_figures",
    "dates_and_deadlines",
    "action_items",
    "names_and_entities",
    "decisions_and_conclusions",
    "risks_and_concerns",
    "custom",
)
_VALID_MODE_SET = frozenset(_VALID_MODES)

_MODE_TITLES: dict[ExtractionMode, str] = {
    "key_points": "Key points",
    "facts_and_figures": "Important facts & figures",
    "dates_and_deadlines": "Dates & deadlines",
    "action_items": "Action items",
    "names_and_entities": "Names & entities",
    "decisions_and_conclusions": "Decisions & conclusions",
    "risks_and_concerns": "Risks & concerns",
    "custom": "Custom extraction",
}


def parse_extraction_modes(raw_modes: str) -> list[ExtractionMode]:
    """Parse JSON array or comma-separated modes into a unique validated list."""
    raw = (raw_modes or "").strip()
    if not raw:
        raise BadRequestError("Select at least one extraction mode.")

    candidates: list[str]
    if raw.startswith("["):
        try:
            decoded = json.loads(raw)
        except json.JSONDecodeError as exc:
            raise BadRequestError("Invalid extraction modes JSON payload.") from exc
        if not isinstance(decoded, list):
            raise BadRequestError("Extraction modes must be a list.")
        candidates = [str(item).strip() for item in decoded]
    else:
        candidates = [part.strip() for part in raw.split(",") if part.strip()]

    modes: list[ExtractionMode] = []
    seen: set[str] = set()
    for candidate in candidates:
        if candidate not in _VALID_MODE_SET:
            raise BadRequestError(f"Unsupported extraction mode: {candidate}")
        if candidate not in seen:
            seen.add(candidate)
            modes.append(candidate)  # type: ignore[arg-type]

    if not modes:
        raise BadRequestError("Select at least one extraction mode.")
    return modes


def _strip_json_fences(raw_text: str) -> str:
    cleaned = raw_text.strip()
    if cleaned.startswith("```"):
        cleaned = re.sub(r"^```(?:json)?\s*", "", cleaned, flags=re.IGNORECASE)
        cleaned = re.sub(r"\s*```$", "", cleaned)
    return cleaned.strip()


def _normalize_fingerprint(text: str) -> str:
    lowered = text.lower()
    lowered = re.sub(r"[^\w\s]", " ", lowered, flags=re.UNICODE)
    return re.sub(r"\s+", " ", lowered).strip()


def _sanitize_page_refs(raw_refs: Any, *, max_page: int, has_pages: bool) -> list[int]:
    if not has_pages or not isinstance(raw_refs, list):
        return []
    valid: list[int] = []
    seen: set[int] = set()
    for item in raw_refs:
        if isinstance(item, int) and 1 <= item <= max_page and item not in seen:
            seen.add(item)
            valid.append(item)
    return sorted(valid)


def _sanitize_confidence(raw_value: Any) -> ExtractionConfidence:
    if isinstance(raw_value, str):
        lowered = raw_value.strip().lower()
        if lowered in {"explicit", "inferred", "uncertain"}:
            return lowered  # type: ignore[return-value]
    return "explicit"


def _parse_and_merge_categories(
    raw_responses: list[str],
    *,
    requested_modes: list[ExtractionMode],
    max_page: int,
    has_pages: bool,
) -> tuple[list[ExtractedCategoryOut], int, str | None]:
    """Validate strict JSON from provider(s), merge across chunks, and deduplicate."""
    grouped_items: dict[ExtractionMode, list[ExtractedItemOut]] = {
        mode: [] for mode in requested_modes
    }
    grouped_notes: dict[ExtractionMode, list[str]] = {
        mode: [] for mode in requested_modes
    }
    seen_per_mode: dict[ExtractionMode, set[str]] = {
        mode: set() for mode in requested_modes
    }
    uncertainty_parts: list[str] = []
    duplicates_removed = 0

    for raw_text in raw_responses:
        cleaned = _strip_json_fences(raw_text)
        try:
            parsed = json.loads(cleaned)
        except json.JSONDecodeError as exc:
            raise ExternalServiceError(
                "The AI model returned an invalid extraction structure. Please try again."
            ) from exc

        if not isinstance(parsed, dict):
            raise ExternalServiceError("Unexpected AI extraction response format.")

        raw_categories = parsed.get("categories")
        if not isinstance(raw_categories, list):
            raise ExternalServiceError(
                "AI extraction response was missing the `categories` list."
            )

        for raw_cat in raw_categories:
            if not isinstance(raw_cat, dict):
                continue
            mode_key = str(raw_cat.get("mode") or "").strip()
            if mode_key not in grouped_items:
                continue
            mode: ExtractionMode = mode_key  # type: ignore[assignment]

            raw_note = raw_cat.get("notes")
            if raw_note and str(raw_note).strip().lower() not in {"null", "none", "n/a"}:
                note_text = str(raw_note).strip()[:300]
                if note_text not in grouped_notes[mode]:
                    grouped_notes[mode].append(note_text)

            raw_items = raw_cat.get("items")
            if not isinstance(raw_items, list):
                continue

            for entry in raw_items:
                if not isinstance(entry, dict):
                    continue
                if len(grouped_items[mode]) >= MAX_ITEMS_PER_CATEGORY:
                    break
                text = str(entry.get("text") or "").strip()[:500]
                if not text:
                    continue

                fingerprint = _normalize_fingerprint(text)
                if not fingerprint:
                    continue
                if fingerprint in seen_per_mode[mode]:
                    duplicates_removed += 1
                    continue
                seen_per_mode[mode].add(fingerprint)

                source_pages = _sanitize_page_refs(
                    entry.get("source_pages"),
                    max_page=max_page,
                    has_pages=has_pages,
                )
                excerpt_raw = entry.get("excerpt")
                excerpt = (
                    str(excerpt_raw).strip()[:MAX_EXCERPT_CHARS]
                    if excerpt_raw and str(excerpt_raw).strip().lower() not in {"null", "none"}
                    else None
                )
                source_ref = None
                if source_pages or excerpt:
                    label = (
                        f"Page {source_pages[0]}"
                        if len(source_pages) == 1
                        else (
                            f"Pages {source_pages[0]}-{source_pages[-1]}"
                            if source_pages
                            else "Pasted text"
                        )
                    )
                    source_ref = ExtractionSourceRefOut(
                        label=label,
                        page_numbers=source_pages,
                        excerpt=excerpt,
                    )

                label_val = _clean_optional_str(entry.get("label"), 80)
                date_val = _clean_optional_str(entry.get("date_value"), 120)
                owner_val = _clean_optional_str(entry.get("owner"), 120)

                grouped_items[mode].append(
                    ExtractedItemOut(
                        item_id=str(uuid.uuid4()),
                        text=text,
                        label=label_val,
                        date_value=date_val,
                        owner=owner_val,
                        is_inferred=bool(entry.get("is_inferred", False)),
                        confidence=_sanitize_confidence(entry.get("confidence")),
                        source_pages=source_pages,
                        source_ref=source_ref,
                    )
                )

        raw_unc = parsed.get("uncertainty_notes")
        if raw_unc and str(raw_unc).strip().lower() not in {"null", "none", "n/a"}:
            unc_text = str(raw_unc).strip()[:400]
            if unc_text not in uncertainty_parts:
                uncertainty_parts.append(unc_text)

    categories = [
        ExtractedCategoryOut(
            mode=mode,
            title=_MODE_TITLES[mode],
            items=grouped_items[mode],
            is_empty=len(grouped_items[mode]) == 0,
            notes=" ".join(grouped_notes[mode]) if grouped_notes[mode] else None,
        )
        for mode in requested_modes
    ]
    uncertainty = " ".join(uncertainty_parts) if uncertainty_parts else None
    return categories, duplicates_removed, uncertainty


def _clean_optional_str(value: Any, max_len: int) -> str | None:
    if value is None:
        return None
    text = str(value).strip()
    if not text or text.lower() in {"null", "none", "n/a"}:
        return None
    return text[:max_len]


def _build_mock_extraction(
    *,
    requested_modes: list[ExtractionMode],
    source_name: str,
    chunks: list[DocumentChunk],
    has_pages: bool,
    output_language: SummaryLanguage,
) -> tuple[list[ExtractedCategoryOut], str]:
    """Explicitly labeled dev-mode preview (never used in production)."""
    first_pages = [chunks[0].start_page] if has_pages and chunks else []
    categories: list[ExtractedCategoryOut] = []
    for mode in requested_modes:
        if mode == "key_points":
            items = [
                ExtractedItemOut(
                    item_id=str(uuid.uuid4()),
                    text=(
                        f"[Mock AI preview — {output_language}] Extracted structure from "
                        f"\"{source_name}\" ({len(chunks)} chunk(s)). Configure a live "
                        "AI_PROVIDER for real extraction."
                    ),
                    label="Mock Preview",
                    confidence="uncertain",
                    source_pages=first_pages,
                    source_ref=ExtractionSourceRefOut(
                        label=f"Page {first_pages[0]}" if first_pages else "Text input",
                        page_numbers=first_pages,
                    ),
                )
            ]
        else:
            items = []
        categories.append(
            ExtractedCategoryOut(
                mode=mode,
                title=_MODE_TITLES[mode],
                items=items,
                is_empty=len(items) == 0,
                notes=(
                    "Mock mode is active (AI_PROVIDER=stub). No live extraction was performed."
                    if not items
                    else None
                ),
            )
        )
    return (
        categories,
        "Development mock mode is active (AI_PROVIDER=stub). "
        "Items are preview placeholders and do not represent live AI extraction.",
    )


async def _ensure_extractor_enabled(db: AsyncSession, cfg: Settings) -> None:
    if not cfg.ai_document_lab_enabled:
        raise ForbiddenError("AI Document Lab is currently disabled.")

    rows = (
        await db.execute(
            select(FeatureFlag).where(
                FeatureFlag.key.in_([MODULE_FLAG_KEY, KEY_POINTS_FLAG_KEY])
            )
        )
    ).scalars().all()
    flags = {row.key: row.is_enabled for row in rows}

    if flags.get(MODULE_FLAG_KEY) is False:
        raise ForbiddenError("AI Document Lab is currently disabled.")
    if flags.get(KEY_POINTS_FLAG_KEY) is False:
        raise ForbiddenError("Important Point Extractor is currently disabled.")


async def extract_important_points(
    db: AsyncSession,
    user: User,
    *,
    input_type: ExtractionInputType,
    raw_modes: str,
    output_language: SummaryLanguage,
    custom_instruction: str | None = None,
    pasted_text: str | None = None,
    session_id: str | None = None,
    file_name: str | None = None,
    content_type: str | None = None,
    pdf_bytes: bytes | None = None,
    settings: Settings | None = None,
) -> ExtractPointsResponse:
    """Extract structured, deduplicated points from PDF, pasted text, or active session."""
    cfg = settings or get_settings()
    await _ensure_extractor_enabled(db, cfg)

    is_mock = cfg.ai_provider == "stub"
    if is_mock and cfg.environment == "production":
        raise ExternalServiceError(
            "Important Point Extractor is not configured with a live AI provider in production."
        )

    modes = parse_extraction_modes(raw_modes)
    cleaned_instruction = (custom_instruction or "").strip() or None
    if cleaned_instruction and len(cleaned_instruction) > MAX_CUSTOM_INSTRUCTION_CHARS:
        raise BadRequestError(
            f"Custom instruction must be {MAX_CUSTOM_INSTRUCTION_CHARS} characters or fewer."
        )
    if "custom" in modes and not cleaned_instruction:
        raise BadRequestError(
            "Provide a custom extraction instruction when the `custom` mode is selected."
        )

    job_id = str(uuid.uuid4())
    created_at = datetime.now(UTC)
    temp_path: Path | None = None
    credits_reserved = False
    credit_cost = cfg.ai_extract_points_credit_cost

    try:
        chunks: list[DocumentChunk] = []
        was_truncated = False
        has_pages = False
        page_count = 0
        extracted_chars = 0
        source_name = "Pasted text"
        file_size_bytes: int | None = None
        is_scanned_likely = False
        ocr_used = False
        warnings: list[str] = []

        if input_type == "pdf":
            if pdf_bytes is None:
                raise BadRequestError("Please attach a PDF file for PDF extraction.")
            max_file_bytes = cfg.ai_pdf_summary_max_file_mb * 1024 * 1024
            safe_name = validate_pdf_upload_metadata(
                file_name=file_name,
                content_type=content_type,
                size_bytes=len(pdf_bytes),
                max_file_bytes=max_file_bytes,
            )
            temp_path = save_temp_pdf(pdf_bytes)
            extracted = await extract_pdf_document(
                temp_path,
                file_name=safe_name,
                file_size_bytes=len(pdf_bytes),
                max_pages=cfg.ai_pdf_summary_max_pages,
            )
            chunks, was_truncated = chunk_extracted_pages(
                extracted.pages,
                max_chunks=cfg.ai_extract_points_max_chunks,
            )
            has_pages = True
            page_count = extracted.page_count
            extracted_chars = extracted.total_chars
            source_name = safe_name
            file_size_bytes = len(pdf_bytes)
            is_scanned_likely = extracted.is_scanned_likely
            ocr_used = extracted.ocr_used
            warnings = list(extracted.warnings or [])
        elif input_type == "text":
            normalized = normalize_extracted_text(pasted_text or "")
            if not normalized:
                raise BadRequestError("Please enter or paste text to extract points from.")
            if len(normalized) > cfg.ai_extract_points_max_text_chars:
                raise BadRequestError(
                    f"Pasted text exceeds the maximum limit of "
                    f"{cfg.ai_extract_points_max_text_chars} characters."
                )
            pages = [
                ExtractedPageText(
                    page_number=1,
                    text=normalized,
                    char_count=len(normalized),
                )
            ]
            chunks, was_truncated = chunk_extracted_pages(
                pages,
                max_chunks=cfg.ai_extract_points_max_chunks,
            )
            has_pages = False
            page_count = 0
            extracted_chars = len(normalized)
            source_name = "Pasted text"
        elif input_type == "document_session":
            target_session_id = (session_id or "").strip()
            if not target_session_id:
                raise BadRequestError("A valid document session ID is required.")
            session = document_chat_store.get_for_user(
                session_id=target_session_id,
                owner_user_id=user.id,
                max_sessions=cfg.ai_chat_pdf_max_sessions,
            )
            if session is None:
                raise NotFoundError(
                    "The selected document session was not found or has expired."
                )
            chunks = session.chunks[: cfg.ai_extract_points_max_chunks]
            was_truncated = len(session.chunks) > cfg.ai_extract_points_max_chunks
            has_pages = True
            page_count = session.metadata.page_count
            extracted_chars = session.metadata.extracted_chars
            source_name = session.metadata.file_name
            file_size_bytes = session.metadata.file_size_bytes
            is_scanned_likely = session.metadata.is_scanned_likely
            ocr_used = session.metadata.ocr_used
            warnings = list(session.metadata.warnings)
        else:
            raise BadRequestError(f"Unsupported input type: {input_type}")

        if not chunks:
            raise AppError(
                "No readable text chunks could be prepared for extraction.",
                status_code=422,
                code="EXTRACT_NO_TEXT",
            )

        if was_truncated:
            warnings.append(
                f"Input exceeded the {cfg.ai_extract_points_max_chunks}-chunk limit; "
                "trailing content was omitted."
            )

        credits_remaining = await reserve_ai_credits(
            db,
            user,
            credit_cost=credit_cost,
            settings=cfg,
        )
        credits_reserved = True

        provider = get_ai_provider(cfg)
        total_input_chars = sum(len(c.text) for c in chunks)
        total_output_chars = 0
        total_cost_usd = 0.0
        provider_name = "stub" if is_mock else cfg.ai_provider
        model_name = "techhub-stub-v1" if is_mock else cfg.ai_default_model
        duplicates_removed = 0

        if is_mock:
            stub_result: AIProviderResult = await provider.complete(
                system_prompt=build_extract_points_prompt(
                    modes=list(modes),
                    output_language=output_language,
                    has_pages=has_pages,
                    custom_instruction=cleaned_instruction,
                ),
                user_prompt=chunks[0].text[:800],
            )
            provider_name = stub_result.provider
            model_name = stub_result.model_name
            total_cost_usd = stub_result.estimated_cost_usd
            categories, uncertainty = _build_mock_extraction(
                requested_modes=modes,
                source_name=source_name,
                chunks=chunks,
                has_pages=has_pages,
                output_language=output_language,
            )
            total_output_chars = sum(
                len(item.text) for cat in categories for item in cat.items
            )
        else:
            system_prompt = build_extract_points_prompt(
                modes=list(modes),
                output_language=output_language,
                has_pages=has_pages,
                custom_instruction=cleaned_instruction,
            )
            raw_responses: list[str] = []
            for chunk in chunks:
                result = await provider.complete(
                    system_prompt=system_prompt,
                    user_prompt=chunk.text,
                )
                provider_name = result.provider
                model_name = result.model_name
                total_cost_usd += float(result.estimated_cost_usd)
                total_output_chars += len(result.output_text)
                raw_responses.append(result.output_text)

            categories, duplicates_removed, uncertainty = _parse_and_merge_categories(
                raw_responses,
                requested_modes=modes,
                max_page=max(page_count, 1),
                has_pages=has_pages,
            )

        if was_truncated:
            trunc_note = (
                f"Only the first {cfg.ai_extract_points_max_chunks} chunk(s) were processed."
            )
            uncertainty = f"{uncertainty} {trunc_note}".strip() if uncertainty else trunc_note

        total_items = sum(len(cat.items) for cat in categories)

        await record_ai_usage(
            db,
            user,
            task_type="extract_points",
            provider=provider_name,
            model_name=model_name,
            input_chars=total_input_chars,
            output_chars=total_output_chars,
            credits_charged=credit_cost,
            estimated_cost_usd=round(total_cost_usd, 6),
        )

        response = ExtractPointsResponse(
            job_id=job_id,
            status="completed",
            output_language=output_language,
            selected_modes=modes,
            categories=categories,
            total_items=total_items,
            duplicates_removed=duplicates_removed,
            uncertainty_notes=uncertainty,
            source=ExtractPointsSourceInfoOut(
                input_type=input_type,
                source_name=source_name,
                file_size_bytes=file_size_bytes,
                page_count=page_count,
                extracted_chars=extracted_chars,
                chunks_processed=len(chunks),
                is_scanned_likely=is_scanned_likely,
                ocr_used=ocr_used,
                was_truncated=was_truncated,
                warnings=warnings,
            ),
            usage=ExtractPointsUsageOut(
                provider=provider_name,
                model_name=model_name,
                is_mock=is_mock,
                prompt_version=EXTRACT_POINTS_PROMPT_VERSION,
                input_chars=total_input_chars,
                output_chars=total_output_chars,
                estimated_cost_usd=round(total_cost_usd, 6),
                credits_charged=credit_cost,
                credits_remaining=credits_remaining,
            ),
            created_at=created_at,
        )

        # Reuse shared job store for status tracking (no raw input text persisted).
        document_job_store.put(
            owner_user_id=user.id,
            job=DocumentJobOut(
                job_id=job_id,
                tool_id=KEY_POINTS_TOOL_ID,
                status="completed",
                created_at=created_at,
                completed_at=datetime.now(UTC),
            ),
        )
        return response
    except Exception as exc:
        if credits_reserved:
            await refund_ai_credits(db, user, credit_cost=credit_cost)
        error_code = exc.code if isinstance(exc, AppError) else "EXTRACTION_FAILED"
        error_message = (
            exc.message
            if isinstance(exc, AppError)
            else "Important point extraction failed unexpectedly."
        )
        document_job_store.put(
            owner_user_id=user.id,
            job=DocumentJobOut(
                job_id=job_id,
                tool_id=KEY_POINTS_TOOL_ID,
                status="failed",
                created_at=created_at,
                completed_at=datetime.now(UTC),
                error_code=error_code,
                error_message=error_message,
            ),
        )
        raise
    finally:
        cleanup_temp_file(temp_path)
