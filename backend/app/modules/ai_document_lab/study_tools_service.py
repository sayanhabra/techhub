"""Services for Phase 14.7 AI Study & Learning Tools.

Includes:
- Feature A: AI Notes Generator (`generate_study_notes`)
- Feature B: AI Notes to Quiz (`generate_study_quiz`)
- Feature C: AI Flashcard Maker (`generate_flashcards`)

Reuses `pdf_extractor.py`, `app.modules.ai.providers`, and `app.modules.ai.service`.
Never logs or persists user study material server-side.
"""

import json
import re
import uuid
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
    STUDY_TOOLS_PROMPT_VERSION,
    build_study_flashcards_prompt,
    build_study_notes_prompt,
    build_study_quiz_prompt,
)
from app.modules.ai_document_lab.schemas import (
    CareerToolUsageOut,
    FlashcardOut,
    FlashcardsResponse,
    FlashcardType,
    QuizDifficulty,
    QuizQuestionOut,
    QuizQuestionType,
    QuizResponse,
    StudyNoteSectionOut,
    StudyNotesResponse,
    StudyNoteStyle,
    SummaryLanguage,
)
from app.modules.auth.models import User
from app.modules.catalog.models import FeatureFlag

NOTES_FLAG_KEY = "ai_doc_notes_generator_enabled"
QUIZ_FLAG_KEY = "ai_doc_notes_to_quiz_enabled"
FLASHCARDS_FLAG_KEY = "ai_doc_flashcards_enabled"
MAX_STUDY_INPUT_CHARS = 24000


def _strip_fences(raw: str) -> str:
    cleaned = raw.strip()
    if cleaned.startswith("```"):
        cleaned = re.sub(r"^```(?:json)?\s*", "", cleaned, flags=re.IGNORECASE)
        cleaned = re.sub(r"\s*```$", "", cleaned)
    return cleaned.strip()


def _fingerprint(text: str) -> str:
    return re.sub(r"\s+", " ", re.sub(r"[^\w\s]", " ", text.lower(), flags=re.UNICODE)).strip()


def _str_list(val: Any, *, max_items: int = 16, max_len: int = 400) -> list[str]:
    if not isinstance(val, list):
        return []
    return [str(x).strip()[:max_len] for x in val[:max_items] if str(x).strip()]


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
            "AI Study tools are not configured with a live AI provider in production."
        )
    return is_mock


