"""Authoritative AI Document Lab catalog definitions (4 categories, 15 planned tools)."""

from dataclasses import dataclass

from app.modules.ai_document_lab.schemas import DocumentLabAvailability

MODULE_FLAG_KEY = "ai_document_lab_enabled"
CATALOG_VERSION = "14.10.0"


@dataclass(frozen=True)
class DocumentLabCategoryDef:
    category_id: str
    title_key: str
    description_key: str
    icon_name: str
    accent_hex: str
    sort_order: int


@dataclass(frozen=True)
class DocumentLabToolDef:
    tool_id: str
    category_id: str
    title_key: str
    description_key: str
    icon_name: str
    feature_flag_key: str
    default_availability: DocumentLabAvailability
    is_premium: bool
    requires_auth: bool
    credit_config_ref: str
    sort_order: int
    route_id: str | None = None


DOCUMENT_LAB_CATEGORIES: tuple[DocumentLabCategoryDef, ...] = (
    DocumentLabCategoryDef(
        category_id="pdf_intelligence",
        title_key="aiDocLabCatPdfTitle",
        description_key="aiDocLabCatPdfDesc",
        icon_name="ai_document_assistant",
        accent_hex="#243B80",
        sort_order=10,
    ),
    DocumentLabCategoryDef(
        category_id="resume_career",
        title_key="aiDocLabCatCareerTitle",
        description_key="aiDocLabCatCareerDesc",
        icon_name="work_outline",
        accent_hex="#14B8A6",
        sort_order=20,
    ),
    DocumentLabCategoryDef(
        category_id="study_learning",
        title_key="aiDocLabCatStudyTitle",
        description_key="aiDocLabCatStudyDesc",
        icon_name="school_outlined",
        accent_hex="#4263EB",
        sort_order=30,
    ),
    DocumentLabCategoryDef(
        category_id="business_documents",
        title_key="aiDocLabCatBusinessTitle",
        description_key="aiDocLabCatBusinessDesc",
        icon_name="business_center_outlined",
        accent_hex="#F59E0B",
        sort_order=40,
    ),
)

