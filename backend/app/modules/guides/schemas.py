"""Recovery Assistant guide schemas."""

import uuid
from datetime import datetime
from typing import Literal

from pydantic import Field

from app.shared.schemas import APIModel


class GuideStep(APIModel):
    step_number: int = Field(ge=1)
    title: str = Field(min_length=2, max_length=140)
    instruction: str = Field(min_length=2, max_length=2000)
    android_settings_action: str | None = None


class RecoveryGuideOut(APIModel):
    id: uuid.UUID
    slug: str
    platform: str
    title: str
    summary: str
    disclaimer: str
    steps_json: list[GuideStep]
    android_min_sdk: int
    sort_order: int
    updated_at: datetime


class RecoveryGuideCreate(APIModel):
    slug: str = Field(min_length=2, max_length=100, pattern=r"^[a-z0-9-]+$")
    platform: Literal["whatsapp", "instagram", "snapchat", "android"]
    title: str = Field(min_length=3, max_length=160)
    summary: str = Field(min_length=5, max_length=2000)
    disclaimer: str = Field(
        default=(
            "TechHub+ provides official educational instructions only and cannot recover "
            "permanently deleted or encrypted data."
        ),
        min_length=10,
        max_length=1000,
    )
    steps_json: list[GuideStep] = Field(min_length=1)
    android_min_sdk: int = Field(default=26, ge=21, le=40)
    is_published: bool = True
    sort_order: int = 0