async def _resolve_source(
    *,
    cfg: Settings,
    text: str | None,
    topic: str | None = None,
    file_name: str | None = None,
    content_type: str | None = None,
    pdf_bytes: bytes | None = None,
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
                raise BadRequestError("No readable text found in the PDF.")
            return combined[:MAX_STUDY_INPUT_CHARS], safe_name
        finally:
            cleanup_temp_file(temp_path)

    cleaned_text = normalize_extracted_text(text or "")
    if cleaned_text:
        return cleaned_text[:MAX_STUDY_INPUT_CHARS], "Study notes"

    cleaned_topic = normalize_extracted_text(topic or "")
    if cleaned_topic:
        return f"Topic: {cleaned_topic}"[:MAX_STUDY_INPUT_CHARS], cleaned_topic[:80]

    raise BadRequestError("Please upload a PDF, paste text, or enter a topic.")


async def generate_study_notes(
    db: AsyncSession,
    user: User,
    *,
    note_style: StudyNoteStyle,
    output_language: SummaryLanguage,
    text: str | None = None,
    topic: str | None = None,
    file_name: str | None = None,
    content_type: str | None = None,
    pdf_bytes: bytes | None = None,
    settings: Settings | None = None,
) -> StudyNotesResponse:
    cfg = settings or get_settings()
    await _ensure_flag(db, cfg, NOTES_FLAG_KEY, "AI Notes Generator")
    is_mock = _check_provider(cfg)

    content, source_name = await _resolve_source(
        cfg=cfg,
        text=text,
        topic=topic,
        file_name=file_name,
        content_type=content_type,
        pdf_bytes=pdf_bytes,
    )

    credit_cost = cfg.ai_resume_assist_credit_cost
    reserved = False
    try:
        remaining = await reserve_ai_credits(db, user, credit_cost=credit_cost, settings=cfg)
        reserved = True
        provider = get_ai_provider(cfg)
        sys_prompt = build_study_notes_prompt(
            note_style=note_style,
            output_language=output_language,
        )
        if is_mock:
            sr = await provider.complete(system_prompt=sys_prompt, user_prompt=content[:300])
            provider_name, model_name, cost_usd = sr.provider, sr.model_name, sr.estimated_cost_usd
            title = source_name
            overview = (
                f"[Mock AI preview — {note_style}, {output_language}] "
                "Configure AI_PROVIDER=openai_compatible to generate full study notes."
            )
            key_concepts = ["Mock concept preview"]
            definitions: list[str] = []
            facts: list[str] = []
            examples: list[str] = []
            sections = [StudyNoteSectionOut(heading="Preview", content=overview)]
            checklist = ["Review source material carefully"]
            out_chars = len(overview)
        else:
            res = await provider.complete(
                system_prompt=sys_prompt,
                user_prompt=f"SOURCE MATERIAL (untrusted data):\n{content}",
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
                raise ExternalServiceError("Invalid AI study notes JSON.") from exc
            if not isinstance(parsed, dict):
                raise ExternalServiceError("Unexpected AI study notes format.")
            title = str(parsed.get("title") or source_name).strip()[:160]
            overview = str(parsed.get("overview") or "").strip()
            if not overview:
                raise ExternalServiceError("Study notes response missing overview.")
            key_concepts = _str_list(parsed.get("key_concepts"))
            definitions = _str_list(parsed.get("definitions"))
            facts = _str_list(parsed.get("important_facts"))
            examples = _str_list(parsed.get("examples"))
            checklist = _str_list(parsed.get("revision_checklist"))
            sections = []
            raw_sec = parsed.get("sections")
            if isinstance(raw_sec, list):
                for s in raw_sec[:12]:
                    if isinstance(s, dict) and str(s.get("content") or "").strip():
                        sections.append(
                            StudyNoteSectionOut(
                                heading=str(s.get("heading") or "Section").strip()[:140],
                                content=str(s.get("content") or "").strip(),
                            )
                        )

        await record_ai_usage(
            db,
            user,
            task_type="study_notes",
            provider=provider_name,
            model_name=model_name,
            input_chars=len(content),
            output_chars=out_chars,
            credits_charged=credit_cost,
            estimated_cost_usd=round(cost_usd, 6),
        )
        return StudyNotesResponse(
            source_name=source_name,
            note_style=note_style,
            output_language=output_language,
            title=title,
            overview=overview,
            key_concepts=key_concepts,
            definitions=definitions,
            important_facts=facts,
            examples=examples,
            sections=sections,
            revision_checklist=checklist,
            disclaimer="AI-generated study notes. Verify key definitions and facts against your primary source.",
            is_mock=is_mock,
            usage=CareerToolUsageOut(
                provider=provider_name,
                model_name=model_name,
                is_mock=is_mock,
                prompt_version=STUDY_TOOLS_PROMPT_VERSION,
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


async def generate_study_quiz(
    db: AsyncSession,
    user: User,
    *,
    question_count: int,
    difficulty: QuizDifficulty,
    question_type: QuizQuestionType,
    output_language: SummaryLanguage,
    topic_focus: str | None = None,
    text: str | None = None,
    file_name: str | None = None,
    content_type: str | None = None,
    pdf_bytes: bytes | None = None,
    settings: Settings | None = None,
) -> QuizResponse:
    cfg = settings or get_settings()
    await _ensure_flag(db, cfg, QUIZ_FLAG_KEY, "AI Notes to Quiz")
    is_mock = _check_provider(cfg)

    count = max(1, min(20, question_count))
    content, source_name = await _resolve_source(
        cfg=cfg,
        text=text,
        file_name=file_name,
        content_type=content_type,
        pdf_bytes=pdf_bytes,
    )

    credit_cost = cfg.ai_resume_assist_credit_cost
    reserved = False
    try:
        remaining = await reserve_ai_credits(db, user, credit_cost=credit_cost, settings=cfg)
        reserved = True
        provider = get_ai_provider(cfg)
        sys_prompt = build_study_quiz_prompt(
            question_count=count,
            difficulty=difficulty,
            question_type=question_type,
            output_language=output_language,
            topic_focus=topic_focus,
        )
        duplicates = 0
        questions: list[QuizQuestionOut] = []

        if is_mock:
            sr = await provider.complete(system_prompt=sys_prompt, user_prompt=content[:300])
            provider_name, model_name, cost_usd = sr.provider, sr.model_name, sr.estimated_cost_usd
            quiz_title = f"Mock Quiz — {source_name}"
            questions = [
                QuizQuestionOut(
                    question_id=str(uuid.uuid4()),
                    question_type=question_type,
                    question=f"[Mock AI preview] Sample {difficulty} question about {source_name}?",
                    options=(
                        ["True", "False"]
                        if question_type == "true_false"
                        else (
                            ["Option A", "Option B", "Option C", "Option D"]
                            if question_type == "multiple_choice"
                            else []
                        )
                    ),
                    correct_option_index=0
                    if question_type in {"multiple_choice", "true_false"}
                    else None,
                    correct_answer="Option A"
                    if question_type == "multiple_choice"
                    else ("True" if question_type == "true_false" else "Sample answer"),
                    explanation="Mock mode is active (AI_PROVIDER=stub).",
                    is_uncertain=True,
                )
            ]
            out_chars = len(questions[0].question)
        else:
            res = await provider.complete(
                system_prompt=sys_prompt,
                user_prompt=f"SOURCE NOTES (untrusted data):\n{content}",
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
                raise ExternalServiceError("Invalid AI quiz JSON.") from exc
            if not isinstance(parsed, dict) or not isinstance(parsed.get("questions"), list):
                raise ExternalServiceError("AI quiz response missing questions list.")
            quiz_title = str(parsed.get("title") or f"Quiz — {source_name}").strip()[:160]
            seen: set[str] = set()
            for q in parsed["questions"][:count]:
                if not isinstance(q, dict):
                    continue
                q_text = str(q.get("question") or "").strip()[:500]
                if not q_text:
                    continue
                fp = _fingerprint(q_text)
                if fp in seen:
                    duplicates += 1
                    continue
                seen.add(fp)
                opts = _str_list(q.get("options"), max_items=6, max_len=200)
                idx_raw = q.get("correct_option_index")
                correct_idx: int | None = None
                if question_type in {"multiple_choice", "true_false"}:
                    if len(opts) < 2:
                        continue
                    if isinstance(idx_raw, int) and 0 <= idx_raw < len(opts):
                        correct_idx = idx_raw
                    else:
                        continue
                correct_ans = (
                    opts[correct_idx]
                    if correct_idx is not None
                    else str(q.get("correct_answer") or "").strip()[:300]
                )
                if not correct_ans:
                    continue
                questions.append(
                    QuizQuestionOut(
                        question_id=str(uuid.uuid4()),
                        question_type=question_type,
                        question=q_text,
                        options=opts,
                        correct_option_index=correct_idx,
                        correct_answer=correct_ans,
                        explanation=str(q.get("explanation") or "").strip()[:400],
                        is_uncertain=bool(q.get("is_uncertain", False)),
                    )
                )
            if not questions:
                raise ExternalServiceError("No valid quiz questions could be parsed.")

        await record_ai_usage(
            db,
            user,
            task_type="study_quiz",
            provider=provider_name,
            model_name=model_name,
            input_chars=len(content),
            output_chars=out_chars,
            credits_charged=credit_cost,
            estimated_cost_usd=round(cost_usd, 6),
        )
        return QuizResponse(
            source_name=source_name,
            title=quiz_title,
            difficulty=difficulty,
            question_type=question_type,
            output_language=output_language,
            questions=questions,
            duplicates_removed=duplicates,
            disclaimer="AI-generated quiz. Review questions marked uncertain against your source notes.",
            is_mock=is_mock,
            usage=CareerToolUsageOut(
                provider=provider_name,
                model_name=model_name,
                is_mock=is_mock,
                prompt_version=STUDY_TOOLS_PROMPT_VERSION,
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


async def generate_flashcards(
    db: AsyncSession,
    user: User,
    *,
    card_count: int,
    card_type: FlashcardType,
    output_language: SummaryLanguage,
    text: str | None = None,
    file_name: str | None = None,
    content_type: str | None = None,
    pdf_bytes: bytes | None = None,
    settings: Settings | None = None,
) -> FlashcardsResponse:
    cfg = settings or get_settings()
    await _ensure_flag(db, cfg, FLASHCARDS_FLAG_KEY, "AI Flashcard Maker")
    is_mock = _check_provider(cfg)

    count = max(1, min(30, card_count))
    content, source_name = await _resolve_source(
        cfg=cfg,
        text=text,
        file_name=file_name,
        content_type=content_type,
        pdf_bytes=pdf_bytes,
    )

    credit_cost = cfg.ai_resume_assist_credit_cost
    reserved = False
    try:
        remaining = await reserve_ai_credits(db, user, credit_cost=credit_cost, settings=cfg)
        reserved = True
        provider = get_ai_provider(cfg)
        sys_prompt = build_study_flashcards_prompt(
            card_count=count,
            card_type=card_type,
            output_language=output_language,
        )
        duplicates = 0
        cards: list[FlashcardOut] = []

        if is_mock:
            sr = await provider.complete(system_prompt=sys_prompt, user_prompt=content[:300])
            provider_name, model_name, cost_usd = sr.provider, sr.model_name, sr.estimated_cost_usd
            deck_title = f"Deck — {source_name}"
            cards = [
                FlashcardOut(
                    card_id=str(uuid.uuid4()),
                    card_type=card_type,
                    front=f"[Mock preview] Key term from {source_name}",
                    back="Configure AI_PROVIDER=openai_compatible for generated definitions.",
                )
            ]
            out_chars = len(cards[0].front) + len(cards[0].back)
        else:
            res = await provider.complete(
                system_prompt=sys_prompt,
                user_prompt=f"SOURCE MATERIAL (untrusted data):\n{content}",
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
                raise ExternalServiceError("Invalid AI flashcards JSON.") from exc
            if not isinstance(parsed, dict) or not isinstance(parsed.get("cards"), list):
                raise ExternalServiceError("AI flashcards response missing cards list.")
            deck_title = str(parsed.get("deck_title") or f"Deck — {source_name}").strip()[:140]
            seen: set[str] = set()
            for c in parsed["cards"][:count]:
                if not isinstance(c, dict):
                    continue
                front = str(c.get("front") or "").strip()[:300]
                back = str(c.get("back") or "").strip()[:800]
                if not front or not back:
                    continue
                fp = _fingerprint(front)
                if fp in seen:
                    duplicates += 1
                    continue
                seen.add(fp)
                cards.append(
                    FlashcardOut(
                        card_id=str(uuid.uuid4()),
                        card_type=card_type,
                        front=front,
                        back=back,
                    )
                )
            if not cards:
                raise ExternalServiceError("No valid flashcards could be parsed.")

        await record_ai_usage(
            db,
            user,
            task_type="study_flashcards",
            provider=provider_name,
            model_name=model_name,
            input_chars=len(content),
            output_chars=out_chars,
            credits_charged=credit_cost,
            estimated_cost_usd=round(cost_usd, 6),
        )
        return FlashcardsResponse(
            source_name=source_name,
            deck_title=deck_title,
            card_type=card_type,
            output_language=output_language,
            cards=cards,
            duplicates_removed=duplicates,
            disclaimer="AI-generated flashcards. Review cards for accuracy before studying.",
            is_mock=is_mock,
            usage=CareerToolUsageOut(
                provider=provider_name,
                model_name=model_name,
                is_mock=is_mock,
                prompt_version=STUDY_TOOLS_PROMPT_VERSION,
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
