"""Strict contracts for Phase 16.6 AI Photo Studio (honest provider status)."""

from enum import StrEnum
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


class _StrictStudioModel(BaseModel):
    model_config = ConfigDict(frozen=True, extra="forbid", str_strip_whitespace=True)


class StudioCapabilityStatus(StrEnum):
    LOCAL_ONLY = "local_only"
    AVAILABLE = "available"
    PROVIDER_NOT_CONFIGURED = "provider_not_configured"


class BackgroundStylePreset(StrEnum):
    PRODUCT = "product"
    STUDIO = "studio"
    NATURE = "nature"
    MINIMAL = "minimal"
    CUSTOM = "custom"


class PhotoRestylePreset(StrEnum):
    PROFESSIONAL_STUDIO = "professional_studio"
    ARTISTIC_ILLUSTRATION = "artistic_illustration"
    CINEMATIC = "cinematic"
    VINTAGE = "vintage"
    MINIMALIST = "minimalist"
    SOCIAL_AESTHETIC = "social_aesthetic"


class StudioToolStatus(_StrictStudioModel):
    tool_id: str
    status: StudioCapabilityStatus
    execution: Literal["local", "generative"]
    estimated_credits: int = Field(ge=0)
    note: str


class StudioCapabilitiesResponse(_StrictStudioModel):
    module: str = "ai_photo_studio"
    generative_provider_configured: bool = False
    max_output_count: int = 1
    max_output_dimension: int = 1024
    tools: tuple[StudioToolStatus, ...]
