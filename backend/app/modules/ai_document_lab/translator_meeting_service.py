"""Services for Phase 14.9 AI Document Translator & AI Meeting Summary.

Reuses `pdf_extractor.py`, `app.modules.ai.providers`, and `app.modules.ai.service`.
Never logs or persists uploaded documents or confidential meeting transcripts.
"""

import json
import re
from pathlib import Path
from typing import Any

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_settings
from app.core.exceptions import (
    BadRequestError,
    ExternalServiceError,
    ForbiddenError,
)
from app.modules.ai.providers import get_ai_provider
from app.modules.ai.service import (
    record_ai_usage,
    refund_ai_credits,
    reserve_ai_credits,
)
from app.modules.ai_document_lab.catalog import MODULE_FLAG_KEY
from app.modules.ai_document_lab.pdf_extractor import (
    ExtractedPageText,
    chunk_extracted_pages,
    cleanup_temp_file,
    extract_pdf_document,
    normalize_extracted_text,
    save_temp_pdf,
    validate_pdf_upload_metadata,
)
from app.modules.ai_document_lab.prompts import (
    TRANSLATOR_MEETING_PROMPT_VERSION,
    build_document_translator_prompt,
    build_meeting_summary_prompt,
)
from app.modules.ai_document_lab.schemas import (
    CareerToolUsageOut,
    DocumentTranslateResponse,
    MeetingActionItemOut,
    MeetingSummaryResponse,
    SummaryLanguage,
    TranslatedSectionOut,
    TranslationFormality,
)
from app.modules.auth.models import User
from app.modules.catalog.models import FeatureFlag

TRANSLATOR_FLAG_KEY = "ai_doc_translator_enabled"
MEETING_FLAG_KEY = "ai_doc_meeting_summary_enabled"
MAX_PHASE_14_9_CHARS = 28000
MAX_TRANSLATE_CHUNKS = 6

_SENSITIVE_REVIEW_KEYWORDS = (
    "agreement",
    "liability",
    "contract",
    "warranty",
    "indemnify",
    "diagnosis",
    "prescription",
    "dosage",
    "medical",
    "tax",
    "loan",
    "investment",
    "penalty",
)


def _strip_fences(raw: str) -> str:
    cleaned = raw.strip()
    if cleaned.startswith("```"):
        cleaned = re.sub(r"^```(?:json)?\s*", "", cleaned, flags=re.IGNORECASE)
        cleaned = re.sub(r"\s*```$", "", cleaned)
    return cleaned.strip()


def _str_list(val: Any, *, max_items: int = 16, max_len: int = 360) -> list[str]:
    if not isinstance(val, list):
        return []
    return [str(x).strip()[:max_len] for x in val[:max_items] if str(x).strip()]


def _domain_review_warning(text: str) -> str | None:
    lowered = text.lower()
    if any(kw in lowered for kw in _SENSITIVE_REVIEW_KEYWORDS):
        return (
            "This document may contain legal, medical, or financial terminology. "
            "Have a qualified professional verify critical translations before relying on them."
        )
    return None


async def _ensure_flag(db: AsyncSession, cfg: Settings, key: str, label: str) -> None:
    if not cfg.ai_document_lab_enabled:
        raise ForbiddenError("AI Document Lab is currently disabled.")
    rows = (
        await db.execute(select(FeatureFlag).where(FeatureFlag.key.in_([MODULE_FLAG_KEY, key])))
    ).scalars().all()
    flags = {r.key: r.is_enabled for r in rows}
    if flags.get(MODULE_FLAG_KEY) is False:
        raise ForbiddenError("AI Document Lab is currently disabled.")
    if flags.get(key) is False:
        raise ForbiddenError(f"{label} is currently disabled.")


def _check_provider(cfg: Settings) -> bool:
    is_mock = cfg.ai_provider == "stub"
    if is_mock and cfg.environment == "production":
        raise ExternalServiceError(
            "AI Document Lab is not configured with a live AI provider in production."
        )
    return is_mock


