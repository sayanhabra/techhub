"""API routes for AI Vision Studio (Phase 16.1–16.3)."""

from typing import Literal

from fastapi import APIRouter, Depends, File, Form, UploadFile
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_request_settings
from app.core.database import get_db
from app.core.exceptions import AppError
from app.core.rate_limit import rate_limit
from app.core.security import get_current_user
from app.modules.auth.models import User

from .commerce_schemas import VisionCommerceResponse
from .commerce_service import (
    analyze_product_photo,
    generate_product_description,
    generate_product_listing,
    generate_visual_ad_copy,
)
from .creative_schemas import ImageGenerationRequest, VisionCreativeResponse
from .creative_service import generate_alt_text, generate_social_creative_text
from .intelligence_schemas import VisionIntelligenceResponse
from .intelligence_service import (
    analyze_image,
    analyze_scene_objects,
    ask_image_question,
    caption_image,
)
from .ocr_schemas import VisionOcrResponse
from .ocr_service import (
    extract_handwriting,
    extract_printed_text,
    extract_table,
    scan_receipt,
    translate_image_text,
)
from .pricing import VisionPricingRegistryResponse, build_pricing_registry_response
from .registry import build_vision_catalog
from .schemas import VisionCatalogResponse
from .security import read_upload_bounded
from .studio_schemas import (
    BackgroundStylePreset,
    PhotoRestylePreset,
    StudioCapabilitiesResponse,
    StudioCapabilityStatus,
    StudioToolStatus,
)

router = APIRouter(prefix="/ai/vision", tags=["AI Vision Studio"])

_REQUIRED_FILE = File(...)
_DEFAULT_BG_STYLE = Form(BackgroundStylePreset.STUDIO)
_DEFAULT_RESTYLE_PRESET = Form(PhotoRestylePreset.PROFESSIONAL_STUDIO)

vision_features_limit = rate_limit(
    "ai_vision_features",
    lambda settings: settings.rate_limit_public_action_per_minute,
)
vision_ai_limit = rate_limit(
    "ai_vision_execute",
    lambda settings: settings.rate_limit_ai_per_minute,
)


@router.get(
    "/features",
    response_model=VisionCatalogResponse,
    dependencies=[Depends(vision_features_limit)],
)
async def get_vision_features() -> VisionCatalogResponse:
    """Return the typed 20-tool catalog and upload constraints."""
    return build_vision_catalog()


@router.get(
    "/pricing",
    response_model=VisionPricingRegistryResponse,
    dependencies=[Depends(vision_features_limit)],
)
async def get_vision_pricing() -> VisionPricingRegistryResponse:
    """Return authoritative server-side pricing, limits, and cost-estimation metadata."""
    return build_pricing_registry_response()


