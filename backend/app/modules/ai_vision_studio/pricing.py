"""Authoritative server-side pricing registry and limits for AI Vision Studio (Phase 16.10).

All credit pricing, resolution tiers, input limits, and entitlements live on
the server. Flutter must consume `/api/v1/ai/vision/pricing` and never hardcode
authoritative prices.
"""

from decimal import Decimal
from enum import StrEnum

from pydantic import BaseModel, Field

from app.core.exceptions import BadRequestError


class VisionExecutionMode(StrEnum):
    LOCAL_ONLY = "local_only"
    STANDARD_VISION = "standard_vision"
    OCR = "ocr"
    STRUCTURED_DOC = "structured_doc"
    IMAGE_GENERATION = "image_generation"
    IMAGE_EDITING = "image_editing"


class VisionEntitlementTier(StrEnum):
    FREE_LOCAL = "free_local"
    AI_CREDIT = "ai_credit"
    PREMIUM = "premium"


class VisionResolutionTier(StrEnum):
    STANDARD = "standard"  # 1024px max side — lowest cost for general vision
    HIGH_OCR = "high_ocr"  # 1600px max side — preserves small text readability


class VisionToolPricing(BaseModel):
    """Server-authoritative pricing & optimization limits for a single tool."""

    tool_id: str
    execution_mode: VisionExecutionMode
    entitlement_tier: VisionEntitlementTier
    base_credits: int = Field(ge=0)
    max_input_images: int = Field(default=1, ge=0, le=4)
    max_output_count: int = Field(default=1, ge=1, le=4)
    max_image_dimension: int = Field(default=1024, ge=0, le=2048)
    jpeg_quality: int = Field(default=82, ge=60, le=95)
    max_prompt_chars: int = Field(default=1200, ge=0, le=4000)
    max_output_tokens: int = Field(default=700, ge=0, le=2048)
    allowed_resolutions: tuple[VisionResolutionTier, ...] = (VisionResolutionTier.STANDARD,)
    # Clearly labeled ESTIMATE (not actual provider billed cost).
    estimated_cost_usd: Decimal = Field(default=Decimal("0.0000"), ge=0)
    prefer_local: bool = False
    note: str = ""


class VisionPricingQuote(BaseModel):
    """Calculated server-side quote for a validated request."""

    tool_id: str
    execution_mode: VisionExecutionMode
    entitlement_tier: VisionEntitlementTier
    resolution_tier: VisionResolutionTier
    image_count: int
    output_count: int
    credits_required: int
    # Estimated only — actual billed cost is reconciled separately from provider invoices.
    estimated_provider_cost_usd: Decimal
    cost_is_estimate: bool = True


class VisionPricingRegistryResponse(BaseModel):
    """Public pricing metadata consumed by Flutter clients."""

    version: str = "16.10.0"
    cost_notice: str = (
        "All estimated_cost_usd values are conservative estimates for planning "
        "and cost caps, not actual billed provider charges."
    )
    resolution_multipliers: dict[str, Decimal]
    tools: tuple[VisionToolPricing, ...]


RESOLUTION_MULTIPLIERS: dict[VisionResolutionTier, Decimal] = {
    VisionResolutionTier.STANDARD: Decimal("1.0"),
    VisionResolutionTier.HIGH_OCR: Decimal("1.5"),
}


