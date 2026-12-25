"""Pydantic v2 schemas for AI Document Lab catalog and PDF Summary."""

from datetime import datetime
from typing import Literal

from pydantic import Field

from app.shared.schemas import APIModel

DocumentLabAvailability = Literal["available", "coming_soon", "disabled", "maintenance"]
SummaryMode = Literal["short", "detailed", "bullet_points", "key_takeaways"]
SummaryLanguage = Literal["en", "bn", "hi"]
DocumentJobStatus = Literal["queued", "processing", "completed", "failed"]
ChatSessionStatus = Literal["ready", "expired"]
ChatMessageRole = Literal["user", "assistant"]
RetrievalMode = Literal["lexical_keyword"]
ExtractionMode = Literal[
    "key_points",
    "facts_and_figures",
    "dates_and_deadlines",
    "action_items",
    "names_and_entities",
    "decisions_and_conclusions",
    "risks_and_concerns",
    "custom",
]
ExtractionInputType = Literal["pdf", "text", "document_session"]
ExtractionConfidence = Literal["explicit", "inferred", "uncertain"]
ResumeAssistAction = Literal[
    "generate_summary",
    "improve_summary",
    "improve_experience_bullets",
    "rewrite_bullets_professionally",
    "suggest_skills",
    "generate_project_description",
    "correct_grammar",
]
CoverLetterTone = Literal[
    "professional",
    "formal",
    "friendly_professional",
    "concise",
]
CoverLetterLength = Literal["short", "standard", "detailed"]
StudyNoteStyle = Literal[
    "short",
    "detailed",
    "revision",
    "bullet_points",
    "chapter_wise",
    "simple_explanation",
    "exam_prep",
]
QuizQuestionType = Literal[
    "multiple_choice",
    "true_false",
    "fill_in_blank",
    "short_answer",
]
QuizDifficulty = Literal["easy", "medium", "hard"]
FlashcardType = Literal[
    "term_definition",
    "question_answer",
    "concept_explanation",
    "vocabulary_meaning",
]
AssignmentMode = Literal[
    "explain_question",
    "break_down_problem",
    "provide_hints",
    "explain_concepts",
    "suggest_approach",
    "review_draft",
    "study_outline",
    "complete_draft",
]
EducationLevel = Literal[
    "school",
    "high_school",
    "undergraduate",
    "postgraduate",
    "general",
]
SimplificationLevel = Literal[
    "simple_language",
    "beginner_friendly",
    "student_friendly",
    "professional_plain",
    "explain_technical_terms",
    "paragraph_by_paragraph",
    "short_simplified",
]
TranslationFormality = Literal["neutral", "formal", "informal"]
InvoiceAssistAction = Literal[
    "suggest_item_description",
    "improve_invoice_notes",
    "suggest_payment_terms",
    "extract_draft_from_text",
]


class DocumentLabCategoryOut(APIModel):
    """Typed category metadata for AI Document Lab."""

    category_id: str
    title_key: str
    description_key: str
    icon_name: str
    accent_hex: str
    sort_order: int
    tool_count: int


class DocumentLabToolOut(APIModel):
    """Typed tool metadata for AI Document Lab (no hardcoded credit prices)."""

    tool_id: str
    category_id: str
    title_key: str
    description_key: str
    icon_name: str
    route_id: str | None = None
    feature_flag_key: str
    availability: DocumentLabAvailability
    is_premium: bool = False
    requires_auth: bool = True
    credit_config_ref: str
    sort_order: int


class DocumentLabFeaturesResponse(APIModel):
    """Catalog and availability payload served at GET /api/v1/ai/document/features."""

    module_enabled: bool
    module_flag_key: str = "ai_document_lab_enabled"
    version: str = "14.1.0"
    categories: list[DocumentLabCategoryOut]
    tools: list[DocumentLabToolOut]


class PdfDocumentMetadataOut(APIModel):
    """Non-sensitive metadata describing the processed PDF."""

    file_name: str
    file_size_bytes: int
    page_count: int
    extracted_chars: int
    chunks_processed: int
    is_scanned_likely: bool = False
    ocr_used: bool = False
    was_truncated: bool = False
    warnings: list[str] = Field(default_factory=list)


