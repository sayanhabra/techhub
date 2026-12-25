"""API routes for AI Document Lab feature catalog, PDF Summary, and Chat with PDF."""

from fastapi import APIRouter, Depends, File, Form, UploadFile
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_request_settings
from app.core.database import get_db
from app.core.exceptions import NotFoundError
from app.core.rate_limit import rate_limit
from app.core.security import get_current_user
from app.modules.ai_document_lab.assignment_simplifier_service import (
    run_assignment_helper,
    simplify_document,
)
from app.modules.ai_document_lab.career_tools_service import (
    analyze_resume,
    generate_cover_letter,
    match_resume_to_job,
)
from app.modules.ai_document_lab.chat_pdf_service import (
    create_chat_session,
    delete_chat_session,
    get_chat_session,
    send_chat_message,
)
from app.modules.ai_document_lab.invoice_assist_service import run_invoice_assist
from app.modules.ai_document_lab.jobs import document_job_store
from app.modules.ai_document_lab.pdf_summary_service import summarize_pdf_document
from app.modules.ai_document_lab.point_extractor_service import extract_important_points
from app.modules.ai_document_lab.resume_assist_service import run_resume_assist
from app.modules.ai_document_lab.schemas import (
    AssignmentHelpResponse,
    AssignmentMode,
    ChatMessageRequest,
    ChatMessageResponse,
    ChatSessionCreateResponse,
    ChatSessionDeleteResponse,
    ChatSessionDetailResponse,
    CoverLetterRequest,
    CoverLetterResponse,
    DocumentJobOut,
    DocumentLabFeaturesResponse,
    DocumentSimplifyResponse,
    DocumentTranslateResponse,
    EducationLevel,
    ExtractionInputType,
    ExtractPointsResponse,
    FlashcardsResponse,
    FlashcardType,
    InvoiceAssistRequest,
    InvoiceAssistResponse,
    JobMatchResponse,
    MeetingSummaryResponse,
    PdfSummaryResponse,
    QuizDifficulty,
    QuizQuestionType,
    QuizResponse,
    ResumeAnalysisResponse,
    ResumeAssistRequest,
    ResumeAssistResponse,
    SimplificationLevel,
    StudyNotesResponse,
    StudyNoteStyle,
    SummaryLanguage,
    SummaryMode,
    TranslationFormality,
)
from app.modules.ai_document_lab.service import get_document_lab_features
from app.modules.ai_document_lab.study_tools_service import (
    generate_flashcards,
    generate_study_notes,
    generate_study_quiz,
)
from app.modules.ai_document_lab.translator_meeting_service import (
    summarize_meeting,
    translate_document,
)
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


