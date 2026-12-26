"""Strict Pydantic v2 schemas for Phase 16.7 creative & accessibility tools."""

from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


class _StrictCreativeModel(BaseModel):
    model_config = ConfigDict(frozen=True, extra="forbid", str_strip_whitespace=True)


class AltTextOutput(_StrictCreativeModel):
    short_alt_text: str = Field(min_length=1, max_length=200)
    detailed_description: str = Field(min_length=1, max_length=1000)
    decorative_recommendation: bool = False
    limitations: str | None = Field(default=None, max_length=300)


class SocialCreativeTextOutput(_StrictCreativeModel):
    creative_type: Literal[
        "instagram_post",
        "facebook_promo",
        "whatsapp_status",
        "product_announcement",
        "event_announcement",
        "poster",
    ] = "instagram_post"
    headline: str = Field(min_length=1, max_length=180)
    subheadline: str | None = Field(default=None, max_length=220)
    body_copy: str = Field(min_length=1, max_length=1000)
    call_to_action: str | None = Field(default=None, max_length=160)
    hashtags: list[str] = Field(default_factory=list, max_length=10)
    layout_tips: list[str] = Field(default_factory=list, max_length=6)
    image_generation_available: bool = False


VisionCreativePayload = AltTextOutput | SocialCreativeTextOutput


class VisionCreativeResponse(_StrictCreativeModel):
    tool_id: str
    language: Literal["en", "bn", "hi"] = "en"
    provider: str
    model: str
    is_mock: bool = False
    credits_used: int = Field(ge=0)
    remaining_credits: int = Field(ge=0)
    prompt_tokens: int | None = None
    completion_tokens: int | None = None
    data: VisionCreativePayload


class ImageGenerationRequest(_StrictCreativeModel):
    prompt: str = Field(min_length=3, max_length=1000)
    negative_prompt: str | None = Field(default=None, max_length=500)
    aspect_ratio: Literal["1:1", "4:5", "16:9", "9:16"] = "1:1"
    style: Literal["photorealistic", "minimal", "illustration", "studio", "vintage"] = "studio"
    resolution_tier: Literal["standard", "hd"] = "standard"
    count: int = Field(default=1, ge=1, le=1)