class SummarySectionOut(APIModel):
    """Structured summary section with optional source page references."""

    heading: str
    body: str
    page_references: list[int] = Field(default_factory=list)


class PdfSummaryUsageOut(APIModel):
    """Usage and cost-control metadata returned with a summary."""

    provider: str
    model_name: str
    is_mock: bool = False
    prompt_version: str
    input_chars: int
    output_chars: int
    estimated_cost_usd: float
    credits_charged: int
    credits_remaining: int


class PdfSummaryResponse(APIModel):
    """Complete structured response from POST /api/v1/ai/document/pdf-summary."""

    job_id: str
    status: DocumentJobStatus = "completed"
    summary_mode: SummaryMode
    output_language: SummaryLanguage
    title: str
    overview: str
    sections: list[SummarySectionOut] = Field(default_factory=list)
    key_takeaways: list[str] = Field(default_factory=list)
    page_references: list[int] = Field(default_factory=list)
    uncertainty_notes: str | None = None
    metadata: PdfDocumentMetadataOut
    usage: PdfSummaryUsageOut
    created_at: datetime


class DocumentJobOut(APIModel):
    """Job status/result payload served by GET /api/v1/ai/document/jobs/{job_id}."""

    job_id: str
    tool_id: str
    status: DocumentJobStatus
    created_at: datetime
    completed_at: datetime | None = None
    result: PdfSummaryResponse | None = None
    error_code: str | None = None
    error_message: str | None = None


class ChatSourceReferenceOut(APIModel):
    """Sanitized document source reference returned alongside an assistant answer."""

    start_page: int
    end_page: int
    page_numbers: list[int] = Field(default_factory=list)
    snippet: str


class ChatMessageOut(APIModel):
    """Single message within a Chat with PDF conversation."""

    message_id: str
    role: ChatMessageRole
    content: str
    created_at: datetime
    sources: list[ChatSourceReferenceOut] = Field(default_factory=list)
    cited_pages: list[int] = Field(default_factory=list)
    insufficient_context: bool = False
    is_mock: bool = False


class ChatSessionMetadataOut(APIModel):
    """Non-sensitive metadata for an active Chat with PDF session."""

    session_id: str
    file_name: str
    file_size_bytes: int
    page_count: int
    extracted_chars: int
    chunk_count: int
    retrieval_mode: RetrievalMode = "lexical_keyword"
    is_scanned_likely: bool = False
    ocr_used: bool = False
    was_truncated: bool = False
    warnings: list[str] = Field(default_factory=list)
    status: ChatSessionStatus = "ready"
    created_at: datetime
    expires_at: datetime


class ChatSessionCreateResponse(APIModel):
    """Response from POST /api/v1/ai/document/chat/sessions."""

    session: ChatSessionMetadataOut
    message_count: int = 0


class ChatMessageRequest(APIModel):
    """Request body for POST /api/v1/ai/document/chat/sessions/{session_id}/messages."""

    question: str = Field(..., min_length=1, max_length=4000)
    output_language: SummaryLanguage = "en"


class ChatMessageUsageOut(APIModel):
    """Usage and cost-control metadata returned with a chat answer."""

    provider: str
    model_name: str
    is_mock: bool = False
    prompt_version: str
    retrieval_mode: RetrievalMode = "lexical_keyword"
    chunks_retrieved: int
    input_chars: int
    output_chars: int
    estimated_cost_usd: float
    credits_charged: int
    credits_remaining: int


class ChatMessageResponse(APIModel):
    """Response from POST /api/v1/ai/document/chat/sessions/{session_id}/messages."""

    session_id: str
    user_message: ChatMessageOut
    assistant_message: ChatMessageOut
    usage: ChatMessageUsageOut


class ChatSessionDetailResponse(APIModel):
    """Response from GET /api/v1/ai/document/chat/sessions/{session_id}."""

    session: ChatSessionMetadataOut
    messages: list[ChatMessageOut] = Field(default_factory=list)


