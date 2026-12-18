"""Recovery Assistant guide, bookmark, and reading progress schemas."""

import uuid
from datetime import datetime
from typing import Any, Literal

from pydantic import Field

from app.shared.schemas import APIModel

GuidePlatformLiteral = Literal[
    "whatsapp",
    "google_drive",
    "photos",
    "android",
    "account",
    "files",
    "backup",
    "privacy",
    "instagram",
    "snapchat",
]

GuideDifficultyLiteral = Literal["beginner", "intermediate", "advanced"]


class GuideStep(APIModel):
    step_number: int = Field(ge=1)
    title: str = Field(min_length=2, max_length=140)
    instruction: str = Field(min_length=2, max_length=2000)
    android_settings_action: str | None = None


class GuideTranslationPayload(APIModel):
    title: str = Field(min_length=3, max_length=160)
    summary: str = Field(min_length=5, max_length=2000)
    disclaimer: str = Field(min_length=10, max_length=1000)
    category_name: str | None = Field(default=None, max_length=100)
    steps_json: list[GuideStep] = Field(min_length=1)
    warnings_json: list[str] = Field(default_factory=list)
    prerequisites_json: list[str] = Field(default_factory=list)


class RecoveryGuideOut(APIModel):
    id: uuid.UUID
    slug: str
    platform: str
    category_slug: str = "android-data-recovery"
    category_name: str = "Android Data Recovery"
    title: str
    summary: str
    disclaimer: str
    difficulty: str = "beginner"
    estimated_read_minutes: int = 4
    is_featured: bool = False
    cover_image_ref: str | None = None
    steps_json: list[GuideStep]
    warnings_json: list[str] = Field(default_factory=list)
    prerequisites_json: list[str] = Field(default_factory=list)
    related_slugs_json: list[str] = Field(default_factory=list)
    android_min_sdk: int
    sort_order: int
    requested_language: str = "en"
    actual_language: str = "en"
    is_fallback_language: bool = False
    available_languages: list[str] = Field(default_factory=lambda: ["en"])
    updated_at: datetime


class GuideCategoryOut(APIModel):
    slug: str
    name: str
    guide_count: int


class GuideBookmarkOut(APIModel):
    id: uuid.UUID
    guide_slug: str
    created_at: datetime


class GuideProgressOut(APIModel):
    guide_slug: str
    completed_steps: list[int]
    updated_at: datetime


class GuideProgressUpdateRequest(APIModel):
    completed_steps: list[int] = Field(default_factory=list, max_length=100)


class RecoveryGuideCreate(APIModel):
    slug: str = Field(min_length=2, max_length=100, pattern=r"^[a-z0-9-]+$")
    platform: GuidePlatformLiteral
    category_slug: str = Field(
        default="android-data-recovery",
        min_length=2,
        max_length=64,
        pattern=r"^[a-z0-9-]+$",
    )
    category_name: str = Field(default="Android Data Recovery", min_length=2, max_length=100)
    title: str = Field(min_length=3, max_length=160)
    summary: str = Field(min_length=5, max_length=2000)
    disclaimer: str = Field(
        default=(
            "TechHub+ provides official educational instructions only and cannot guarantee "
            "recovery of permanently deleted or overwritten data."
        ),
        min_length=10,
        max_length=1000,
    )
    difficulty: GuideDifficultyLiteral = "beginner"
    estimated_read_minutes: int = Field(default=4, ge=1, le=60)
    is_featured: bool = False
    cover_image_ref: str | None = Field(default=None, max_length=255)
    default_language: str = Field(default="en", min_length=2, max_length=12)
    steps_json: list[GuideStep] = Field(min_length=1)
    warnings_json: list[str] = Field(default_factory=list)
    prerequisites_json: list[str] = Field(default_factory=list)
    related_slugs_json: list[str] = Field(default_factory=list)
    translations_json: dict[str, dict[str, Any]] = Field(default_factory=dict)
    android_min_sdk: int = Field(default=26, ge=21, le=40)
    is_published: bool = True
    sort_order: int = 0
