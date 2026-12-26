"""Pydantic contracts for AI Vision Studio (Phase 16.1 foundation)."""

from enum import StrEnum

from pydantic import BaseModel, ConfigDict, Field


class VisionCategory(StrEnum):
    IMAGE_INTELLIGENCE = "image_intelligence"
    OCR_TEXT = "ocr_text"
    BUSINESS_ECOMMERCE = "business_ecommerce"
    AI_PHOTO_STUDIO = "ai_photo_studio"
    CREATIVE_ACCESSIBILITY = "creative_accessibility"


class VisionCapability(StrEnum):
    ANALYSIS = "analysis"
    OCR = "ocr"
    TRANSFORMATION = "transformation"
    GENERATION = "generation"
    EDITING = "editing"


class VisionAvailability(StrEnum):
    COMING_SOON = "coming_soon"
    AVAILABLE = "available"


class VisionUploadConstraints(BaseModel):
    model_config = ConfigDict(frozen=True, extra="forbid")

    allowed_mime_types: tuple[str, ...]
    max_upload_bytes: int = Field(gt=0)
    max_image_dimension: int = Field(gt=0)
    strip_metadata_on_upload: bool = True


class VisionToolSpec(BaseModel):
    model_config = ConfigDict(frozen=True, extra="forbid")

    id: str = Field(min_length=1, max_length=64)
    category: VisionCategory
    capability: VisionCapability
    provider_class: str = Field(min_length=1, max_length=64)
    estimated_credits: int = Field(ge=0)
    featured: bool = False
    availability: VisionAvailability = VisionAvailability.COMING_SOON


class VisionCatalogResponse(BaseModel):
    model_config = ConfigDict(frozen=True, extra="forbid")

    module: str = "ai_vision_studio"
    schema_version: str = "v1"
    upload_constraints: VisionUploadConstraints
    tools: tuple[VisionToolSpec, ...]


class VisionBaseResponse(BaseModel):
    model_config = ConfigDict(frozen=True, extra="forbid")

    tool_id: str
    language: str = "en"
    provider: str
    model: str
    credits_used: int = Field(ge=0)
    remaining_credits: int = Field(ge=0)


class VisionAnalysisResponse(VisionBaseResponse):
    summary: str
    labels: tuple[str, ...] = ()
    confidence_note: str | None = None


class VisionOcrResponse(VisionBaseResponse):
    extracted_text: str
    detected_language: str | None = None
    blocks: tuple[str, ...] = ()


class VisionTransformResponse(VisionBaseResponse):
    output_mime_type: str
    output_width: int = Field(gt=0)
    output_height: int = Field(gt=0)
    output_size_bytes: int = Field(gt=0)


class VisionGenerationResponse(VisionTransformResponse):
    prompt_revised: str | None = None


class VisionEditResponse(VisionTransformResponse):
    edit_summary: str | None = None
