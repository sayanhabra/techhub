"""Pydantic v2 schemas for AI Document Lab catalog and PDF Summary."""

from datetime import datetime
from typing import Literal

from pydantic import Field

from app.shared.schemas import APIModel

DocumentLabAvailability = Literal["available", "coming_soon", "disabled", "maintenance"]
SummaryMode = Literal["short", "detailed", "bullet_points", "key_takeaways"]
SummaryLanguage = Literal["en", "bn", "hi"]
DocumentJobStatus = Literal["queued", "processing", "completed", "failed"]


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