VISION_PRICING_REGISTRY: dict[str, VisionToolPricing] = {
    # 1. Image Intelligence
    "scene_explainer": VisionToolPricing(
        tool_id="scene_explainer",
        execution_mode=VisionExecutionMode.STANDARD_VISION,
        entitlement_tier=VisionEntitlementTier.AI_CREDIT,
        base_credits=2,
        max_image_dimension=1024,
        jpeg_quality=80,
        max_output_tokens=650,
        estimated_cost_usd=Decimal("0.0012"),
    ),
    "object_detector": VisionToolPricing(
        tool_id="object_detector",
        execution_mode=VisionExecutionMode.STANDARD_VISION,
        entitlement_tier=VisionEntitlementTier.AI_CREDIT,
        base_credits=2,
        max_image_dimension=1024,
        jpeg_quality=80,
        max_output_tokens=600,
        estimated_cost_usd=Decimal("0.0012"),
    ),
    "color_palette_extractor": VisionToolPricing(
        tool_id="color_palette_extractor",
        execution_mode=VisionExecutionMode.LOCAL_ONLY,
        entitlement_tier=VisionEntitlementTier.FREE_LOCAL,
        base_credits=0,
        max_image_dimension=512,
        max_prompt_chars=0,
        max_output_tokens=0,
        estimated_cost_usd=Decimal("0.0000"),
        prefer_local=True,
        note="Deterministic local processing — zero AI API cost.",
    ),
    "quality_inspector": VisionToolPricing(
        tool_id="quality_inspector",
        execution_mode=VisionExecutionMode.STANDARD_VISION,
        entitlement_tier=VisionEntitlementTier.AI_CREDIT,
        base_credits=1,
        max_image_dimension=1024,
        jpeg_quality=82,
        max_output_tokens=500,
        estimated_cost_usd=Decimal("0.0009"),
    ),
    # 2. OCR & Text Intelligence (higher resolution + gentle compression for small text)
    "smart_ocr": VisionToolPricing(
        tool_id="smart_ocr",
        execution_mode=VisionExecutionMode.OCR,
        entitlement_tier=VisionEntitlementTier.AI_CREDIT,
        base_credits=2,
        max_image_dimension=1600,
        jpeg_quality=90,
        max_output_tokens=1000,
        allowed_resolutions=(VisionResolutionTier.STANDARD, VisionResolutionTier.HIGH_OCR),
        estimated_cost_usd=Decimal("0.0018"),
        note="Higher resolution preserved to avoid degrading small-text OCR.",
    ),
    "handwriting_reader": VisionToolPricing(
        tool_id="handwriting_reader",
        execution_mode=VisionExecutionMode.OCR,
        entitlement_tier=VisionEntitlementTier.AI_CREDIT,
        base_credits=2,
        max_image_dimension=1600,
        jpeg_quality=92,
        max_output_tokens=1000,
        allowed_resolutions=(VisionResolutionTier.STANDARD, VisionResolutionTier.HIGH_OCR),
        estimated_cost_usd=Decimal("0.0020"),
    ),
    "receipt_scanner": VisionToolPricing(
        tool_id="receipt_scanner",
        execution_mode=VisionExecutionMode.STRUCTURED_DOC,
        entitlement_tier=VisionEntitlementTier.AI_CREDIT,
        base_credits=2,
        max_image_dimension=1600,
        jpeg_quality=92,
        max_output_tokens=1000,
        allowed_resolutions=(VisionResolutionTier.STANDARD, VisionResolutionTier.HIGH_OCR),
        estimated_cost_usd=Decimal("0.0022"),
    ),
    "table_extractor": VisionToolPricing(
        tool_id="table_extractor",
        execution_mode=VisionExecutionMode.STRUCTURED_DOC,
        entitlement_tier=VisionEntitlementTier.PREMIUM,
        base_credits=3,
        max_image_dimension=1600,
        jpeg_quality=92,
        max_output_tokens=1400,
        allowed_resolutions=(VisionResolutionTier.STANDARD, VisionResolutionTier.HIGH_OCR),
        estimated_cost_usd=Decimal("0.0028"),
    ),
    # 3. Business & E-commerce
    "product_photo_enhancer": VisionToolPricing(
        tool_id="product_photo_enhancer",
        execution_mode=VisionExecutionMode.LOCAL_ONLY,
        entitlement_tier=VisionEntitlementTier.FREE_LOCAL,
        base_credits=0,
        max_image_dimension=1600,
        max_prompt_chars=0,
        max_output_tokens=0,
        estimated_cost_usd=Decimal("0.0000"),
        prefer_local=True,
        note="Deterministic on-device enhancement in Image Editor (0 credits).",
    ),
    "product_listing_vision": VisionToolPricing(
        tool_id="product_listing_vision",
        execution_mode=VisionExecutionMode.STANDARD_VISION,
        entitlement_tier=VisionEntitlementTier.AI_CREDIT,
        base_credits=2,
        max_image_dimension=1024,
        jpeg_quality=82,
        max_output_tokens=800,
        estimated_cost_usd=Decimal("0.0014"),
    ),
    "background_remover": VisionToolPricing(
        tool_id="background_remover",
        execution_mode=VisionExecutionMode.LOCAL_ONLY,
        entitlement_tier=VisionEntitlementTier.FREE_LOCAL,
        base_credits=0,
        max_image_dimension=1600,
        max_prompt_chars=0,
        max_output_tokens=0,
        estimated_cost_usd=Decimal("0.0000"),
        prefer_local=True,
        note="Uses existing on-device background removal (0 credits).",
    ),
    "brand_asset_checker": VisionToolPricing(
        tool_id="brand_asset_checker",
        execution_mode=VisionExecutionMode.STANDARD_VISION,
        entitlement_tier=VisionEntitlementTier.AI_CREDIT,
        base_credits=2,
        max_image_dimension=1024,
        jpeg_quality=82,
        max_output_tokens=600,
        estimated_cost_usd=Decimal("0.0012"),
    ),
    # 4. AI Photo Studio (generative routes remain disabled until provider configured)
    "portrait_retoucher": VisionToolPricing(
        tool_id="portrait_retoucher",
        execution_mode=VisionExecutionMode.IMAGE_EDITING,
        entitlement_tier=VisionEntitlementTier.PREMIUM,
        base_credits=3,
        max_image_dimension=1024,
        max_output_count=1,
        max_output_tokens=0,
        estimated_cost_usd=Decimal("0.0300"),
        note="Provider not configured; returns HTTP 501 with 0 credits charged.",
    ),
    "lighting_fixer": VisionToolPricing(
        tool_id="lighting_fixer",
        execution_mode=VisionExecutionMode.LOCAL_ONLY,
        entitlement_tier=VisionEntitlementTier.FREE_LOCAL,
        base_credits=0,
        max_image_dimension=1600,
        max_prompt_chars=0,
        max_output_tokens=0,
        estimated_cost_usd=Decimal("0.0000"),
        prefer_local=True,
        note="Deterministic local brightness/contrast adjustments (0 credits).",
    ),
    "style_transfer": VisionToolPricing(
        tool_id="style_transfer",
        execution_mode=VisionExecutionMode.IMAGE_GENERATION,
        entitlement_tier=VisionEntitlementTier.PREMIUM,
        base_credits=4,
        max_image_dimension=1024,
        max_output_count=1,
        max_output_tokens=0,
        estimated_cost_usd=Decimal("0.0400"),
        note="Provider not configured; returns HTTP 501 with 0 credits charged.",
    ),
    "image_upscaler": VisionToolPricing(
        tool_id="image_upscaler",
        execution_mode=VisionExecutionMode.IMAGE_EDITING,
        entitlement_tier=VisionEntitlementTier.PREMIUM,
        base_credits=3,
        max_image_dimension=1024,
        max_output_count=1,
        max_output_tokens=0,
        estimated_cost_usd=Decimal("0.0300"),
        note="Provider not configured; returns HTTP 501 with 0 credits charged.",
    ),
    # 5. Creative & Accessibility
    "alt_text_generator": VisionToolPricing(
        tool_id="alt_text_generator",
        execution_mode=VisionExecutionMode.STANDARD_VISION,
        entitlement_tier=VisionEntitlementTier.AI_CREDIT,
        base_credits=1,
        max_image_dimension=1024,
        jpeg_quality=78,
        max_output_tokens=300,
        estimated_cost_usd=Decimal("0.0007"),
    ),
    "image_caption_studio": VisionToolPricing(
        tool_id="image_caption_studio",
        execution_mode=VisionExecutionMode.STANDARD_VISION,
        entitlement_tier=VisionEntitlementTier.AI_CREDIT,
        base_credits=1,
        max_image_dimension=1024,
        jpeg_quality=80,
        max_output_tokens=450,
        estimated_cost_usd=Decimal("0.0008"),
    ),
    "social_crop_advisor": VisionToolPricing(
        tool_id="social_crop_advisor",
        execution_mode=VisionExecutionMode.LOCAL_ONLY,
        entitlement_tier=VisionEntitlementTier.FREE_LOCAL,
        base_credits=0,
        max_image_dimension=1024,
        max_prompt_chars=0,
        max_output_tokens=0,
        estimated_cost_usd=Decimal("0.0000"),
        prefer_local=True,
        note="Deterministic aspect-ratio crop calculation (0 credits).",
    ),
    "visual_translator": VisionToolPricing(
        tool_id="visual_translator",
        execution_mode=VisionExecutionMode.OCR,
        entitlement_tier=VisionEntitlementTier.AI_CREDIT,
        base_credits=2,
        max_image_dimension=1600,
        jpeg_quality=90,
        max_output_tokens=900,
        allowed_resolutions=(VisionResolutionTier.STANDARD, VisionResolutionTier.HIGH_OCR),
        estimated_cost_usd=Decimal("0.0019"),
    ),
}