# Phase 14.10: All 15 AI Document Lab tools are implemented and available.
DOCUMENT_LAB_TOOLS: tuple[DocumentLabToolDef, ...] = (
    # 1. PDF Intelligence (3 tools)
    DocumentLabToolDef(
        tool_id="ai-doc-pdf-summary",
        category_id="pdf_intelligence",
        title_key="aiDocLabToolPdfSummaryTitle",
        description_key="aiDocLabToolPdfSummaryDesc",
        icon_name="ai_summarizer",
        feature_flag_key="ai_doc_pdf_summary_enabled",
        default_availability="available",
        is_premium=False,
        requires_auth=True,
        credit_config_ref="ai_document.pdf_summary",
        sort_order=10,
        route_id="/ai-document-lab/pdf-summary",
    ),
    DocumentLabToolDef(
        tool_id="ai-doc-chat-pdf",
        category_id="pdf_intelligence",
        title_key="aiDocLabToolChatPdfTitle",
        description_key="aiDocLabToolChatPdfDesc",
        icon_name="ai_document_assistant",
        feature_flag_key="ai_doc_chat_pdf_enabled",
        default_availability="available",
        is_premium=True,
        requires_auth=True,
        credit_config_ref="ai_document.chat_pdf",
        sort_order=20,
        route_id="/ai-document-lab/chat-pdf",
    ),
    DocumentLabToolDef(
        tool_id="ai-doc-key-points",
        category_id="pdf_intelligence",
        title_key="aiDocLabToolKeyPointsTitle",
        description_key="aiDocLabToolKeyPointsDesc",
        icon_name="checklist",
        feature_flag_key="ai_doc_key_points_enabled",
        default_availability="available",
        is_premium=False,
        requires_auth=True,
        credit_config_ref="ai_document.key_points",
        sort_order=30,
        route_id="/ai-document-lab/key-points",
    ),
    # 2. Resume & Career (4 tools)
    DocumentLabToolDef(
        tool_id="ai-doc-resume-builder",
        category_id="resume_career",
        title_key="aiDocLabToolResumeBuilderTitle",
        description_key="aiDocLabToolResumeBuilderDesc",
        icon_name="badge_outlined",
        feature_flag_key="ai_doc_resume_builder_enabled",
        default_availability="available",
        is_premium=False,
        requires_auth=True,
        credit_config_ref="ai_document.resume_builder",
        sort_order=10,
        route_id="/ai-document-lab/resume-builder",
    ),
    DocumentLabToolDef(
        tool_id="ai-doc-resume-analyzer",
        category_id="resume_career",
        title_key="aiDocLabToolResumeAnalyzerTitle",
        description_key="aiDocLabToolResumeAnalyzerDesc",
        icon_name="analytics_outlined",
        feature_flag_key="ai_doc_resume_analyzer_enabled",
        default_availability="available",
        is_premium=True,
        requires_auth=True,
        credit_config_ref="ai_document.resume_analyzer",
        sort_order=20,
        route_id="/ai-document-lab/resume-analyzer",
    ),
    DocumentLabToolDef(
        tool_id="ai-doc-job-matcher",
        category_id="resume_career",
        title_key="aiDocLabToolJobMatcherTitle",
        description_key="aiDocLabToolJobMatcherDesc",
        icon_name="compare_arrows",
        feature_flag_key="ai_doc_job_matcher_enabled",
        default_availability="available",
        is_premium=True,
        requires_auth=True,
        credit_config_ref="ai_document.job_matcher",
        sort_order=30,
        route_id="/ai-document-lab/job-matcher",
    ),
    DocumentLabToolDef(
        tool_id="ai-doc-cover-letter",
        category_id="resume_career",
        title_key="aiDocLabToolCoverLetterTitle",
        description_key="aiDocLabToolCoverLetterDesc",
        icon_name="ai_writing",
        feature_flag_key="ai_doc_cover_letter_enabled",
        default_availability="available",
        is_premium=False,
        requires_auth=True,
        credit_config_ref="ai_document.cover_letter",
        sort_order=40,
        route_id="/ai-document-lab/cover-letter",
    ),
    # 3. Study & Learning (4 tools)
    DocumentLabToolDef(
        tool_id="ai-doc-notes-generator",
        category_id="study_learning",
        title_key="aiDocLabToolNotesGenTitle",
        description_key="aiDocLabToolNotesGenDesc",
        icon_name="edit_note",
        feature_flag_key="ai_doc_notes_generator_enabled",
        default_availability="available",
        is_premium=False,
        requires_auth=True,
        credit_config_ref="ai_document.notes_generator",
        sort_order=10,
        route_id="/ai-document-lab/study-notes",
    ),
    DocumentLabToolDef(
        tool_id="ai-doc-notes-to-quiz",
        category_id="study_learning",
        title_key="aiDocLabToolQuizTitle",
        description_key="aiDocLabToolQuizDesc",
        icon_name="quiz_outlined",
        feature_flag_key="ai_doc_notes_to_quiz_enabled",
        default_availability="available",
        is_premium=False,
        requires_auth=True,
        credit_config_ref="ai_document.notes_to_quiz",
        sort_order=20,
        route_id="/ai-document-lab/notes-to-quiz",
    ),
    DocumentLabToolDef(
        tool_id="ai-doc-flashcards",
        category_id="study_learning",
        title_key="aiDocLabToolFlashcardsTitle",
        description_key="aiDocLabToolFlashcardsDesc",
        icon_name="style_outlined",
        feature_flag_key="ai_doc_flashcards_enabled",
        default_availability="available",
        is_premium=False,
        requires_auth=True,
        credit_config_ref="ai_document.flashcards",
        sort_order=30,
        route_id="/ai-document-lab/flashcards",
    ),
    DocumentLabToolDef(
        tool_id="ai-doc-assignment-helper",
        category_id="study_learning",
        title_key="aiDocLabToolAssignmentTitle",
        description_key="aiDocLabToolAssignmentDesc",
        icon_name="ai_assistant",
        feature_flag_key="ai_doc_assignment_helper_enabled",
        default_availability="available",
        is_premium=True,
        requires_auth=True,
        credit_config_ref="ai_document.assignment_helper",
        sort_order=40,
        route_id="/ai-document-lab/assignment-helper",
    ),
    # 4. Business Documents (4 tools)
    DocumentLabToolDef(
        tool_id="ai-doc-translator",
        category_id="business_documents",
        title_key="aiDocLabToolTranslatorTitle",
        description_key="aiDocLabToolTranslatorDesc",
        icon_name="ai_translation",
        feature_flag_key="ai_doc_translator_enabled",
        default_availability="available",
        is_premium=False,
        requires_auth=True,
        credit_config_ref="ai_document.translator",
        sort_order=10,
        route_id="/ai-document-lab/translator",
    ),
    DocumentLabToolDef(
        tool_id="ai-doc-meeting-summary",
        category_id="business_documents",
        title_key="aiDocLabToolMeetingSummaryTitle",
        description_key="aiDocLabToolMeetingSummaryDesc",
        icon_name="groups_outlined",
        feature_flag_key="ai_doc_meeting_summary_enabled",
        default_availability="available",
        is_premium=True,
        requires_auth=True,
        credit_config_ref="ai_document.meeting_summary",
        sort_order=20,
        route_id="/ai-document-lab/meeting-summary",
    ),
    DocumentLabToolDef(
        tool_id="ai-doc-simplifier",
        category_id="business_documents",
        title_key="aiDocLabToolSimplifierTitle",
        description_key="aiDocLabToolSimplifierDesc",
        icon_name="auto_fix_high_outlined",
        feature_flag_key="ai_doc_simplifier_enabled",
        default_availability="available",
        is_premium=False,
        requires_auth=True,
        credit_config_ref="ai_document.simplifier",
        sort_order=30,
        route_id="/ai-document-lab/simplifier",
    ),
    DocumentLabToolDef(
        tool_id="ai-doc-invoice-generator",
        category_id="business_documents",
        title_key="aiDocLabToolInvoiceTitle",
        description_key="aiDocLabToolInvoiceDesc",
        icon_name="receipt_long_outlined",
        feature_flag_key="ai_doc_invoice_generator_enabled",
        default_availability="available",
        is_premium=True,
        requires_auth=True,
        credit_config_ref="ai_document.invoice_generator",
        sort_order=40,
        route_id="/ai-document-lab/invoice-generator",
    ),
)