@router.post(
    "/chat/sessions",
    response_model=ChatSessionCreateResponse,
    dependencies=[Depends(ai_doc_rate_limit)],
)
async def create_document_chat_session(
    file: UploadFile = File(...),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> ChatSessionCreateResponse:
    """Upload and process a PDF into a user-scoped, TTL-expiring chat session.

    Uses lexical keyword chunk retrieval (no external vector DB required for MVP).
    Temporary PDF files are deleted immediately after extraction.
    """
    max_bytes = settings.ai_pdf_summary_max_file_mb * 1024 * 1024
    pdf_bytes = await file.read(max_bytes + 1)
    return await create_chat_session(
        db,
        current_user,
        file_name=file.filename,
        content_type=file.content_type,
        pdf_bytes=pdf_bytes,
        settings=settings,
    )


@router.post(
    "/chat/sessions/{session_id}/messages",
    response_model=ChatMessageResponse,
    dependencies=[Depends(ai_doc_rate_limit)],
)
async def post_document_chat_message(
    session_id: str,
    payload: ChatMessageRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> ChatMessageResponse:
    """Ask a grounded question against an active user-owned PDF chat session."""
    return await send_chat_message(
        db,
        current_user,
        session_id=session_id,
        question=payload.question,
        output_language=payload.output_language,
        settings=settings,
    )


@router.get(
    "/chat/sessions/{session_id}",
    response_model=ChatSessionDetailResponse,
    dependencies=[Depends(features_rate_limit)],
)
async def get_document_chat_session(
    session_id: str,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> ChatSessionDetailResponse:
    """Retrieve metadata and conversation history for an active user-owned chat session."""
    return await get_chat_session(
        db,
        current_user,
        session_id=session_id,
        settings=settings,
    )


@router.delete(
    "/chat/sessions/{session_id}",
    response_model=ChatSessionDeleteResponse,
    dependencies=[Depends(features_rate_limit)],
)
async def delete_document_chat_session(
    session_id: str,
    current_user: User = Depends(get_current_user),
    settings: Settings = Depends(get_request_settings),
) -> ChatSessionDeleteResponse:
    """Delete an active user-owned Chat with PDF session and purge its in-memory chunks."""
    return delete_chat_session(
        current_user,
        session_id=session_id,
        settings=settings,
    )


@router.post(
    "/extract-points",
    response_model=ExtractPointsResponse,
    dependencies=[Depends(ai_doc_rate_limit)],
)
async def extract_document_points(
    input_type: ExtractionInputType = Form(default="pdf"),
    modes: str = Form(default='["key_points"]'),
    output_language: SummaryLanguage = Form(default="en"),
    custom_instruction: str | None = Form(default=None),
    text: str | None = Form(default=None),
    session_id: str | None = Form(default=None),
    file: UploadFile | None = File(default=None),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> ExtractPointsResponse:
    """Extract structured, deduplicated points from a PDF, pasted text, or active session.

    Temporary PDF files are deleted immediately after extraction.
    """
    pdf_bytes: bytes | None = None
    file_name: str | None = None
    content_type: str | None = None
    if file is not None:
        max_bytes = settings.ai_pdf_summary_max_file_mb * 1024 * 1024
        pdf_bytes = await file.read(max_bytes + 1)
        file_name = file.filename
        content_type = file.content_type

    return await extract_important_points(
        db,
        current_user,
        input_type=input_type,
        raw_modes=modes,
        output_language=output_language,
        custom_instruction=custom_instruction,
        pasted_text=text,
        session_id=session_id,
        file_name=file_name,
        content_type=content_type,
        pdf_bytes=pdf_bytes,
        settings=settings,
    )


@router.post(
    "/resume/assist",
    response_model=ResumeAssistResponse,
    dependencies=[Depends(ai_doc_rate_limit)],
)
async def assist_resume_content(
    payload: ResumeAssistRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> ResumeAssistResponse:
    """Provide optional, explicitly triggered AI writing assistance for Resume Builder.

    Resume drafts stay local on device; this endpoint does not persist personal resume text.
    """
    return await run_resume_assist(
        db,
        current_user,
        payload=payload,
        settings=settings,
    )


@router.post(
    "/resume/analyze",
    response_model=ResumeAnalysisResponse,
    dependencies=[Depends(ai_doc_rate_limit)],
)
async def analyze_resume_endpoint(
    resume_text: str | None = Form(default=None),
    target_role: str | None = Form(default=None),
    output_language: SummaryLanguage = Form(default="en"),
    file: UploadFile | None = File(default=None),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> ResumeAnalysisResponse:
    """Analyze a resume (PDF or pasted text) with honest structured feedback."""
    pdf_bytes: bytes | None = None
    file_name: str | None = None
    content_type: str | None = None
    if file is not None:
        max_bytes = settings.ai_pdf_summary_max_file_mb * 1024 * 1024
        pdf_bytes = await file.read(max_bytes + 1)
        file_name = file.filename
        content_type = file.content_type

    return await analyze_resume(
        db,
        current_user,
        resume_text=resume_text,
        target_role=target_role,
        output_language=output_language,
        file_name=file_name,
        content_type=content_type,
        pdf_bytes=pdf_bytes,
        settings=settings,
    )


@router.post(
    "/resume/match-job",
    response_model=JobMatchResponse,
    dependencies=[Depends(ai_doc_rate_limit)],
)
async def match_job_endpoint(
    job_description: str = Form(...),
    resume_text: str | None = Form(default=None),
    target_role: str | None = Form(default=None),
    output_language: SummaryLanguage = Form(default="en"),
    file: UploadFile | None = File(default=None),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> JobMatchResponse:
    """Compare a resume (PDF or text) against a supplied job description."""
    pdf_bytes: bytes | None = None
    file_name: str | None = None
    content_type: str | None = None
    if file is not None:
        max_bytes = settings.ai_pdf_summary_max_file_mb * 1024 * 1024
        pdf_bytes = await file.read(max_bytes + 1)
        file_name = file.filename
        content_type = file.content_type

    return await match_resume_to_job(
        db,
        current_user,
        job_description=job_description,
        resume_text=resume_text,
        target_role=target_role,
        output_language=output_language,
        file_name=file_name,
        content_type=content_type,
        pdf_bytes=pdf_bytes,
        settings=settings,
    )


@router.post(
    "/resume/cover-letter",
    response_model=CoverLetterResponse,
    dependencies=[Depends(ai_doc_rate_limit)],
)
async def generate_cover_letter_endpoint(
    payload: CoverLetterRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> CoverLetterResponse:
    """Generate an editable cover letter strictly grounded in user-supplied career facts."""
    return await generate_cover_letter(
        db,
        current_user,
        payload=payload,
        settings=settings,
    )


@router.post(
    "/study/notes",
    response_model=StudyNotesResponse,
    dependencies=[Depends(ai_doc_rate_limit)],
)
async def study_notes_endpoint(
    note_style: StudyNoteStyle = Form(default="revision"),
    output_language: SummaryLanguage = Form(default="en"),
    text: str | None = Form(default=None),
    topic: str | None = Form(default=None),
    file: UploadFile | None = File(default=None),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> StudyNotesResponse:
    """Generate structured study notes from PDF, pasted text, or a manual topic."""
    pdf_bytes: bytes | None = None
    file_name: str | None = None
    content_type: str | None = None
    if file is not None:
        max_bytes = settings.ai_pdf_summary_max_file_mb * 1024 * 1024
        pdf_bytes = await file.read(max_bytes + 1)
        file_name = file.filename
        content_type = file.content_type
    return await generate_study_notes(
        db,
        current_user,
        note_style=note_style,
        output_language=output_language,
        text=text,
        topic=topic,
        file_name=file_name,
        content_type=content_type,
        pdf_bytes=pdf_bytes,
        settings=settings,
    )


@router.post(
    "/study/quiz",
    response_model=QuizResponse,
    dependencies=[Depends(ai_doc_rate_limit)],
)
async def study_quiz_endpoint(
    question_count: int = Form(default=5, ge=1, le=20),
    difficulty: QuizDifficulty = Form(default="medium"),
    question_type: QuizQuestionType = Form(default="multiple_choice"),
    output_language: SummaryLanguage = Form(default="en"),
    topic_focus: str | None = Form(default=None),
    text: str | None = Form(default=None),
    file: UploadFile | None = File(default=None),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> QuizResponse:
    """Generate validated quiz questions from PDF or study notes."""
    pdf_bytes: bytes | None = None
    file_name: str | None = None
    content_type: str | None = None
    if file is not None:
        max_bytes = settings.ai_pdf_summary_max_file_mb * 1024 * 1024
        pdf_bytes = await file.read(max_bytes + 1)
        file_name = file.filename
        content_type = file.content_type
    return await generate_study_quiz(
        db,
        current_user,
        question_count=question_count,
        difficulty=difficulty,
        question_type=question_type,
        output_language=output_language,
        topic_focus=topic_focus,
        text=text,
        file_name=file_name,
        content_type=content_type,
        pdf_bytes=pdf_bytes,
        settings=settings,
    )


@router.post(
    "/study/flashcards",
    response_model=FlashcardsResponse,
    dependencies=[Depends(ai_doc_rate_limit)],
)
async def study_flashcards_endpoint(
    card_count: int = Form(default=8, ge=1, le=30),
    card_type: FlashcardType = Form(default="term_definition"),
    output_language: SummaryLanguage = Form(default="en"),
    text: str | None = Form(default=None),
    file: UploadFile | None = File(default=None),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> FlashcardsResponse:
    """Generate validated, deduplicated flashcards from PDF or study notes."""
    pdf_bytes: bytes | None = None
    file_name: str | None = None
    content_type: str | None = None
    if file is not None:
        max_bytes = settings.ai_pdf_summary_max_file_mb * 1024 * 1024
        pdf_bytes = await file.read(max_bytes + 1)
        file_name = file.filename
        content_type = file.content_type
    return await generate_flashcards(
        db,
        current_user,
        card_count=card_count,
        card_type=card_type,
        output_language=output_language,
        text=text,
        file_name=file_name,
        content_type=content_type,
        pdf_bytes=pdf_bytes,
        settings=settings,
    )


@router.post(
    "/study/assignment-help",
    response_model=AssignmentHelpResponse,
    dependencies=[Depends(ai_doc_rate_limit)],
)
async def assignment_helper_endpoint(
    mode: AssignmentMode = Form(default="explain_question"),
    education_level: EducationLevel = Form(default="undergraduate"),
    output_language: SummaryLanguage = Form(default="en"),
    subject: str | None = Form(default=None),
    question_text: str | None = Form(default=None),
    user_draft: str | None = Form(default=None),
    file: UploadFile | None = File(default=None),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> AssignmentHelpResponse:
    """Provide guided learning assistance for an assignment without inventing citations."""
    pdf_bytes: bytes | None = None
    file_name: str | None = None
    content_type: str | None = None
    if file is not None:
        max_bytes = settings.ai_pdf_summary_max_file_mb * 1024 * 1024
        pdf_bytes = await file.read(max_bytes + 1)
        file_name = file.filename
        content_type = file.content_type
    return await run_assignment_helper(
        db,
        current_user,
        mode=mode,
        education_level=education_level,
        output_language=output_language,
        subject=subject,
        question_text=question_text,
        user_draft=user_draft,
        file_name=file_name,
        content_type=content_type,
        pdf_bytes=pdf_bytes,
        settings=settings,
    )


@router.post(
    "/simplify",
    response_model=DocumentSimplifyResponse,
    dependencies=[Depends(ai_doc_rate_limit)],
)
async def simplify_document_endpoint(
    simplification_level: SimplificationLevel = Form(default="simple_language"),
    output_language: SummaryLanguage = Form(default="en"),
    text: str | None = Form(default=None),
    file: UploadFile | None = File(default=None),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> DocumentSimplifyResponse:
    """Simplify complex text or PDF content while preserving meaning, numbers, and warnings."""
    pdf_bytes: bytes | None = None
    file_name: str | None = None
    content_type: str | None = None
    if file is not None:
        max_bytes = settings.ai_pdf_summary_max_file_mb * 1024 * 1024
        pdf_bytes = await file.read(max_bytes + 1)
        file_name = file.filename
        content_type = file.content_type
    return await simplify_document(
        db,
        current_user,
        simplification_level=simplification_level,
        output_language=output_language,
        text=text,
        file_name=file_name,
        content_type=content_type,
        pdf_bytes=pdf_bytes,
        settings=settings,
    )


@router.post(
    "/translate",
    response_model=DocumentTranslateResponse,
    dependencies=[Depends(ai_doc_rate_limit)],
)
async def translate_document_endpoint(
    source_language: str = Form(default="auto"),
    target_language: SummaryLanguage = Form(default="en"),
    formality: TranslationFormality = Form(default="neutral"),
    preserve_terms: bool = Form(default=True),
    preserve_structure: bool = Form(default=True),
    custom_instruction: str | None = Form(default=None),
    text: str | None = Form(default=None),
    file: UploadFile | None = File(default=None),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> DocumentTranslateResponse:
    """Translate PDF or pasted text using chunk-aware processing."""
    pdf_bytes: bytes | None = None
    file_name: str | None = None
    content_type: str | None = None
    if file is not None:
        max_bytes = settings.ai_pdf_summary_max_file_mb * 1024 * 1024
        pdf_bytes = await file.read(max_bytes + 1)
        file_name = file.filename
        content_type = file.content_type
    return await translate_document(
        db,
        current_user,
        source_language=source_language,
        target_language=target_language,
        formality=formality,
        preserve_terms=preserve_terms,
        preserve_structure=preserve_structure,
        custom_instruction=custom_instruction,
        text=text,
        file_name=file_name,
        content_type=content_type,
        pdf_bytes=pdf_bytes,
        settings=settings,
    )


@router.post(
    "/meeting-summary",
    response_model=MeetingSummaryResponse,
    dependencies=[Depends(ai_doc_rate_limit)],
)
async def meeting_summary_endpoint(
    meeting_title: str = Form(default="Meeting Notes"),
    meeting_date: str | None = Form(default=None),
    participants: str | None = Form(default=None),
    context_note: str | None = Form(default=None),
    output_language: SummaryLanguage = Form(default="en"),
    transcript_text: str | None = Form(default=None),
    file: UploadFile | None = File(default=None),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> MeetingSummaryResponse:
    """Convert a pasted meeting transcript or uploaded document into structured minutes."""
    pdf_bytes: bytes | None = None
    file_name: str | None = None
    content_type: str | None = None
    if file is not None:
        max_bytes = settings.ai_pdf_summary_max_file_mb * 1024 * 1024
        pdf_bytes = await file.read(max_bytes + 1)
        file_name = file.filename
        content_type = file.content_type
    return await summarize_meeting(
        db,
        current_user,
        meeting_title=meeting_title,
        meeting_date=meeting_date,
        participants=participants,
        context_note=context_note,
        output_language=output_language,
        transcript_text=transcript_text,
        file_name=file_name,
        content_type=content_type,
        pdf_bytes=pdf_bytes,
        settings=settings,
    )


@router.post(
    "/invoice/assist",
    response_model=InvoiceAssistResponse,
    dependencies=[Depends(ai_doc_rate_limit)],
)
async def invoice_assist_endpoint(
    payload: InvoiceAssistRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> InvoiceAssistResponse:
    """Optional wording assistant for invoices (never performs financial calculations)."""
    return await run_invoice_assist(
        db,
        current_user,
        payload=payload,
        settings=settings,
    )

