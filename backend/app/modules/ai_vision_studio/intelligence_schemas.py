"""Strict Pydantic v2 schemas for Phase 16.3 AI Vision Intelligence tools."""

from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


class _StrictModel(BaseModel):
    model_config = ConfigDict(frozen=True, extra="forbid", str_strip_whitespace=True)


class ImageAnalyzerOutput(_StrictModel):
    main_description: str = Field(min_length=1, max_length=1200)
    visible_objects: list[str] = Field(default_factory=list, max_length=20)
    scene_description: str = Field(min_length=1, max_length=800)
    visual_characteristics: list[str] = Field(default_factory=list, max_length=10)
    visible_text: str | None = Field(default=None, max_length=2000)
    observations: list[str] = Field(default_factory=list, max_length=8)
    limitations: str | None = Field(default=None, max_length=500)


class ImageCaptionOutput(_StrictModel):
    primary_caption: str = Field(min_length=1, max_length=600)
    suggestions: list[str] = Field(default_factory=list, max_length=5)
    style: Literal["short", "detailed", "social", "creative", "professional"] = "short"
    language: Literal["en", "bn", "hi"] = "en"


class ImageQaOutput(_StrictModel):
    answer: str = Field(min_length=1, max_length=1500)
    visual_evidence: list[str] = Field(default_factory=list, max_length=8)
    uncertainty_note: str | None = Field(default=None, max_length=500)


class SceneObjectItem(_StrictModel):
    name: str = Field(min_length=1, max_length=120)
    approximate_count: str | None = Field(default=None, max_length=40)
    relationships: list[str] = Field(default_factory=list, max_length=6)


class SceneObjectOutput(_StrictModel):
    scene_type: str = Field(min_length=1, max_length=160)
    objects: list[SceneObjectItem] = Field(default_factory=list, max_length=25)
    colors: list[str] = Field(default_factory=list, max_length=12)
    visual_arrangement: str = Field(min_length=1, max_length=800)
    limitations: str | None = Field(default=None, max_length=500)


VisionIntelligencePayload = (
    ImageAnalyzerOutput | ImageCaptionOutput | ImageQaOutput | SceneObjectOutput
)


class VisionIntelligenceResponse(_StrictModel):
    tool_id: str
    language: Literal["en", "bn", "hi"] = "en"
    provider: str
    model: str
    is_mock: bool = False
    credits_used: int = Field(ge=0)
    remaining_credits: int = Field(ge=0)
    prompt_tokens: int | None = None
    completion_tokens: int | None = None
    data: VisionIntelligencePayload