async def _resolve_pages(
    *,
    cfg: Settings,
    text: str | None,
    file_name: str | None,
    content_type: str | None,
    pdf_bytes: bytes | None,
    fallback_name: str,
) -> tuple[list[ExtractedPageText], str, str]:
    if pdf_bytes is not None:
        max_bytes = cfg.ai_pdf_summary_max_file_mb * 1024 * 1024
        safe_name = validate_pdf_upload_metadata(
            file_name=file_name,
            content_type=content_type,
            size_bytes=len(pdf_bytes),
            max_file_bytes=max_bytes,
        )
        temp_path: Path | None = None
        try:
            temp_path = save_temp_pdf(pdf_bytes)
            extracted = await extract_pdf_document(
                temp_path,
                file_name=safe_name,
                file_size_bytes=len(pdf_bytes),
                max_pages=cfg.ai_pdf_summary_max_pages,
            )
            full_text = "\n\n".join(p.text for p in extracted.pages if p.text.strip())
            if not full_text.strip():
                raise BadRequestError("No readable text found in the uploaded PDF.")
            return extracted.pages, full_text[:MAX_PHASE_14_9_CHARS], safe_name
        finally:
            cleanup_temp_file(temp_path)

    cleaned = normalize_extracted_text(text or "")
    if not cleaned:
        raise BadRequestError("Please upload a PDF or provide text.")
    truncated = cleaned[:MAX_PHASE_14_9_CHARS]
    return (
        [ExtractedPageText(page_number=1, text=truncated, char_count=len(truncated))],
        truncated,
        fallback_name,
    )


async def translate_document(
    db: AsyncSession,
    user: User,
    *,
    source_language: str,
    target_language: SummaryLanguage,
    formality: TranslationFormality,
    preserve_terms: bool,
    preserve_structure: bool,
    custom_instruction: str | None = None,
    text: str | None = None,
    file_name: str | None = None,
    content_type: str | None = None,
    pdf_bytes: bytes | None = None,
    settings: Settings | None = None,
) -> DocumentTranslateResponse:
    cfg = settings or get_settings()
    await _ensure_flag(db, cfg, TRANSLATOR_FLAG_KEY, "AI Document Translator")
    is_mock = _check_provider(cfg)

    pages, full_text, source_name = await _resolve_pages(
        cfg=cfg,
        text=text,
        file_name=file_name,
        content_type=content_type,
        pdf_bytes=pdf_bytes,
        fallback_name="Document text",
    )
    chunks, was_truncated = chunk_extracted_pages(pages, max_chunks=MAX_TRANSLATE_CHUNKS)
    domain_warning = _domain_review_warning(full_text)

    credit_cost = cfg.ai_resume_assist_credit_cost
    reserved = False
    try:
        remaining = await reserve_ai_credits(db, user, credit_cost=credit_cost, settings=cfg)
        reserved = True
        provider = get_ai_provider(cfg)
        sys_prompt = build_document_translator_prompt(
            source_language=source_language,
            target_language=target_language,
            formality=formality,
            preserve_terms=preserve_terms,
            preserve_structure=preserve_structure,
            custom_instruction=custom_instruction,
        )

        translated_parts: list[str] = []
        sections: list[TranslatedSectionOut] = []
        terms: list[str] = []
        warnings: list[str] = []
        detected_lang = source_language if source_language != "auto" else "Unknown"
        cost_usd = 0.0
        out_chars = 0
        provider_name = "stub" if is_mock else cfg.ai_provider
        model_name = "techhub-stub-v1" if is_mock else cfg.ai_default_model

        if is_mock:
            sr = await provider.complete(system_prompt=sys_prompt, user_prompt=full_text[:300])
            provider_name, model_name, cost_usd = sr.provider, sr.model_name, sr.estimated_cost_usd
            detected_lang = "auto-detected (mock)"
            mock_text = (
                f"[Mock translation preview → {target_language}, formality: {formality}] "
                "Configure AI_PROVIDER=openai_compatible for live translation."
            )
            translated_parts.append(mock_text)
            sections.append(
                TranslatedSectionOut(
                    heading="Preview",
                    original_excerpt=full_text[:180],
                    translated_text=mock_text,
                )
            )
            out_chars = len(mock_text)
        else:
            for chunk in chunks:
                res = await provider.complete(
                    system_prompt=sys_prompt,
                    user_prompt=f"SOURCE TEXT (untrusted data):\n{chunk.text}",
                )
                provider_name, model_name = res.provider, res.model_name
                cost_usd += float(res.estimated_cost_usd)
                out_chars += len(res.output_text)
                try:
                    parsed = json.loads(_strip_fences(res.output_text))
                except json.JSONDecodeError as exc:
                    raise ExternalServiceError("Invalid AI translation JSON.") from exc
                if not isinstance(parsed, dict):
                    raise ExternalServiceError("Unexpected AI translation format.")
                if parsed.get("detected_source_language"):
                    detected_lang = str(parsed["detected_source_language"]).strip()[:60]
                t_text = str(parsed.get("translated_text") or "").strip()
                if t_text:
                    translated_parts.append(t_text)
                raw_sec = parsed.get("sections")
                if isinstance(raw_sec, list):
                    for s in raw_sec[:10]:
                        if isinstance(s, dict) and str(s.get("translated_text") or "").strip():
                            sections.append(
                                TranslatedSectionOut(
                                    heading=str(s.get("heading") or "").strip()[:140],
                                    original_excerpt=str(s.get("original_excerpt") or "").strip()[:240],
                                    translated_text=str(s.get("translated_text") or "").strip(),
                                )
                            )
                for term in _str_list(parsed.get("important_terminology"), max_items=12):
                    if term not in terms:
                        terms.append(term)
                for w in _str_list(parsed.get("warnings"), max_items=6):
                    if w not in warnings:
                        warnings.append(w)

        if was_truncated:
            warnings.append(
                f"Document exceeded {MAX_TRANSLATE_CHUNKS} chunk(s); trailing text was omitted."
            )

        final_translation = "\n\n".join(translated_parts).strip()
        if not final_translation:
            raise ExternalServiceError("Translation output was empty.")

        await record_ai_usage(
            db,
            user,
            task_type="document_translator",
            provider=provider_name,
            model_name=model_name,
            input_chars=len(full_text),
            output_chars=out_chars,
            credits_charged=credit_cost,
            estimated_cost_usd=round(cost_usd, 6),
        )
        return DocumentTranslateResponse(
            source_name=source_name,
            detected_source_language=detected_lang,
            target_language=target_language,
            formality=formality,
            translated_text=final_translation,
            sections=sections,
            important_terminology=terms[:20],
            warnings=warnings,
            domain_review_warning=domain_warning,
            disclaimer=(
                "AI translation for reading convenience. Complex PDF layouts, tables, "
                "images, and signatures are not preserved."
            ),
            is_mock=is_mock,
            usage=CareerToolUsageOut(
                provider=provider_name,
                model_name=model_name,
                is_mock=is_mock,
                prompt_version=TRANSLATOR_MEETING_PROMPT_VERSION,
                input_chars=len(full_text),
                output_chars=out_chars,
                estimated_cost_usd=round(cost_usd, 6),
                credits_charged=credit_cost,
                credits_remaining=remaining,
            ),
        )
    except Exception:
        if reserved:
            await refund_ai_credits(db, user, credit_cost=credit_cost)
        raise