class ChatSessionDeleteResponse(APIModel):
    """Response from DELETE /api/v1/ai/document/chat/sessions/{session_id}."""

    session_id: str
    deleted: bool = True


class ExtractionSourceRefOut(APIModel):
    """Source reference pointing to page numbers or text excerpt."""

    label: str
    page_numbers: list[int] = Field(default_factory=list)
    excerpt: str | None = None


class ExtractedItemOut(APIModel):
    """Single structured item extracted for a specific mode/category."""

    item_id: str
    text: str
    label: str | None = None
    date_value: str | None = None
    owner: str | None = None
    is_inferred: bool = False
    confidence: ExtractionConfidence = "explicit"
    source_pages: list[int] = Field(default_factory=list)
    source_ref: ExtractionSourceRefOut | None = None


class ExtractedCategoryOut(APIModel):
    """Grouped extraction result for one requested mode."""

    mode: ExtractionMode
    title: str
    items: list[ExtractedItemOut] = Field(default_factory=list)
    is_empty: bool = False
    notes: str | None = None


class ExtractPointsSourceInfoOut(APIModel):
    """Non-sensitive metadata describing the extracted input source."""

    input_type: ExtractionInputType
    source_name: str
    file_size_bytes: int | None = None
    page_count: int = 0
    extracted_chars: int = 0
    chunks_processed: int = 0
    is_scanned_likely: bool = False
    ocr_used: bool = False
    was_truncated: bool = False
    warnings: list[str] = Field(default_factory=list)


class ExtractPointsUsageOut(APIModel):
    """Usage and cost-control metadata returned with extracted points."""

    provider: str
    model_name: str
    is_mock: bool = False
    prompt_version: str
    input_chars: int
    output_chars: int
    estimated_cost_usd: float
    credits_charged: int
    credits_remaining: int


class ExtractPointsResponse(APIModel):
    """Structured response from POST /api/v1/ai/document/extract-points."""

    job_id: str
    status: DocumentJobStatus = "completed"
    output_language: SummaryLanguage
    selected_modes: list[ExtractionMode]
    categories: list[ExtractedCategoryOut] = Field(default_factory=list)
    total_items: int = 0
    duplicates_removed: int = 0
    uncertainty_notes: str | None = None
    source: ExtractPointsSourceInfoOut
    usage: ExtractPointsUsageOut
    created_at: datetime


class ResumeAssistRequest(APIModel):
    """Explicit AI assistance request for Resume Builder."""

    action: ResumeAssistAction
    output_language: SummaryLanguage = "en"
    target_role: str | None = Field(default=None, max_length=140)
    input_text: str = Field(..., min_length=1, max_length=4000)
    context_hint: str | None = Field(default=None, max_length=800)


class ResumeAssistUsageOut(APIModel):
    """Usage metadata returned with a Resume AI suggestion."""

    provider: str
    model_name: str
    is_mock: bool = False
    prompt_version: str
    input_chars: int
    output_chars: int
    estimated_cost_usd: float
    credits_charged: int
    credits_remaining: int


class ResumeAssistResponse(APIModel):
    """Editable AI suggestion returned from POST /api/v1/ai/document/resume/assist."""

    action: ResumeAssistAction
    output_language: SummaryLanguage
    suggestion_text: str
    suggested_items: list[str] = Field(default_factory=list)
    disclaimer: str
    is_mock: bool = False
    usage: ResumeAssistUsageOut


class CareerToolUsageOut(APIModel):
    """Usage metadata shared across Resume Analyzer, Job Matcher, and Cover Letter."""

    provider: str
    model_name: str
    is_mock: bool = False
    prompt_version: str
    input_chars: int
    output_chars: int
    estimated_cost_usd: float
    credits_charged: int
    credits_remaining: int


class ResumeAnalysisSectionOut(APIModel):
    """Structured feedback for one resume dimension."""

    key: str
    title: str
    status: Literal["strong", "needs_attention", "missing"]
    feedback: str
    recommendations: list[str] = Field(default_factory=list)