@router.post(
    "/analyze",
    response_model=VisionIntelligenceResponse,
    dependencies=[Depends(vision_ai_limit)],
)
async def post_analyze_image(
    file: UploadFile = _REQUIRED_FILE,
    language: Literal["en", "bn", "hi"] = Form("en"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> VisionIntelligenceResponse:
    data = await read_upload_bounded(file)
    return await analyze_image(db, current_user, settings, data, file.content_type, language)


@router.post(
    "/caption",
    response_model=VisionIntelligenceResponse,
    dependencies=[Depends(vision_ai_limit)],
)
async def post_caption_image(
    file: UploadFile = _REQUIRED_FILE,
    language: Literal["en", "bn", "hi"] = Form("en"),
    style: Literal["short", "detailed", "social", "creative", "professional"] = Form("short"),
    count: int = Form(1),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> VisionIntelligenceResponse:
    data = await read_upload_bounded(file)
    return await caption_image(
        db, current_user, settings, data, file.content_type, language, style, count
    )


@router.post(
    "/ask",
    response_model=VisionIntelligenceResponse,
    dependencies=[Depends(vision_ai_limit)],
)
async def post_ask_image(
    file: UploadFile = _REQUIRED_FILE,
    question: str = Form(...),
    language: Literal["en", "bn", "hi"] = Form("en"),
    history_summary: str = Form(""),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> VisionIntelligenceResponse:
    data = await read_upload_bounded(file)
    return await ask_image_question(
        db, current_user, settings, data, file.content_type, question, language, history_summary
    )


@router.post(
    "/scene",
    response_model=VisionIntelligenceResponse,
    dependencies=[Depends(vision_ai_limit)],
)
async def post_scene_objects(
    file: UploadFile = _REQUIRED_FILE,
    language: Literal["en", "bn", "hi"] = Form("en"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> VisionIntelligenceResponse:
    data = await read_upload_bounded(file)
    return await analyze_scene_objects(
        db, current_user, settings, data, file.content_type, language
    )


@router.post(
    "/ocr",
    response_model=VisionOcrResponse,
    dependencies=[Depends(vision_ai_limit)],
)
async def post_ocr_image(
    file: UploadFile = _REQUIRED_FILE,
    language: Literal["en", "bn", "hi"] = Form("en"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> VisionOcrResponse:
    data = await read_upload_bounded(file)
    return await extract_printed_text(db, current_user, settings, data, file.content_type, language)


@router.post(
    "/handwriting",
    response_model=VisionOcrResponse,
    dependencies=[Depends(vision_ai_limit)],
)
async def post_handwriting_image(
    file: UploadFile = _REQUIRED_FILE,
    language: Literal["en", "bn", "hi"] = Form("en"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> VisionOcrResponse:
    data = await read_upload_bounded(file)
    return await extract_handwriting(db, current_user, settings, data, file.content_type, language)


@router.post(
    "/translate-image",
    response_model=VisionOcrResponse,
    dependencies=[Depends(vision_ai_limit)],
)
async def post_translate_image(
    file: UploadFile = _REQUIRED_FILE,
    target_language: Literal["en", "bn", "hi"] = Form("en"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> VisionOcrResponse:
    data = await read_upload_bounded(file)
    return await translate_image_text(
        db, current_user, settings, data, file.content_type, target_language
    )


@router.post(
    "/receipt",
    response_model=VisionOcrResponse,
    dependencies=[Depends(vision_ai_limit)],
)
async def post_receipt_scan(
    file: UploadFile = _REQUIRED_FILE,
    language: Literal["en", "bn", "hi"] = Form("en"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> VisionOcrResponse:
    data = await read_upload_bounded(file)
    return await scan_receipt(db, current_user, settings, data, file.content_type, language)


@router.post(
    "/table",
    response_model=VisionOcrResponse,
    dependencies=[Depends(vision_ai_limit)],
)
async def post_table_extract(
    file: UploadFile = _REQUIRED_FILE,
    language: Literal["en", "bn", "hi"] = Form("en"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> VisionOcrResponse:
    data = await read_upload_bounded(file)
    return await extract_table(db, current_user, settings, data, file.content_type, language)


@router.post(
    "/product-description",
    response_model=VisionCommerceResponse,
    dependencies=[Depends(vision_ai_limit)],
)
async def post_product_description(
    file: UploadFile = _REQUIRED_FILE,
    language: Literal["en", "bn", "hi"] = Form("en"),
    tone: str = Form("professional"),
    product_name: str = Form(""),
    brand: str = Form(""),
    category: str = Form(""),
    material: str = Form(""),
    price: str = Form(""),
    audience: str = Form(""),
    selling_points: str = Form(""),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> VisionCommerceResponse:
    data = await read_upload_bounded(file)
    details = {
        "product_name": product_name,
        "brand": brand,
        "category": category,
        "material": material,
        "price": price,
        "audience": audience,
        "selling_points": selling_points,
    }
    return await generate_product_description(
        db, current_user, settings, data, file.content_type, details, language, tone
    )


@router.post(
    "/product-listing",
    response_model=VisionCommerceResponse,
    dependencies=[Depends(vision_ai_limit)],
)
async def post_product_listing(
    file: UploadFile = _REQUIRED_FILE,
    marketplace: Literal["generic", "amazon", "flipkart", "meesho"] = Form("generic"),
    details: str = Form(""),
    language: Literal["en", "bn", "hi"] = Form("en"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> VisionCommerceResponse:
    data = await read_upload_bounded(file)
    return await generate_product_listing(
        db, current_user, settings, data, file.content_type, marketplace, details, language
    )


@router.post(
    "/product-photo",
    response_model=VisionCommerceResponse,
    dependencies=[Depends(vision_ai_limit)],
)
async def post_product_photo_analysis(
    file: UploadFile = _REQUIRED_FILE,
    language: Literal["en", "bn", "hi"] = Form("en"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> VisionCommerceResponse:
    data = await read_upload_bounded(file)
    return await analyze_product_photo(
        db, current_user, settings, data, file.content_type, language
    )


@router.post(
    "/visual-ad",
    response_model=VisionCommerceResponse,
    dependencies=[Depends(vision_ai_limit)],
)
async def post_visual_ad_copy(
    file: UploadFile = _REQUIRED_FILE,
    platform: Literal["instagram", "facebook", "linkedin", "youtube", "whatsapp"] = Form(
        "instagram"
    ),
    tone: str = Form("friendly"),
    details: str = Form(""),
    language: Literal["en", "bn", "hi"] = Form("en"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> VisionCommerceResponse:
    data = await read_upload_bounded(file)
    return await generate_visual_ad_copy(
        db, current_user, settings, data, file.content_type, platform, tone, details, language
    )


@router.get(
    "/studio/capabilities",
    response_model=StudioCapabilitiesResponse,
    dependencies=[Depends(vision_features_limit)],
)
async def get_studio_capabilities() -> StudioCapabilitiesResponse:
    """Report honest local vs. generative availability (no fake outputs)."""
    return StudioCapabilitiesResponse(
        generative_provider_configured=False,
        max_output_count=1,
        max_output_dimension=1024,
        tools=(
            StudioToolStatus(
                tool_id="background_remover",
                status=StudioCapabilityStatus.LOCAL_ONLY,
                execution="local",
                estimated_credits=0,
                note="Uses on-device background removal in Image Tools (0 credits).",
            ),
            StudioToolStatus(
                tool_id="image_enhancer",
                status=StudioCapabilityStatus.LOCAL_ONLY,
                execution="local",
                estimated_credits=0,
                note="Uses deterministic on-device adjustments in Image Editor (0 credits).",
            ),
            StudioToolStatus(
                tool_id="background_generator",
                status=StudioCapabilityStatus.PROVIDER_NOT_CONFIGURED,
                execution="generative",
                estimated_credits=4,
                note="Dedicated image generation provider is not configured.",
            ),
            StudioToolStatus(
                tool_id="photo_restyle",
                status=StudioCapabilityStatus.PROVIDER_NOT_CONFIGURED,
                execution="generative",
                estimated_credits=4,
                note="Dedicated image editing provider is not configured.",
            ),
        ),
    )


@router.post(
    "/studio/background-generate",
    dependencies=[Depends(vision_ai_limit)],
)
async def post_background_generate(
    file: UploadFile = _REQUIRED_FILE,
    style: BackgroundStylePreset = _DEFAULT_BG_STYLE,
    prompt: str = Form(""),
    aspect_ratio: str = Form("1:1"),
    current_user: User = Depends(get_current_user),
) -> None:
    """Rejects cleanly with HTTP 501 (0 credits charged) until a provider is configured."""
    raise AppError(
        "AI Background Generator is not configured with a dedicated image provider yet.",
        status_code=501,
        code="IMAGE_PROVIDER_NOT_CONFIGURED",
    )


@router.post(
    "/studio/restyle",
    dependencies=[Depends(vision_ai_limit)],
)
async def post_photo_restyle(
    file: UploadFile = _REQUIRED_FILE,
    preset: PhotoRestylePreset = _DEFAULT_RESTYLE_PRESET,
    instruction: str = Form(""),
    current_user: User = Depends(get_current_user),
) -> None:
    """Rejects cleanly with HTTP 501 (0 credits charged) until a provider is configured."""
    raise AppError(
        "AI Photo Restyle is not configured with a dedicated image editing provider yet.",
        status_code=501,
        code="IMAGE_PROVIDER_NOT_CONFIGURED",
    )


@router.post(
    "/alt-text",
    response_model=VisionCreativeResponse,
    dependencies=[Depends(vision_ai_limit)],
)
async def post_alt_text(
    file: UploadFile = _REQUIRED_FILE,
    language: Literal["en", "bn", "hi"] = Form("en"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> VisionCreativeResponse:
    data = await read_upload_bounded(file)
    return await generate_alt_text(db, current_user, settings, data, file.content_type, language)


@router.post(
    "/creative-text",
    response_model=VisionCreativeResponse,
    dependencies=[Depends(vision_ai_limit)],
)
async def post_creative_text(
    creative_type: Literal[
        "instagram_post",
        "facebook_promo",
        "whatsapp_status",
        "product_announcement",
        "event_announcement",
        "poster",
    ] = Form("instagram_post"),
    topic: str = Form(...),
    language: Literal["en", "bn", "hi"] = Form("en"),
    tone: str = Form("friendly"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> VisionCreativeResponse:
    return await generate_social_creative_text(
        db, current_user, settings, creative_type, topic, language, tone
    )


@router.post(
    "/generate-image",
    dependencies=[Depends(vision_ai_limit)],
)
async def post_generate_image(
    body: ImageGenerationRequest,
    current_user: User = Depends(get_current_user),
) -> None:
    """Rejects honestly with HTTP 501 (0 credits charged) until a provider is configured."""
    raise AppError(
        "AI Image Generator is not configured with a dedicated image generation provider yet.",
        status_code=501,
        code="IMAGE_PROVIDER_NOT_CONFIGURED",
    )