def get_tool_pricing(tool_id: str) -> VisionToolPricing:
    """Lookup authoritative pricing for a Vision Studio tool."""
    pricing = VISION_PRICING_REGISTRY.get(tool_id)
    if pricing is None:
        raise BadRequestError(f"Unknown Vision Studio tool: {tool_id}")
    return pricing


def calculate_tool_quote(
    tool_id: str,
    *,
    resolution_tier: VisionResolutionTier = VisionResolutionTier.STANDARD,
    image_count: int = 1,
    output_count: int = 1,
) -> VisionPricingQuote:
    """Validate request bounds and compute authoritative server-side credits & cost estimate."""
    pricing = get_tool_pricing(tool_id)

    if image_count < 1 or image_count > pricing.max_input_images:
        raise BadRequestError(
            f"Image count {image_count} exceeds allowed limit "
            f"({pricing.max_input_images}) for {tool_id}."
        )
    if output_count < 1 or output_count > pricing.max_output_count:
        raise BadRequestError(
            f"Output count {output_count} exceeds allowed limit "
            f"({pricing.max_output_count}) for {tool_id}."
        )
    if resolution_tier not in pricing.allowed_resolutions:
        raise BadRequestError(
            f"Resolution tier '{resolution_tier}' is not allowed for {tool_id}."
        )

    if pricing.execution_mode == VisionExecutionMode.LOCAL_ONLY:
        return VisionPricingQuote(
            tool_id=tool_id,
            execution_mode=pricing.execution_mode,
            entitlement_tier=pricing.entitlement_tier,
            resolution_tier=resolution_tier,
            image_count=image_count,
            output_count=output_count,
            credits_required=0,
            estimated_provider_cost_usd=Decimal("0.0000"),
        )

    multiplier = RESOLUTION_MULTIPLIERS[resolution_tier]
    scaled_credits = int(
        (Decimal(pricing.base_credits) * multiplier * output_count).to_integral_value()
    )
    estimated_cost = (pricing.estimated_cost_usd * multiplier * output_count).quantize(
        Decimal("0.0001")
    )

    return VisionPricingQuote(
        tool_id=tool_id,
        execution_mode=pricing.execution_mode,
        entitlement_tier=pricing.entitlement_tier,
        resolution_tier=resolution_tier,
        image_count=image_count,
        output_count=output_count,
        credits_required=max(1, scaled_credits),
        estimated_provider_cost_usd=estimated_cost,
    )


def build_pricing_registry_response() -> VisionPricingRegistryResponse:
    """Return full server-side pricing configuration for Flutter consumption."""
    return VisionPricingRegistryResponse(
        resolution_multipliers={k.value: v for k, v in RESOLUTION_MULTIPLIERS.items()},
        tools=tuple(VISION_PRICING_REGISTRY.values()),
    )