class ResumeAnalysisResponse(APIModel):
    """Response from POST /api/v1/ai/document/resume/analyze."""

    source_name: str
    output_language: SummaryLanguage
    approximate_review_score: int | None = Field(default=None, ge=0, le=100)
    score_label: str
    score_methodology: str
    strengths: list[str] = Field(default_factory=list)
    improvement_opportunities: list[str] = Field(default_factory=list)
    priority_recommendations: list[str] = Field(default_factory=list)
    formatting_notes: list[str] = Field(default_factory=list)
    sections: list[ResumeAnalysisSectionOut] = Field(default_factory=list)
    disclaimer: str
    is_mock: bool = False
    usage: CareerToolUsageOut


class AssignmentHelpSectionOut(APIModel):
    """Structured explanation/outline section inside Assignment Helper output."""

    heading: str
    content: str


class AssignmentHelpResponse(APIModel):
    """Response from POST /api/v1/ai/document/study/assignment-help."""

    source_name: str
    mode: AssignmentMode
    education_level: EducationLevel
    subject: str | None = None
    output_language: SummaryLanguage
    title: str
    summary: str
    sections: list[AssignmentHelpSectionOut] = Field(default_factory=list)
    hints: list[str] = Field(default_factory=list)
    next_steps: list[str] = Field(default_factory=list)
    draft_label: str | None = None
    disclaimer: str
    is_mock: bool = False
    usage: CareerToolUsageOut


class GlossaryTermOut(APIModel):
    """Plain-language definition for a technical or domain term."""

    term: str
    explanation: str


class SimplifiedSectionOut(APIModel):
    """Original vs simplified pairing for readable comparison."""

    heading: str
    original_excerpt: str = ""
    simplified_text: str


class DocumentSimplifyResponse(APIModel):
    """Response from POST /api/v1/ai/document/simplify."""

    source_name: str
    simplification_level: SimplificationLevel
    output_language: SummaryLanguage
    title: str
    simplified_summary: str
    sections: list[SimplifiedSectionOut] = Field(default_factory=list)
    important_terms: list[str] = Field(default_factory=list)
    glossary: list[GlossaryTermOut] = Field(default_factory=list)
    preserved_warnings: list[str] = Field(default_factory=list)
    domain_limitation_note: str | None = None
    disclaimer: str
    is_mock: bool = False
    usage: CareerToolUsageOut


class TranslatedSectionOut(APIModel):
    """Paragraph/heading-aligned translation section."""

    heading: str = ""
    original_excerpt: str = ""
    translated_text: str


class DocumentTranslateResponse(APIModel):
    """Response from POST /api/v1/ai/document/translate."""

    source_name: str
    detected_source_language: str
    target_language: SummaryLanguage
    formality: TranslationFormality
    translated_text: str
    sections: list[TranslatedSectionOut] = Field(default_factory=list)
    important_terminology: list[str] = Field(default_factory=list)
    warnings: list[str] = Field(default_factory=list)
    domain_review_warning: str | None = None
    disclaimer: str
    is_mock: bool = False
    usage: CareerToolUsageOut


class MeetingActionItemOut(APIModel):
    """Structured action item distinguishing explicit vs suggested follow-ups."""

    task: str
    owner: str | None = None
    deadline: str | None = None
    is_explicit: bool = True


class MeetingSummaryResponse(APIModel):
    """Response from POST /api/v1/ai/document/meeting-summary."""

    meeting_title: str
    meeting_date: str | None = None
    output_language: SummaryLanguage
    overview: str
    discussion_topics: list[str] = Field(default_factory=list)
    key_decisions: list[str] = Field(default_factory=list)
    action_items: list[MeetingActionItemOut] = Field(default_factory=list)
    open_questions: list[str] = Field(default_factory=list)
    follow_up_items: list[str] = Field(default_factory=list)
    next_meeting_info: str | None = None
    disclaimer: str
    is_mock: bool = False
    usage: CareerToolUsageOut


class InvoiceAssistRequest(APIModel):
    """Explicit optional AI wording/extraction request for Invoice Generator."""

    action: InvoiceAssistAction
    output_language: SummaryLanguage = "en"
    input_text: str = Field(..., min_length=1, max_length=4000)


