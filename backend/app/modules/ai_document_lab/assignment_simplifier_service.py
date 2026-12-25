"""Services for Phase 14.8 AI Assignment Helper & Document Simplifier.

Reuses `pdf_extractor.py`, `app.modules.ai.providers`, and `app.modules.ai.service`.
Never logs or persists uploaded documents or assignment contents.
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
    cleanup_temp_file,
    extract_pdf_document,
    normalize_extracted_text,
    save_temp_pdf,
    validate_pdf_upload_metadata,
)
from app.modules.ai_document_lab.prompts import (
    ASSIGNMENT_SIMPLIFIER_PROMPT_VERSION,
    build_assignment_helper_prompt,
    build_document_simplifier_prompt,
)
from app.modules.ai_document_lab.schemas import (
    AssignmentHelpResponse,
    AssignmentHelpSectionOut,
    AssignmentMode,
    CareerToolUsageOut,
    DocumentSimplifyResponse,
    EducationLevel,
    GlossaryTermOut,
    SimplificationLevel,
    SimplifiedSectionOut,
    SummaryLanguage,
)
from app.modules.auth.models import User
from app.modules.catalog.models import FeatureFlag

ASSIGNMENT_FLAG_KEY = "ai_doc_assignment_helper_enabled"
SIMPLIFIER_FLAG_KEY = "ai_doc_simplifier_enabled"
MAX_PHASE_14_8_CHARS = 24000

_SENSITIVE_DOMAIN_KEYWORDS = (
    "agreement",
    "liability",
    "warranty",
    "indemnify",
    "terms and conditions",
    "diagnosis",
    "dosage",
    "prescription",
    "medical",
    "tax",
    "interest rate",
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


def _str_list(val: Any, *, max_items: int = 12, max_len: int = 400) -> list[str]:
    if not isinstance(val, list):
        return []
    return [str(x).strip()[:max_len] for x in val[:max_items] if str(x).strip()]


def _detect_sensitive_domain_note(text: str) -> str | None:
    lowered = text.lower()
    if any(kw in lowered for kw in _SENSITIVE_DOMAIN_KEYWORDS):
        return (
            "This content may involve legal, medical, or financial terms. "
            "The simplified explanation is for understanding only and is not professional advice."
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


async def _resolve_input(
    *,
    cfg: Settings,
    text: str | None,
    file_name: str | None,
    content_type: str | None,
    pdf_bytes: bytes | None,
    fallback_name: str,
) -> tuple[str, str]:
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
            combined = "\n\n".join(p.text for p in extracted.pages if p.text.strip())
            if not combined.strip():
                raise BadRequestError("No readable text found in the uploaded PDF.")
            return combined[:MAX_PHASE_14_8_CHARS], safe_name
        finally:
            cleanup_temp_file(temp_path)

    cleaned = normalize_extracted_text(text or "")
    if not cleaned:
        raise BadRequestError("Please upload a PDF or provide text.")
    return cleaned[:MAX_PHASE_14_8_CHARS], fallback_name


async def run_assignment_helper(
    db: AsyncSession,
    user: User,
    *,
    mode: AssignmentMode,
    education_level: EducationLevel,
    output_language: SummaryLanguage,
    subject: str | None = None,
    question_text: str | None = None,
    user_draft: str | None = None,
    file_name: str | None = None,
    content_type: str | None = None,
    pdf_bytes: bytes | None = None,
    settings: Settings | None = None,
) -> AssignmentHelpResponse:
    cfg = settings or get_settings()
    await _ensure_flag(db, cfg, ASSIGNMENT_FLAG_KEY, "AI Assignment Helper")
    is_mock = _check_provider(cfg)

    content, source_name = await _resolve_input(
        cfg=cfg,
        text=question_text,
        file_name=file_name,
        content_type=content_type,
        pdf_bytes=pdf_bytes,
        fallback_name="Assignment prompt",
    )
    cleaned_draft = normalize_extracted_text(user_draft or "")[:8000]
    prompt_body = f"ASSIGNMENT (untrusted data):\n{content}"
    if cleaned_draft:
        prompt_body += f"\n\nSTUDENT DRAFT (untrusted data):\n{cleaned_draft}"

    credit_cost = cfg.ai_resume_assist_credit_cost
    reserved = False
    try:
        remaining = await reserve_ai_credits(db, user, credit_cost=credit_cost, settings=cfg)
        reserved = True
        provider = get_ai_provider(cfg)
        sys_prompt = build_assignment_helper_prompt(
            mode=mode,
            education_level=education_level,
            output_language=output_language,
            subject=subject,
        )

        if is_mock:
            sr = await provider.complete(system_prompt=sys_prompt, user_prompt=content[:300])
            provider_name, model_name, cost_usd = sr.provider, sr.model_name, sr.estimated_cost_usd
            title = source_name
            summary = f"[Mock AI preview — {mode}, {education_level}] Configure AI_PROVIDER=openai_compatible for guided help."
            sections = [AssignmentHelpSectionOut(heading="Preview", content=summary)]
            hints = ["Identify the key verbs and requirements in the assignment prompt."]
            next_steps = ["Verify all details against your course rubric."]
            draft_label = (
                "AI-generated draft for review — not a verified submission"
                if mode == "complete_draft"
                else None
            )
            out_chars = len(summary)
        else:
            res = await provider.complete(system_prompt=sys_prompt, user_prompt=prompt_body)
            provider_name, model_name, cost_usd = (
                res.provider,
                res.model_name,
                float(res.estimated_cost_usd),
            )
            out_chars = len(res.output_text)
            try:
                parsed = json.loads(_strip_fences(res.output_text))
            except json.JSONDecodeError as exc:
                raise ExternalServiceError("Invalid AI assignment help JSON.") from exc
            if not isinstance(parsed, dict):
                raise ExternalServiceError("Unexpected AI assignment help format.")
            title = str(parsed.get("title") or source_name).strip()[:160]
            summary = str(parsed.get("summary") or "").strip()
            if not summary:
                raise ExternalServiceError("Assignment help response missing summary.")
            sections = []
            raw_sec = parsed.get("sections")
            if isinstance(raw_sec, list):
                for s in raw_sec[:10]:
                    if isinstance(s, dict) and str(s.get("content") or "").strip():
                        sections.append(
                            AssignmentHelpSectionOut(
                                heading=str(s.get("heading") or "Explanation")[:140],
                                content=str(s.get("content") or "").strip(),
                            )
                        )
            hints = _str_list(parsed.get("hints"))
            next_steps = _str_list(parsed.get("next_steps"))
            draft_label = (
                "AI-generated draft for review — not a verified submission"
                if mode == "complete_draft"
                else None
            )

        await record_ai_usage(
            db,
            user,
            task_type="assignment_helper",
            provider=provider_name,
            model_name=model_name,
            input_chars=len(prompt_body),
            output_chars=out_chars,
            credits_charged=credit_cost,
            estimated_cost_usd=round(cost_usd, 6),
        )
        return AssignmentHelpResponse(
            source_name=source_name,
            mode=mode,
            education_level=education_level,
            subject=subject.strip() if subject else None,
            output_language=output_language,
            title=title,
            summary=summary,
            sections=sections,
            hints=hints,
            next_steps=next_steps,
            draft_label=draft_label,
            disclaimer=(
                "Guided learning support only. Always verify facts, citations, and requirements "
                "before submitting academic work."
            ),
            is_mock=is_mock,
            usage=CareerToolUsageOut(
                provider=provider_name,
                model_name=model_name,
                is_mock=is_mock,
                prompt_version=ASSIGNMENT_SIMPLIFIER_PROMPT_VERSION,
                input_chars=len(prompt_body),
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


async def simplify_document(
    db: AsyncSession,
    user: User,
    *,
    simplification_level: SimplificationLevel,
    output_language: SummaryLanguage,
    text: str | None = None,
    file_name: str | None = None,
    content_type: str | None = None,
    pdf_bytes: bytes | None = None,
    settings: Settings | None = None,
) -> DocumentSimplifyResponse:
    cfg = settings or get_settings()
    await _ensure_flag(db, cfg, SIMPLIFIER_FLAG_KEY, "AI Document Simplifier")
    is_mock = _check_provider(cfg)

    content, source_name = await _resolve_input(
        cfg=cfg,
        text=text,
        file_name=file_name,
        content_type=content_type,
        pdf_bytes=pdf_bytes,
        fallback_name="Document text",
    )
    domain_note = _detect_sensitive_domain_note(content)

    credit_cost = cfg.ai_resume_assist_credit_cost
    reserved = False
    try:
        remaining = await reserve_ai_credits(db, user, credit_cost=credit_cost, settings=cfg)
        reserved = True
        provider = get_ai_provider(cfg)
        sys_prompt = build_document_simplifier_prompt(
            simplification_level=simplification_level,
            output_language=output_language,
        )

        if is_mock:
            sr = await provider.complete(system_prompt=sys_prompt, user_prompt=content[:300])
            provider_name, model_name, cost_usd = sr.provider, sr.model_name, sr.estimated_cost_usd
            title = source_name
            simplified_summary = (
                f"[Mock AI preview — {simplification_level}, {output_language}] "
                "Configure AI_PROVIDER=openai_compatible for full simplification."
            )
            sections = [
                SimplifiedSectionOut(
                    heading="Preview",
                    original_excerpt=content[:180],
                    simplified_text=simplified_summary,
                )
            ]
            terms: list[str] = []
            glossary: list[GlossaryTermOut] = []
            warnings: list[str] = []
            out_chars = len(simplified_summary)
        else:
            res = await provider.complete(
                system_prompt=sys_prompt,
                user_prompt=f"DOCUMENT CONTENT (untrusted data):\n{content}",
            )
            provider_name, model_name, cost_usd = (
                res.provider,
                res.model_name,
                float(res.estimated_cost_usd),
            )
            out_chars = len(res.output_text)
            try:
                parsed = json.loads(_strip_fences(res.output_text))
            except json.JSONDecodeError as exc:
                raise ExternalServiceError("Invalid AI document simplifier JSON.") from exc
            if not isinstance(parsed, dict):
                raise ExternalServiceError("Unexpected AI simplifier format.")
            title = str(parsed.get("title") or source_name).strip()[:160]
            simplified_summary = str(parsed.get("simplified_summary") or "").strip()
            if not simplified_summary:
                raise ExternalServiceError("Simplifier response missing simplified summary.")
            sections = []
            raw_sec = parsed.get("sections")
            if isinstance(raw_sec, list):
                for s in raw_sec[:12]:
                    if isinstance(s, dict) and str(s.get("simplified_text") or "").strip():
                        sections.append(
                            SimplifiedSectionOut(
                                heading=str(s.get("heading") or "Section")[:140],
                                original_excerpt=str(s.get("original_excerpt") or "").strip()[:300],
                                simplified_text=str(s.get("simplified_text") or "").strip(),
                            )
                        )
            terms = _str_list(parsed.get("important_terms"))
            glossary = []
            raw_g = parsed.get("glossary")
            if isinstance(raw_g, list):
                for g in raw_g[:15]:
                    if isinstance(g, dict) and str(g.get("term") or "").strip():
                        glossary.append(
                            GlossaryTermOut(
                                term=str(g.get("term") or "").strip()[:100],
                                explanation=str(g.get("explanation") or "").strip()[:300],
                            )
                        )
            warnings = _str_list(parsed.get("preserved_warnings"))

        await record_ai_usage(
            db,
            user,
            task_type="document_simplifier",
            provider=provider_name,
            model_name=model_name,
            input_chars=len(content),
            output_chars=out_chars,
            credits_charged=credit_cost,
            estimated_cost_usd=round(cost_usd, 6),
        )
        return DocumentSimplifyResponse(
            source_name=source_name,
            simplification_level=simplification_level,
            output_language=output_language,
            title=title,
            simplified_summary=simplified_summary,
            sections=sections,
            important_terms=terms,
            glossary=glossary,
            preserved_warnings=warnings,
            domain_limitation_note=domain_note,
            disclaimer=(
                "Simplified for easier reading only. Refer to the original document for exact "
                "conditions, obligations, and official terms."
            ),
            is_mock=is_mock,
            usage=CareerToolUsageOut(
                provider=provider_name,
                model_name=model_name,
                is_mock=is_mock,
                prompt_version=ASSIGNMENT_SIMPLIFIER_PROMPT_VERSION,
                input_chars=len(content),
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
