"""Pydantic v2 request and response schemas for DailyVibe."""

import uuid
from datetime import datetime
from typing import Literal

from pydantic import Field

from app.shared.schemas import APIModel

QuoteLanguageLiteral = Literal["en", "bn", "hi"]
QuoteToneLiteral = Literal[
    "warm",
    "inspiring",
    "reflective",
    "bold",
    "calm",
    "emotional",
    "humorous",
]
QuoteSourceTypeLiteral = Literal["seed", "editorial", "ai_generated", "community"]
QuotePublicationStatusLiteral = Literal[
    "draft",
    "pending_review",
    "approved",
    "rejected",
    "published",
    "archived",
    "flagged",
]
QuoteLengthLiteral = Literal["short", "medium", "long"]
QuoteReportReasonLiteral = Literal[
    "inappropriate",
    "misattributed",
    "spam",
    "offensive",
    "copyright",
    "other",
]


class QuoteCategoryOut(APIModel):
    id: uuid.UUID
    slug: str
    name: str
    name_en: str
    name_bn: str
    name_hi: str
    description: str | None = None
    icon_name: str
    accent_hex: str
    sort_order: int
    quote_count: int = 0


class QuoteOut(APIModel):
    id: uuid.UUID
    text: str
    language: QuoteLanguageLiteral
    category_slug: str
    category_name: str
    tone: str
    author_name: str | None = None
    source_type: str
    publication_status: str
    published_at: datetime | None = None
    created_at: datetime


class QuoteFeedResponse(APIModel):
    language: QuoteLanguageLiteral
    date_key: str
    daily_quote: QuoteOut | None = None
    items: list[QuoteOut]
    total: int
    limit: int
    offset: int
    cache_hit: bool = False


class QuoteGenerateRequest(APIModel):
    language: QuoteLanguageLiteral = "en"
    category_slug: str = Field(min_length=2, max_length=40)
    tone: QuoteToneLiteral = "inspiring"
    quote_length: QuoteLengthLiteral = "medium"
    topic_hint: str | None = Field(default=None, max_length=200)
    idempotency_key: str | None = Field(default=None, min_length=8, max_length=80)


class QuoteGenerateResponse(APIModel):
    job_id: uuid.UUID
    status: Literal["pending", "completed", "failed", "cancelled"]
    credits_charged: int = 0
    credits_remaining: int | None = None
    provider: str | None = None
    model_name: str | None = None
    moderation_status: str = "clean"
    idempotent_replay: bool = False
    quote: QuoteOut | None = None
    message: str


class BatchGenerateItem(APIModel):
    language: QuoteLanguageLiteral
    category_slug: str = Field(min_length=2, max_length=40)
    tone: QuoteToneLiteral = "inspiring"
    quote_length: QuoteLengthLiteral = "medium"
    count: int = Field(default=2, ge=1, le=10)


class BatchGenerateRequest(APIModel):
    batches: list[BatchGenerateItem] = Field(min_length=1, max_length=10)


class BatchGenerateResponse(APIModel):
    created_candidates: int
    flagged_count: int
    rejected_duplicates: int
    candidate_ids: list[uuid.UUID]


class AdminQuoteReviewRequest(APIModel):
    action: Literal["approve", "publish", "reject", "flag"]


class AdminReportOut(APIModel):
    id: uuid.UUID
    quote_id: uuid.UUID
    reporter_user_id: uuid.UUID | None = None
    reason: str
    details: str | None = None
    status: str
    created_at: datetime


class AdminReportReviewRequest(APIModel):
    status: Literal["reviewed", "resolved", "dismissed"]


class QuoteReportRequest(APIModel):
    reason: QuoteReportReasonLiteral
    details: str | None = Field(default=None, max_length=500)


class QuoteReportResponse(APIModel):
    id: uuid.UUID
    quote_id: uuid.UUID
    status: str
    created_at: datetime
    message: str = "Report submitted for review."


class QuotePreferencesOut(APIModel):
    preferred_language: QuoteLanguageLiteral = "en"
    selected_categories: list[str] = Field(default_factory=list)
    daily_notification_enabled: bool = False
    notification_hour: int = Field(default=8, ge=0, le=23)
    notification_minute: int = Field(default=0, ge=0, le=59)
