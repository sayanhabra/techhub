"""User profile and preference schemas."""

from datetime import datetime
from typing import Literal

from pydantic import Field

from app.shared.schemas import APIModel


class UpdateProfileRequest(APIModel):
    full_name: str = Field(min_length=2, max_length=120)


class UserPreferenceOut(APIModel):
    theme_mode: str
    language_code: str
    default_pdf_quality: str
    default_image_quality: int
    notifications_enabled: bool
    analytics_opt_in: bool
    updated_at: datetime


class UpdatePreferencesRequest(APIModel):
    theme_mode: Literal["system", "light", "dark"] | None = None
    language_code: str | None = Field(default=None, min_length=2, max_length=12)
    default_pdf_quality: Literal["low", "balanced", "high"] | None = None
    default_image_quality: int | None = Field(default=None, ge=10, le=100)
    notifications_enabled: bool | None = None
    analytics_opt_in: bool | None = None
