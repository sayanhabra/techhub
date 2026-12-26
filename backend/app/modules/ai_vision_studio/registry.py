"""Typed 20-tool placeholder registry for AI Vision Studio (Phase 16.1)."""

from .pricing import VISION_PRICING_REGISTRY
from .schemas import (
    VisionAvailability,
    VisionCapability,
    VisionCatalogResponse,
    VisionCategory,
    VisionToolSpec,
    VisionUploadConstraints,
)
from .security import DEFAULT_UPLOAD_POLICY

VISION_TOOL_REGISTRY: tuple[VisionToolSpec, ...] = (
    # 1. Image Intelligence (4)
    VisionToolSpec(
        id="scene_explainer",
        category=VisionCategory.IMAGE_INTELLIGENCE,
        capability=VisionCapability.ANALYSIS,
        provider_class="multimodal_vision",
        estimated_credits=2,
        featured=True,
    ),
    VisionToolSpec(
        id="object_detector",
        category=VisionCategory.IMAGE_INTELLIGENCE,
        capability=VisionCapability.ANALYSIS,
        provider_class="multimodal_vision",
        estimated_credits=2,
    ),
    VisionToolSpec(
        id="color_palette_extractor",
        category=VisionCategory.IMAGE_INTELLIGENCE,
        capability=VisionCapability.ANALYSIS,
        provider_class="local_processing",
        estimated_credits=0,
    ),
    VisionToolSpec(
        id="quality_inspector",
        category=VisionCategory.IMAGE_INTELLIGENCE,
        capability=VisionCapability.ANALYSIS,
        provider_class="multimodal_vision",
        estimated_credits=1,
    ),
    # 2. OCR & Text Intelligence (4)
    VisionToolSpec(
        id="smart_ocr",
        category=VisionCategory.OCR_TEXT,
        capability=VisionCapability.OCR,
        provider_class="multimodal_vision",
        estimated_credits=2,
        featured=True,
    ),
    VisionToolSpec(
        id="handwriting_reader",
        category=VisionCategory.OCR_TEXT,
        capability=VisionCapability.OCR,
        provider_class="multimodal_vision",
        estimated_credits=2,
    ),
    VisionToolSpec(
        id="receipt_scanner",
        category=VisionCategory.OCR_TEXT,
        capability=VisionCapability.OCR,
        provider_class="multimodal_vision",
        estimated_credits=2,
    ),
    VisionToolSpec(
        id="table_extractor",
        category=VisionCategory.OCR_TEXT,
        capability=VisionCapability.OCR,
        provider_class="multimodal_vision",
        estimated_credits=3,
    ),
    # 3. Business & E-commerce (4)
    VisionToolSpec(
        id="product_photo_enhancer",
        category=VisionCategory.BUSINESS_ECOMMERCE,
        capability=VisionCapability.TRANSFORMATION,
        provider_class="image_editing",
        estimated_credits=3,
        featured=True,
    ),
    VisionToolSpec(
        id="product_listing_vision",
        category=VisionCategory.BUSINESS_ECOMMERCE,
        capability=VisionCapability.ANALYSIS,
        provider_class="multimodal_vision",
        estimated_credits=2,
    ),
    VisionToolSpec(
        id="background_remover",
        category=VisionCategory.BUSINESS_ECOMMERCE,
        capability=VisionCapability.TRANSFORMATION,
        provider_class="image_editing",
        estimated_credits=2,
    ),
    VisionToolSpec(
        id="brand_asset_checker",
        category=VisionCategory.BUSINESS_ECOMMERCE,
        capability=VisionCapability.ANALYSIS,
        provider_class="multimodal_vision",
        estimated_credits=2,
    ),
    # 4. AI Photo Studio (4)
    VisionToolSpec(
        id="portrait_retoucher",
        category=VisionCategory.AI_PHOTO_STUDIO,
        capability=VisionCapability.EDITING,
        provider_class="image_editing",
        estimated_credits=3,
    ),
    VisionToolSpec(
        id="lighting_fixer",
        category=VisionCategory.AI_PHOTO_STUDIO,
        capability=VisionCapability.EDITING,
        provider_class="image_editing",
        estimated_credits=2,
    ),
    VisionToolSpec(
        id="style_transfer",
        category=VisionCategory.AI_PHOTO_STUDIO,
        capability=VisionCapability.GENERATION,
        provider_class="image_generation",
        estimated_credits=4,
    ),
    VisionToolSpec(
        id="image_upscaler",
        category=VisionCategory.AI_PHOTO_STUDIO,
        capability=VisionCapability.TRANSFORMATION,
        provider_class="image_editing",
        estimated_credits=3,
    ),
    # 5. Creative & Accessibility (4)
    VisionToolSpec(
        id="alt_text_generator",
        category=VisionCategory.CREATIVE_ACCESSIBILITY,
        capability=VisionCapability.ANALYSIS,
        provider_class="multimodal_vision",
        estimated_credits=1,
        featured=True,
    ),
    VisionToolSpec(
        id="image_caption_studio",
        category=VisionCategory.CREATIVE_ACCESSIBILITY,
        capability=VisionCapability.ANALYSIS,
        provider_class="multimodal_vision",
        estimated_credits=1,
    ),
    VisionToolSpec(
        id="social_crop_advisor",
        category=VisionCategory.CREATIVE_ACCESSIBILITY,
        capability=VisionCapability.ANALYSIS,
        provider_class="local_processing",
        estimated_credits=0,
    ),
    VisionToolSpec(
        id="visual_translator",
        category=VisionCategory.CREATIVE_ACCESSIBILITY,
        capability=VisionCapability.OCR,
        provider_class="multimodal_vision",
        estimated_credits=2,
    ),
)


_UNAVAILABLE_TOOL_IDS: frozenset[str] = frozenset(
    {
        "portrait_retoucher",
        "style_transfer",
        "image_upscaler",
    }
)


def build_vision_catalog() -> VisionCatalogResponse:
    """Return the 20-tool catalog with authoritative server-side pricing and availability."""
    return VisionCatalogResponse(
        upload_constraints=VisionUploadConstraints(
            allowed_mime_types=DEFAULT_UPLOAD_POLICY.allowed_mime_types,
            max_upload_bytes=DEFAULT_UPLOAD_POLICY.max_upload_bytes,
            max_image_dimension=DEFAULT_UPLOAD_POLICY.max_image_dimension,
            strip_metadata_on_upload=DEFAULT_UPLOAD_POLICY.strip_metadata_on_upload,
        ),
        tools=tuple(
            tool.model_copy(
                update={
                    "availability": (
                        VisionAvailability.COMING_SOON
                        if tool.id in _UNAVAILABLE_TOOL_IDS
                        else VisionAvailability.AVAILABLE
                    ),
                    "estimated_credits": (
                        VISION_PRICING_REGISTRY[tool.id].base_credits
                        if tool.id in VISION_PRICING_REGISTRY
                        else tool.estimated_credits
                    ),
                }
            )
            for tool in VISION_TOOL_REGISTRY
        ),
    )
