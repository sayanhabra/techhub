"""Strict Pydantic v2 schemas for Phase 16.5 Business & E-commerce Vision tools."""

from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


class _StrictCommerceModel(BaseModel):
    model_config = ConfigDict(frozen=True, extra="forbid", str_strip_whitespace=True)


class ProductDescriptionOutput(_StrictCommerceModel):
    short_description: str = Field(min_length=1, max_length=400)
    detailed_description: str = Field(min_length=1, max_length=2000)
    selling_points: list[str] = Field(default_factory=list, max_length=8)
    feature_bullets: list[str] = Field(default_factory=list, max_length=10)
    keywords: list[str] = Field(default_factory=list, max_length=12)
    visual_observations: list[str] = Field(default_factory=list, max_length=8)
    supplied_details_used: list[str] = Field(default_factory=list, max_length=10)


class ProductListingOutput(_StrictCommerceModel):
    marketplace: Literal["generic", "amazon", "flipkart", "meesho"] = "generic"
    title: str = Field(min_length=1, max_length=220)
    description: str = Field(min_length=1, max_length=2000)
    bullet_points: list[str] = Field(default_factory=list, max_length=10)
    search_keywords: list[str] = Field(default_factory=list, max_length=15)
    suggested_category: str | None = Field(default=None, max_length=160)
    suggested_tags: list[str] = Field(default_factory=list, max_length=12)
    compliance_note: str | None = Field(default=None, max_length=300)


class ProductPhotoAnalysisOutput(_StrictCommerceModel):
    background_quality: str = Field(min_length=1, max_length=300)
    lighting: str = Field(min_length=1, max_length=300)
    framing: str = Field(min_length=1, max_length=300)
    product_visibility: str = Field(min_length=1, max_length=300)
    distractions: list[str] = Field(default_factory=list, max_length=8)
    clarity: str = Field(min_length=1, max_length=300)
    improvements: list[str] = Field(default_factory=list, max_length=10)


class VisualAdCopyOutput(_StrictCommerceModel):
    platform: Literal["instagram", "facebook", "linkedin", "youtube", "whatsapp"] = "instagram"
    headline: str = Field(min_length=1, max_length=180)
    short_ad_copy: str = Field(min_length=1, max_length=600)
    promotional_caption: str = Field(min_length=1, max_length=600)
    call_to_action: str = Field(min_length=1, max_length=160)
    social_text: str = Field(min_length=1, max_length=800)
    hashtags: list[str] = Field(default_factory=list, max_length=10)


VisionCommercePayload = (
    ProductDescriptionOutput
    | ProductListingOutput
    | ProductPhotoAnalysisOutput
    | VisualAdCopyOutput
)


class VisionCommerceResponse(_StrictCommerceModel):
    tool_id: str
    language: Literal["en", "bn", "hi"] = "en"
    provider: str
    model: str
    is_mock: bool = False
    credits_used: int = Field(ge=0)
    remaining_credits: int = Field(ge=0)
    prompt_tokens: int | None = None
    completion_tokens: int | None = None
    data: VisionCommercePayload