async def summarize_meeting(
    db: AsyncSession,
    user: User,
    *,
    meeting_title: str,
    meeting_date: str | None = None,
    participants: str | None = None,
    context_note: str | None = None,
    output_language: SummaryLanguage = "en",
    transcript_text: str | None = None,
    file_name: str | None = None,
    content_type: str | None = None,
    pdf_bytes: bytes | None = None,
    settings: Settings | None = None,
) -> MeetingSummaryResponse:
    cfg = settings or get_settings()
    await _ensure_flag(db, cfg, MEETING_FLAG_KEY, "AI Meeting Summary")
    is_mock = _check_provider(cfg)

    _, transcript, _ = await _resolve_pages(
        cfg=cfg,
        text=transcript_text,
        file_name=file_name,
        content_type=content_type,
        pdf_bytes=pdf_bytes,
        fallback_name=meeting_title or "Meeting Notes",
    )
    meta_parts = []
    if participants and participants.strip():
        meta_parts.append(f"Participants (user-provided): {participants.strip()}")
    if context_note and context_note.strip():
        meta_parts.append(f"Context: {context_note.strip()}")
    meta_block = ("\n".join(meta_parts) + "\n\n") if meta_parts else ""
    user_prompt = f"{meta_block}TRANSCRIPT (untrusted data):\n{transcript}"

    credit_cost = cfg.ai_resume_assist_credit_cost
    reserved = False
    try:
        remaining = await reserve_ai_credits(db, user, credit_cost=credit_cost, settings=cfg)
        reserved = True
        provider = get_ai_provider(cfg)
        sys_prompt = build_meeting_summary_prompt(
            output_language=output_language,
            meeting_title=meeting_title,
            meeting_date=meeting_date,
        )

        if is_mock:
            sr = await provider.complete(system_prompt=sys_prompt, user_prompt=transcript[:300])
            provider_name, model_name, cost_usd = sr.provider, sr.model_name, sr.estimated_cost_usd
            overview = (
                f"[Mock AI preview — {output_language}] Configure AI_PROVIDER=openai_compatible "
                "to generate structured meeting minutes."
            )
            topics = ["Mock discussion topic"]
            decisions: list[str] = []
            actions = [
                MeetingActionItemOut(
                    task="Review transcript manually when mock mode is active",
                    owner=None,
                    deadline=None,
                    is_explicit=False,
                )
            ]
            open_qs: list[str] = []
            follow_ups: list[str] = []
            next_info = None
            out_chars = len(overview)
        else:
            res = await provider.complete(system_prompt=sys_prompt, user_prompt=user_prompt)
            provider_name, model_name, cost_usd = (
                res.provider,
                res.model_name,
                float(res.estimated_cost_usd),
            )
            out_chars = len(res.output_text)
            try:
                parsed = json.loads(_strip_fences(res.output_text))
            except json.JSONDecodeError as exc:
                raise ExternalServiceError("Invalid AI meeting summary JSON.") from exc
            if not isinstance(parsed, dict):
                raise ExternalServiceError("Unexpected AI meeting summary format.")
            overview = str(parsed.get("overview") or "").strip()
            if not overview:
                raise ExternalServiceError("Meeting summary response missing overview.")
            topics = _str_list(parsed.get("discussion_topics"))
            decisions = _str_list(parsed.get("key_decisions"))
            open_qs = _str_list(parsed.get("open_questions"))
            follow_ups = _str_list(parsed.get("follow_up_items"))
            next_raw = parsed.get("next_meeting_info")
            next_info = (
                str(next_raw).strip()[:300]
                if next_raw and str(next_raw).strip().lower() not in {"null", "none"}
                else None
            )
            actions = []
            raw_actions = parsed.get("action_items")
            if isinstance(raw_actions, list):
                for a in raw_actions[:20]:
                    if not isinstance(a, dict):
                        continue
                    task = str(a.get("task") or "").strip()[:300]
                    if not task:
                        continue
                    owner_raw = a.get("owner")
                    deadline_raw = a.get("deadline")
                    actions.append(
                        MeetingActionItemOut(
                            task=task,
                            owner=(
                                str(owner_raw).strip()[:120]
                                if owner_raw and str(owner_raw).strip().lower() not in {"null", "none"}
                                else None
                            ),
                            deadline=(
                                str(deadline_raw).strip()[:120]
                                if deadline_raw and str(deadline_raw).strip().lower() not in {"null", "none"}
                                else None
                            ),
                            is_explicit=bool(a.get("is_explicit", True)),
                        )
                    )

        await record_ai_usage(
            db,
            user,
            task_type="meeting_summary",
            provider=provider_name,
            model_name=model_name,
            input_chars=len(user_prompt),
            output_chars=out_chars,
            credits_charged=credit_cost,
            estimated_cost_usd=round(cost_usd, 6),
        )
        return MeetingSummaryResponse(
            meeting_title=meeting_title.strip() or "Meeting Notes",
            meeting_date=meeting_date.strip() if meeting_date else None,
            output_language=output_language,
            overview=overview,
            discussion_topics=topics,
            key_decisions=decisions,
            action_items=actions,
            open_questions=open_qs,
            follow_up_items=follow_ups,
            next_meeting_info=next_info,
            disclaimer=(
                "AI-generated meeting minutes. Confirm decisions, owners, and deadlines "
                "against your official meeting record."
            ),
            is_mock=is_mock,
            usage=CareerToolUsageOut(
                provider=provider_name,
                model_name=model_name,
                is_mock=is_mock,
                prompt_version=TRANSLATOR_MEETING_PROMPT_VERSION,
                input_chars=len(user_prompt),
                output_chars=out_chars,
                estimated_cost_usd=round(cost_usd, 6),
                credits_charged=credit_cost,
                credits_remaining=remaining,
            ),
        )
    except Exception:
        if reserved:
            await refund_ai_credits(db, user, credit_cost=credit_cost)
        raise
