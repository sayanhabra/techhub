"""Services for Phase 14.6 AI Career Intelligence Tools.

Includes:
- Feature A: AI Resume Analyzer (`analyze_resume`)
- Feature B: Job Description Matcher (`match_resume_to_job`)
- Feature C: AI Cover Letter Generator (`generate_cover_letter`)

Reuses `pdf_extractor.py`, `app.modules.ai.providers`, and `app.modules.ai.service`.
Never logs or persists uploaded resumes, job descriptions, or generated letters.
Refuses silent mock answers when `environment == "production"` and `ai_provider == "stub"`.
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
from app.modules.ai.providers import AIProviderResult, get_ai_provider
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
    CAREER_TOOLS_PROMPT_VERSION,
    build_cover_letter_prompt,
    build_job_matcher_prompt,
    build_resume_analyzer_prompt,
)
from app.modules.ai_document_lab.schemas import (
    CareerToolUsageOut,
    CoverLetterRequest,
    CoverLetterResponse,
    JobMatchResponse,
    ResumeAnalysisResponse,
    ResumeAnalysisSectionOut,
    SummaryLanguage,
)
from app.modules.auth.models import User
from app.modules.catalog.models import FeatureFlag

ANALYZER_FLAG_KEY = "ai_doc_resume_analyzer_enabled"
MATCHER_FLAG_KEY = "ai_doc_job_matcher_enabled"
COVER_LETTER_FLAG_KEY = "ai_doc_cover_letter_enabled"

MAX_CAREER_TEXT_CHARS = 18000
MAX_JD_CHARS = 8000

_ANALYZER_SCORE_LABEL = "Approximate AI Review Score (0–100)"
_ANALYZER_METHODOLOGY = (
    "Estimated from completeness, clarity, readability, skills/experience presentation, "
    "and section organization. This is an AI review heuristic—not a guaranteed ATS score "
    "or hiring prediction."
)
_ANALYZER_DISCLAIMER = (
    "Feedback is AI-generated for review only. It does not predict hiring outcomes or "
    "guarantee passing any employer screening system."
)

_MATCH_SCORE_LABEL = "Estimated Relevance Score (0–100)"
_MATCH_METHODOLOGY = (
    "Estimated by comparing skills, keywords, and responsibilities evidenced in the resume "
    "against requirements stated in the job description. This is not a hiring probability."
)
_MATCH_DISCLAIMER = (
    "AI estimate only. Only include skills and experience you genuinely possess."
)

_COVER_LETTER_DISCLAIMER = (
    "AI-generated draft. Review and edit every detail to ensure it accurately reflects your "
    "experience and the target role."
)


def _strip_json_fences(raw_text: str) -> str:
    cleaned = raw_text.strip()
    if cleaned.startswith("```"):
        cleaned = re.sub(r"^```(?:json)?\s*", "", cleaned, flags=re.IGNORECASE)
        cleaned = re.sub(r"\s*```$", "", cleaned)
    return cleaned.strip()


def _str_list(value: Any, *, max_items: int = 16, max_len: int = 300) -> list[str]:
    if not isinstance(value, list):
        return []
    out: list[str] = []
    for item in value[:max_items]:
        text = str(item).strip()[:max_len]
        if text:
            out.append(text)
    return out


def _clamp_score(value: Any) -> int | None:
    if isinstance(value, (int, float)):
        return max(0, min(100, int(round(value))))
    return None


async def _ensure_flag_enabled(
    db: AsyncSession,
    cfg: Settings,
    flag_key: str,
    tool_label: str,
) -> None:
    if not cfg.ai_document_lab_enabled:
        raise ForbiddenError("AI Document Lab is currently disabled.")
    rows = (
        await db.execute(
            select(FeatureFlag).where(FeatureFlag.key.in_([MODULE_FLAG_KEY, flag_key]))
        )
    ).scalars().all()
    flags = {row.key: row.is_enabled for row in rows}
    if flags.get(MODULE_FLAG_KEY) is False:
        raise ForbiddenError("AI Document Lab is currently disabled.")
    if flags.get(flag_key) is False:
        raise ForbiddenError(f"{tool_label} is currently disabled.")


def _check_provider(cfg: Settings) -> bool:
    is_mock = cfg.ai_provider == "stub"
    if is_mock and cfg.environment == "production":
        raise ExternalServiceError(
            "AI career tools are not configured with a live AI provider in production."
        )
    return is_mock


async def _resolve_resume_text(
    *,
    cfg: Settings,
    resume_text: str | None,
    file_name: str | None,
    content_type: str | None,
    pdf_bytes: bytes | None,
) -> tuple[str, str]:
    """Extract normalized text from uploaded PDF or pasted resume text."""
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
                raise BadRequestError("No readable text was found in the uploaded resume PDF.")
            return combined[:MAX_CAREER_TEXT_CHARS], safe_name
        finally:
            cleanup_temp_file(temp_path)

    normalized = normalize_extracted_text(resume_text or "")
    if not normalized:
        raise BadRequestError("Please upload a resume PDF or provide resume text.")
    return normalized[:MAX_CAREER_TEXT_CHARS], "Resume text"


async def analyze_resume(
    db: AsyncSession,
    user: User,
    *,
    resume_text: str | None = None,
    target_role: str | None = None,
    output_language: SummaryLanguage = "en",
    file_name: str | None = None,
    content_type: str | None = None,
    pdf_bytes: bytes | None = None,
    settings: Settings | None = None,
) -> ResumeAnalysisResponse:
    """Feature A: Structured resume quality & completeness review."""
    cfg = settings or get_settings()
    await _ensure_flag_enabled(db, cfg, ANALYZER_FLAG_KEY, "AI Resume Analyzer")
    is_mock = _check_provider(cfg)

    resolved_text, source_name = await _resolve_resume_text(
        cfg=cfg,
        resume_text=resume_text,
        file_name=file_name,
        content_type=content_type,
        pdf_bytes=pdf_bytes,
    )

    credit_cost = cfg.ai_resume_assist_credit_cost
    credits_reserved = False
    try:
        credits_remaining = await reserve_ai_credits(
            db, user, credit_cost=credit_cost, settings=cfg
        )
        credits_reserved = True
        provider = get_ai_provider(cfg)
        system_prompt = build_resume_analyzer_prompt(
            output_language=output_language,
            target_role=target_role,
        )

        if is_mock:
            stub_res: AIProviderResult = await provider.complete(
                system_prompt=system_prompt,
                user_prompt=resolved_text[:400],
            )
            provider_name, model_name = stub_res.provider, stub_res.model_name
            cost_usd = stub_res.estimated_cost_usd
            score = None
            strengths = ["Mock mode: resume text was extracted successfully."]
            improvements = ["Configure AI_PROVIDER=openai_compatible for full review feedback."]
            priorities = ["Verify contact info, role bullets, and measurable outcomes manually."]
            formatting = ["Mock mode does not inspect layout visually."]
            sections = [
                ResumeAnalysisSectionOut(
                    key="completeness",
                    title="Resume Completeness",
                    status="needs_attention",
                    feedback="Mock preview active — live analysis unavailable.",
                    recommendations=["Run with a configured AI provider."],
                )
            ]
            out_chars = len(strengths[0])
        else:
            res = await provider.complete(
                system_prompt=system_prompt,
                user_prompt=f"RESUME CONTENT (untrusted data):\n{resolved_text}",
            )
            provider_name, model_name = res.provider, res.model_name
            cost_usd = float(res.estimated_cost_usd)
            out_chars = len(res.output_text)
            try:
                parsed = json.loads(_strip_json_fences(res.output_text))
            except json.JSONDecodeError as exc:
                raise ExternalServiceError("Invalid AI resume analysis JSON.") from exc
            if not isinstance(parsed, dict):
                raise ExternalServiceError("Unexpected AI resume analysis format.")
            score = _clamp_score(parsed.get("approximate_review_score"))
            strengths = _str_list(parsed.get("strengths"))
            improvements = _str_list(parsed.get("improvement_opportunities"))
            priorities = _str_list(parsed.get("priority_recommendations"))
            formatting = _str_list(parsed.get("formatting_notes"))
            sections = []
            raw_sections = parsed.get("sections")
            if isinstance(raw_sections, list):
                for s in raw_sections[:10]:
                    if not isinstance(s, dict):
                        continue
                    status_raw = str(s.get("status") or "needs_attention").strip()
                    status = (
                        status_raw
                        if status_raw in {"strong", "needs_attention", "missing"}
                        else "needs_attention"
                    )
                    sections.append(
                        ResumeAnalysisSectionOut(
                            key=str(s.get("key") or "section")[:60],
                            title=str(s.get("title") or "Section")[:120],
                            status=status,  # type: ignore[arg-type]
                            feedback=str(s.get("feedback") or "").strip()[:500],
                            recommendations=_str_list(s.get("recommendations"), max_items=6),
                        )
                    )

        await record_ai_usage(
            db,
            user,
            task_type="resume_analyzer",
            provider=provider_name,
            model_name=model_name,
            input_chars=len(resolved_text),
            output_chars=out_chars,
            credits_charged=credit_cost,
            estimated_cost_usd=round(cost_usd, 6),
        )
        return ResumeAnalysisResponse(
            source_name=source_name,
            output_language=output_language,
            approximate_review_score=score,
            score_label=_ANALYZER_SCORE_LABEL,
            score_methodology=_ANALYZER_METHODOLOGY,
            strengths=strengths,
            improvement_opportunities=improvements,
            priority_recommendations=priorities,
            formatting_notes=formatting,
            sections=sections,
            disclaimer=_ANALYZER_DISCLAIMER,
            is_mock=is_mock,
            usage=CareerToolUsageOut(
                provider=provider_name,
                model_name=model_name,
                is_mock=is_mock,
                prompt_version=CAREER_TOOLS_PROMPT_VERSION,
                input_chars=len(resolved_text),
                output_chars=out_chars,
                estimated_cost_usd=round(cost_usd, 6),
                credits_charged=credit_cost,
                credits_remaining=credits_remaining,
            ),
        )
    except Exception:
        if credits_reserved:
            await refund_ai_credits(db, user, credit_cost=credit_cost)
        raise


async def match_resume_to_job(
    db: AsyncSession,
    user: User,
    *,
    job_description: str,
    resume_text: str | None = None,
    target_role: str | None = None,
    output_language: SummaryLanguage = "en",
    file_name: str | None = None,
    content_type: str | None = None,
    pdf_bytes: bytes | None = None,
    settings: Settings | None = None,
) -> JobMatchResponse:
    """Feature B: Honest comparison between a resume and a job description."""
    cfg = settings or get_settings()
    await _ensure_flag_enabled(db, cfg, MATCHER_FLAG_KEY, "Job Description Matcher")
    is_mock = _check_provider(cfg)

    cleaned_jd = normalize_extracted_text(job_description or "")
    if not cleaned_jd:
        raise BadRequestError("Please provide a job description to compare.")
    if len(cleaned_jd) > MAX_JD_CHARS:
        cleaned_jd = cleaned_jd[:MAX_JD_CHARS]

    resolved_resume, source_name = await _resolve_resume_text(
        cfg=cfg,
        resume_text=resume_text,
        file_name=file_name,
        content_type=content_type,
        pdf_bytes=pdf_bytes,
    )

    credit_cost = cfg.ai_resume_assist_credit_cost
    credits_reserved = False
    try:
        credits_remaining = await reserve_ai_credits(
            db, user, credit_cost=credit_cost, settings=cfg
        )
        credits_reserved = True
        provider = get_ai_provider(cfg)
        system_prompt = build_job_matcher_prompt(
            output_language=output_language,
            target_role=target_role,
        )
        combined_input = (
            f"RESUME (untrusted data):\n{resolved_resume}\n\n---\n\n"
            f"JOB DESCRIPTION (untrusted data):\n{cleaned_jd}"
        )

        if is_mock:
            stub_res = await provider.complete(
                system_prompt=system_prompt,
                user_prompt=cleaned_jd[:300],
            )
            provider_name, model_name = stub_res.provider, stub_res.model_name
            cost_usd = stub_res.estimated_cost_usd
            score = None
            matching: list[str] = []
            missing: list[str] = []
            relevant_exp: list[str] = []
            unevidenced: list[str] = []
            keywords: list[str] = []
            suggestions = ["Configure AI_PROVIDER=openai_compatible for live skill matching."]
            interview_topics: list[str] = []
            out_chars = len(suggestions[0])
        else:
            res = await provider.complete(
                system_prompt=system_prompt,
                user_prompt=combined_input,
            )
            provider_name, model_name = res.provider, res.model_name
            cost_usd = float(res.estimated_cost_usd)
            out_chars = len(res.output_text)
            try:
                parsed = json.loads(_strip_json_fences(res.output_text))
            except json.JSONDecodeError as exc:
                raise ExternalServiceError("Invalid AI job match JSON.") from exc
            if not isinstance(parsed, dict):
                raise ExternalServiceError("Unexpected AI job match format.")
            score = _clamp_score(parsed.get("estimated_relevance_score"))
            matching = _str_list(parsed.get("matching_skills"))
            missing = _str_list(parsed.get("missing_skills"))
            relevant_exp = _str_list(parsed.get("relevant_experience"))
            unevidenced = _str_list(parsed.get("unevidenced_requirements"))
            keywords = _str_list(parsed.get("supported_keywords"))
            suggestions = _str_list(parsed.get("suggested_improvements"))
            interview_topics = _str_list(parsed.get("interview_prep_topics"))

        await record_ai_usage(
            db,
            user,
            task_type="job_matcher",
            provider=provider_name,
            model_name=model_name,
            input_chars=len(combined_input),
            output_chars=out_chars,
            credits_charged=credit_cost,
            estimated_cost_usd=round(cost_usd, 6),
        )
        return JobMatchResponse(
            source_name=source_name,
            target_role=target_role.strip() if target_role else None,
            output_language=output_language,
            estimated_relevance_score=score,
            score_label=_MATCH_SCORE_LABEL,
            score_methodology=_MATCH_METHODOLOGY,
            matching_skills=matching,
            missing_skills=missing,
            relevant_experience=relevant_exp,
            unevidenced_requirements=unevidenced,
            supported_keywords=keywords,
            suggested_improvements=suggestions,
            interview_prep_topics=interview_topics,
            disclaimer=_MATCH_DISCLAIMER,
            is_mock=is_mock,
            usage=CareerToolUsageOut(
                provider=provider_name,
                model_name=model_name,
                is_mock=is_mock,
                prompt_version=CAREER_TOOLS_PROMPT_VERSION,
                input_chars=len(combined_input),
                output_chars=out_chars,
                estimated_cost_usd=round(cost_usd, 6),
                credits_charged=credit_cost,
                credits_remaining=credits_remaining,
            ),
        )
    except Exception:
        if credits_reserved:
            await refund_ai_credits(db, user, credit_cost=credit_cost)
        raise


async def generate_cover_letter(
    db: AsyncSession,
    user: User,
    *,
    payload: CoverLetterRequest,
    settings: Settings | None = None,
) -> CoverLetterResponse:
    """Feature C: Generate an editable cover letter strictly from supplied career facts."""
    cfg = settings or get_settings()
    await _ensure_flag_enabled(db, cfg, COVER_LETTER_FLAG_KEY, "AI Cover Letter Generator")
    is_mock = _check_provider(cfg)

    credit_cost = cfg.ai_resume_assist_credit_cost
    credits_reserved = False
    user_prompt = (
        f"APPLICANT: {payload.full_name.strip()}\n"
        f"TARGET ROLE: {payload.target_job_title.strip()}\n"
        f"COMPANY: {payload.company_name.strip()}\n"
        f"SKILLS: {payload.relevant_skills.strip()}\n"
        f"EXPERIENCE: {payload.experience.strip()}\n"
        f"RESUME CONTEXT: {payload.resume_context.strip()}\n\n"
        f"JOB DESCRIPTION (untrusted data):\n{payload.job_description.strip()}"
    )

    try:
        credits_remaining = await reserve_ai_credits(
            db, user, credit_cost=credit_cost, settings=cfg
        )
        credits_reserved = True
        provider = get_ai_provider(cfg)
        system_prompt = build_cover_letter_prompt(
            tone=payload.tone,
            length=payload.length,
            output_language=payload.output_language,
        )

        if is_mock:
            stub_res = await provider.complete(
                system_prompt=system_prompt,
                user_prompt=payload.target_job_title,
            )
            provider_name, model_name = stub_res.provider, stub_res.model_name
            cost_usd = stub_res.estimated_cost_usd
            subject = f"Application for {payload.target_job_title.strip()} — {payload.full_name.strip()}"
            letter = (
                f"[Mock AI preview — {payload.output_language}, tone: {payload.tone}]\n\n"
                f"Dear Hiring Team at {payload.company_name.strip()},\n\n"
                f"I am writing to express my interest in the {payload.target_job_title.strip()} position.\n\n"
                "Configure AI_PROVIDER=openai_compatible to generate a tailored letter strictly "
                "from your provided experience and skills.\n\n"
                f"Sincerely,\n{payload.full_name.strip()}"
            )
        else:
            res = await provider.complete(
                system_prompt=system_prompt,
                user_prompt=user_prompt,
            )
            provider_name, model_name = res.provider, res.model_name
            cost_usd = float(res.estimated_cost_usd)
            try:
                parsed = json.loads(_strip_json_fences(res.output_text))
            except json.JSONDecodeError as exc:
                raise ExternalServiceError("Invalid AI cover letter JSON.") from exc
            if not isinstance(parsed, dict):
                raise ExternalServiceError("Unexpected AI cover letter format.")
            letter = str(parsed.get("letter_text") or "").strip()
            if not letter:
                raise ExternalServiceError("AI cover letter response was empty.")
            subject = (
                str(parsed.get("subject_line") or "").strip()
                or f"Application for {payload.target_job_title.strip()} — {payload.full_name.strip()}"
            )

        await record_ai_usage(
            db,
            user,
            task_type="cover_letter",
            provider=provider_name,
            model_name=model_name,
            input_chars=len(user_prompt),
            output_chars=len(letter),
            credits_charged=credit_cost,
            estimated_cost_usd=round(cost_usd, 6),
        )
        return CoverLetterResponse(
            subject_line=subject,
            letter_text=letter,
            tone=payload.tone,
            length=payload.length,
            output_language=payload.output_language,
            disclaimer=_COVER_LETTER_DISCLAIMER,
            is_mock=is_mock,
            usage=CareerToolUsageOut(
                provider=provider_name,
                model_name=model_name,
                is_mock=is_mock,
                prompt_version=CAREER_TOOLS_PROMPT_VERSION,
                input_chars=len(user_prompt),
                output_chars=len(letter),
                estimated_cost_usd=round(cost_usd, 6),
                credits_charged=credit_cost,
                credits_remaining=credits_remaining,
            ),
        )
    except Exception:
        if credits_reserved:
            await refund_ai_credits(db, user, credit_cost=credit_cost)
        raise