class InvoiceAssistResponse(APIModel):
    """Editable AI suggestion (never performs financial calculations)."""

    action: InvoiceAssistAction
    output_language: SummaryLanguage
    suggestion_text: str
    disclaimer: str
    is_mock: bool = False
    usage: CareerToolUsageOut


class StudyNoteSectionOut(APIModel):
    """Chapter or thematic section inside generated study notes."""

    heading: str
    content: str


class StudyNotesResponse(APIModel):
    """Response from POST /api/v1/ai/document/study/notes."""

    source_name: str
    note_style: StudyNoteStyle
    output_language: SummaryLanguage
    title: str
    overview: str
    key_concepts: list[str] = Field(default_factory=list)
    definitions: list[str] = Field(default_factory=list)
    important_facts: list[str] = Field(default_factory=list)
    examples: list[str] = Field(default_factory=list)
    sections: list[StudyNoteSectionOut] = Field(default_factory=list)
    revision_checklist: list[str] = Field(default_factory=list)
    disclaimer: str
    is_mock: bool = False
    usage: CareerToolUsageOut


class QuizQuestionOut(APIModel):
    """Validated quiz question item."""

    question_id: str
    question_type: QuizQuestionType
    question: str
    options: list[str] = Field(default_factory=list)
    correct_option_index: int | None = None
    correct_answer: str
    explanation: str = ""
    is_uncertain: bool = False


class QuizResponse(APIModel):
    """Response from POST /api/v1/ai/document/study/quiz."""

    source_name: str
    title: str
    difficulty: QuizDifficulty
    question_type: QuizQuestionType
    output_language: SummaryLanguage
    questions: list[QuizQuestionOut] = Field(default_factory=list)
    duplicates_removed: int = 0
    disclaimer: str
    is_mock: bool = False
    usage: CareerToolUsageOut


class FlashcardOut(APIModel):
    """Single validated flashcard item."""

    card_id: str
    card_type: FlashcardType
    front: str
    back: str


class FlashcardsResponse(APIModel):
    """Response from POST /api/v1/ai/document/study/flashcards."""

    source_name: str
    deck_title: str
    card_type: FlashcardType
    output_language: SummaryLanguage
    cards: list[FlashcardOut] = Field(default_factory=list)
    duplicates_removed: int = 0
    disclaimer: str
    is_mock: bool = False
    usage: CareerToolUsageOut


class JobMatchResponse(APIModel):
    """Response from POST /api/v1/ai/document/resume/match-job."""

    source_name: str
    target_role: str | None = None
    output_language: SummaryLanguage
    estimated_relevance_score: int | None = Field(default=None, ge=0, le=100)
    score_label: str
    score_methodology: str
    matching_skills: list[str] = Field(default_factory=list)
    missing_skills: list[str] = Field(default_factory=list)
    relevant_experience: list[str] = Field(default_factory=list)
    unevidenced_requirements: list[str] = Field(default_factory=list)
    supported_keywords: list[str] = Field(default_factory=list)
    suggested_improvements: list[str] = Field(default_factory=list)
    interview_prep_topics: list[str] = Field(default_factory=list)
    disclaimer: str
    is_mock: bool = False
    usage: CareerToolUsageOut


class CoverLetterRequest(APIModel):
    """Request body for POST /api/v1/ai/document/resume/cover-letter."""

    full_name: str = Field(..., min_length=1, max_length=140)
    target_job_title: str = Field(..., min_length=1, max_length=160)
    company_name: str = Field(..., min_length=1, max_length=160)
    job_description: str = Field(..., min_length=1, max_length=8000)
    relevant_skills: str = Field(default="", max_length=1500)
    experience: str = Field(default="", max_length=4000)
    resume_context: str = Field(default="", max_length=4000)
    tone: CoverLetterTone = "professional"
    output_language: SummaryLanguage = "en"
    length: CoverLetterLength = "standard"


class CoverLetterResponse(APIModel):
    """Response from POST /api/v1/ai/document/resume/cover-letter."""

    subject_line: str
    letter_text: str
    tone: CoverLetterTone
    length: CoverLetterLength
    output_language: SummaryLanguage
    disclaimer: str
    is_mock: bool = False
    usage: CareerToolUsageOut
