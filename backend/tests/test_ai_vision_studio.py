"""Focused unit & security tests for AI Vision Studio (Phase 16.13)."""

import io
import struct
from decimal import Decimal
from uuid import uuid4

import pytest
from fastapi import UploadFile

from app.core.config import get_settings
from app.core.exceptions import AppError, BadRequestError, ExternalServiceError
from app.modules.ai_vision_studio.cost_router import (
    VisionCircuitBreaker,
    VisionIdempotencyGuard,
    select_vision_route,
)
from app.modules.ai_vision_studio.ocr_schemas import ReceiptLineItem, ReceiptScanOutput
from app.modules.ai_vision_studio.ocr_service import validate_receipt_totals
from app.modules.ai_vision_studio.pricing import (
    VISION_PRICING_REGISTRY,
    VisionExecutionMode,
    VisionResolutionTier,
    calculate_tool_quote,
)
from app.modules.ai_vision_studio.security import (
    MAX_UPLOAD_BYTES,
    read_upload_bounded,
    sanitize_filename,
    validate_uploaded_image_bytes,
)


def _minimal_png(width: int = 16, height: int = 16) -> bytes:
    sig = b"\x89PNG\r\n\x1a\n"
    ihdr = struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0)
    return sig + struct.pack(">I", len(ihdr)) + b"IHDR" + ihdr + b"\x00\x00\x00\x00"


def _minimal_webp_vp8x(width: int = 32, height: int = 32) -> bytes:
    w = (width - 1).to_bytes(3, "little")
    h = (height - 1).to_bytes(3, "little")
    return b"RIFF\x1e\x00\x00\x00WEBPVP8X\x0a\x00\x00\x00\x00\x00\x00\x00" + w + h


def _minimal_jpeg(width: int = 16, height: int = 16) -> bytes:
    sof0 = struct.pack(">HHBHH", 8, 0, 8, height, width)[2:]
    return b"\xff\xd8\xff\xc0" + struct.pack(">H", len(sof0) + 2) + sof0 + b"\xff\xd9"


def test_security_valid_png_jpeg_webp():
    assert (
        validate_uploaded_image_bytes(_minimal_png(64, 64), declared_mime="image/png")
        == "image/png"
    )
    assert (
        validate_uploaded_image_bytes(_minimal_webp_vp8x(64, 64), declared_mime="image/webp")
        == "image/webp"
    )
    assert (
        validate_uploaded_image_bytes(_minimal_jpeg(64, 64), declared_mime="image/jpeg")
        == "image/jpeg"
    )


def test_security_rejects_mime_mismatch_and_corrupt():
    with pytest.raises(BadRequestError):
        validate_uploaded_image_bytes(_minimal_png(), declared_mime="image/jpeg")
    with pytest.raises(BadRequestError):
        validate_uploaded_image_bytes(b"not an image at all", declared_mime="image/png")


def test_security_rejects_webp_decompression_bomb():
    with pytest.raises(BadRequestError):
        validate_uploaded_image_bytes(_minimal_webp_vp8x(8000, 8000), declared_mime="image/webp")


def test_security_sanitize_filename():
    assert sanitize_filename("../../etc/passwd") == "passwd"
    assert sanitize_filename("..\\windows\\system32\\cmd.exe") == "cmd.exe"
    assert sanitize_filename("") == "upload"


@pytest.mark.asyncio
async def test_security_read_upload_bounded():
    small = UploadFile(file=io.BytesIO(_minimal_png()), filename="ok.png")
    data = await read_upload_bounded(small)
    assert len(data) == len(_minimal_png())

    empty = UploadFile(file=io.BytesIO(b""), filename="empty.png")
    with pytest.raises(BadRequestError):
        await read_upload_bounded(empty)

    oversized = UploadFile(file=io.BytesIO(b"x" * (MAX_UPLOAD_BYTES + 10)), filename="big.png")
    with pytest.raises(BadRequestError):
        await read_upload_bounded(oversized)


def test_pricing_registry_and_bounds():
    assert len(VISION_PRICING_REGISTRY) == 20

    local_quote = calculate_tool_quote("background_remover")
    assert local_quote.credits_required == 0
    assert local_quote.estimated_provider_cost_usd == Decimal("0.0000")

    ocr_high = calculate_tool_quote("smart_ocr", resolution_tier=VisionResolutionTier.HIGH_OCR)
    assert ocr_high.credits_required == 3
    assert ocr_high.cost_is_estimate is True

    with pytest.raises(BadRequestError):
        calculate_tool_quote("scene_explainer", image_count=2)
    with pytest.raises(BadRequestError):
        calculate_tool_quote("scene_explainer", output_count=2)
    with pytest.raises(BadRequestError):
        calculate_tool_quote("scene_explainer", resolution_tier=VisionResolutionTier.HIGH_OCR)


def test_cost_router_no_silent_fallback_and_guards():
    settings = get_settings()
    with pytest.raises(AppError) as exc_info:
        select_vision_route(
            VisionExecutionMode.IMAGE_GENERATION,
            settings,
            estimated_cost_usd=Decimal("0.04"),
        )
    assert exc_info.value.status_code == 501
    assert exc_info.value.code == "IMAGE_PROVIDER_NOT_CONFIGURED"

    with pytest.raises(AppError) as cap_exc:
        select_vision_route(
            VisionExecutionMode.STANDARD_VISION,
            settings,
            estimated_cost_usd=Decimal("0.50"),
        )
    assert cap_exc.value.code == "COST_CAP_EXCEEDED"

    breaker = VisionCircuitBreaker(failure_threshold=2, cooldown_seconds=60)
    breaker.record_failure()
    breaker.record_failure()
    with pytest.raises(ExternalServiceError):
        breaker.check()
    breaker.record_success()
    breaker.check()

    guard = VisionIdempotencyGuard(ttl_seconds=60)
    uid = uuid4()
    assert guard.acquire(uid, "key-1") is True
    assert guard.acquire(uid, "key-1") is False
    guard.release(uid, "key-1")
    assert guard.acquire(uid, "key-1") is True


def test_receipt_decimal_warning():
    receipt = ReceiptScanOutput(
        items=[ReceiptLineItem(name="Tea", line_total="10.00")],
        subtotal="12.00",
        total="12.00",
    )
    checked = validate_receipt_totals(receipt)
    assert any("subtotal" in w.lower() for w in checked.warnings)


@pytest.mark.asyncio
async def test_vision_endpoints_auth_catalog_and_501(client, user_headers):
    catalog = await client.get("/api/v1/ai/vision/features")
    assert catalog.status_code == 200
    assert len(catalog.json()["tools"]) == 20

    pricing = await client.get("/api/v1/ai/vision/pricing")
    assert pricing.status_code == 200
    assert len(pricing.json()["tools"]) == 20

    # Unauthenticated cloud call must fail with 401
    unauth = await client.post(
        "/api/v1/ai/vision/analyze",
        files={"file": ("test.png", _minimal_png(), "image/png")},
    )
    assert unauth.status_code == 401

    unauth_table = await client.post(
        "/api/v1/ai/vision/table",
        files={"file": ("table.png", _minimal_png(), "image/png")},
    )
    assert unauth_table.status_code == 401

    # Unconfigured generative routes must return 501 honestly
    gen = await client.post(
        "/api/v1/ai/vision/generate-image",
        headers=user_headers,
        json={"prompt": "A simple blue circle"},
    )
    assert gen.status_code == 501
    assert gen.json()["error"]["code"] == "IMAGE_PROVIDER_NOT_CONFIGURED"

    restyle = await client.post(
        "/api/v1/ai/vision/studio/restyle",
        headers=user_headers,
        files={"file": ("test.png", _minimal_png(), "image/png")},
    )
    assert restyle.status_code == 501


@pytest.mark.asyncio
async def test_all_12_cloud_vision_endpoints_in_stub_mode(client, user_headers):
    """Zero-cost contract verification for all cloud Vision routes (AI_PROVIDER=stub)."""
    png = _minimal_png(32, 32)
    cases = [
        ("/api/v1/ai/vision/analyze", {"language": "en"}),
        ("/api/v1/ai/vision/scene", {"language": "bn"}),
        ("/api/v1/ai/vision/caption", {"language": "hi", "style": "short"}),
        ("/api/v1/ai/vision/ask", {"question": "What color is this?", "language": "en"}),
        ("/api/v1/ai/vision/ocr", {"language": "en"}),
        ("/api/v1/ai/vision/handwriting", {"language": "bn"}),
        ("/api/v1/ai/vision/translate-image", {"target_language": "hi"}),
        ("/api/v1/ai/vision/receipt", {"language": "en"}),
        ("/api/v1/ai/vision/table", {"language": "en"}),
        ("/api/v1/ai/vision/product-description", {"language": "en"}),
        ("/api/v1/ai/vision/product-listing", {"marketplace": "generic", "language": "en"}),
        ("/api/v1/ai/vision/product-photo", {"language": "en"}),
        ("/api/v1/ai/vision/visual-ad", {"platform": "instagram", "language": "en"}),
        ("/api/v1/ai/vision/alt-text", {"language": "en"}),
    ]
    for path, form_data in cases:
        resp = await client.post(
            path,
            headers=user_headers,
            files={"file": ("synthetic.png", png, "image/png")},
            data=form_data,
        )
        assert resp.status_code == 200, f"{path} returned {resp.status_code}: {resp.text}"
        body = resp.json()
        assert body["is_mock"] is True
        assert body["credits_used"] == 0
        assert "data" in body


@pytest.mark.asyncio
async def test_vision_credit_deduction_and_refund_on_failure(
    db_session, regular_user, monkeypatch
):
    """Verify atomic deduction on success and full rollback refund on provider error."""
    from types import SimpleNamespace

    from app.core.config import get_settings
    from app.modules.ai.service import get_or_refresh_credits
    from app.modules.ai_vision_studio import intelligence_service

    settings = get_settings().model_copy(update={"ai_provider": "openai_compatible"})
    balance_before = await get_or_refresh_credits(db_session, regular_user, settings=settings)
    start_total = balance_before.free_daily_remaining + balance_before.paid_credits

    # 1. Provider failure must roll back credits atomically
    class _FailingProvider:
        async def complete_multimodal(self, **_kwargs):
            raise RuntimeError("simulated provider timeout")

    monkeypatch.setattr(intelligence_service, "get_ai_provider", lambda _s: _FailingProvider())
    with pytest.raises(ExternalServiceError):
        await intelligence_service.analyze_image(
            db_session, regular_user, settings, _minimal_png(32, 32), "image/png", "en"
        )
    await db_session.refresh(regular_user)
    balance_after_fail = await get_or_refresh_credits(db_session, regular_user, settings=settings)
    end_after_fail = balance_after_fail.free_daily_remaining + balance_after_fail.paid_credits
    assert end_after_fail == start_total

    # 2. Successful call deducts exact credits once
    class _OkProvider:
        async def complete_multimodal(self, **_kwargs):
            return SimpleNamespace(
                model_name="mock-gemini",
                output_text=(
                    '{"main_description":"Blue square","visible_objects":["square"],'
                    '"scene_description":"Solid","visual_characteristics":["blue"],'
                    '"visible_text":null,"observations":[],"limitations":null}'
                ),
                estimated_cost_usd=Decimal("0.0005"),
                prompt_tokens=100,
                completion_tokens=20,
            )

    monkeypatch.setattr(intelligence_service, "get_ai_provider", lambda _s: _OkProvider())
    res = await intelligence_service.analyze_image(
        db_session, regular_user, settings, _minimal_png(32, 32), "image/png", "en"
    )
    assert res.credits_used == 2
    assert res.remaining_credits == start_total - 2
    assert res.is_mock is False



@pytest.mark.asyncio
@pytest.mark.parametrize("route", [
    "analyze", "scene", "caption", "ocr", "handwriting", "translate-image",
    "receipt", "table", "product-listing", "product-photo", "alt-text",
])
async def test_offline_schema_replay(route, client, user_headers, monkeypatch):
    """Replay deterministic output through the strict provider parser and billing path."""
    import json
    from types import SimpleNamespace

    from app.core.config import get_request_settings
    from app.modules.ai_vision_studio import (
        commerce_service,
        creative_service,
        intelligence_service,
        ocr_service,
    )

    app = client._transport.app
    url = f"/api/v1/ai/vision/{route}"
    field = "target_language" if route == "translate-image" else "language"

    async def post(language="bn", image=None):
        return await client.post(
            url, headers=user_headers, data={field: language},
            files={"file": ("fixture.png", image or _minimal_png(32, 32), "image/png")},
        )

    fixture = await post()
    assert fixture.status_code == 200, fixture.text
    data = fixture.json()["data"]
    calls = []
    payload = ""

    class OfflineProvider:
        async def complete_multimodal(self, **kwargs):
            calls.append(True)
            if payload == "timeout":
                raise TimeoutError
            return SimpleNamespace(
                model_name="offline", output_text=payload, estimated_cost_usd=Decimal(0),
                prompt_tokens=1, completion_tokens=1,
            )

    for module in [commerce_service, creative_service, intelligence_service, ocr_service]:
        monkeypatch.setattr(module, "get_ai_provider", lambda _: OfflineProvider())
    settings = app.state.settings.model_copy(update={"ai_provider": "openai_compatible"})
    app.dependency_overrides[get_request_settings] = lambda: settings
    assert (await post("invalid")).status_code == 422
    assert (await post(image=b"invalid")).status_code in (400, 415, 422)
    assert not calls
    for invalid_output in ["timeout", "{broken", ""]:
        payload = invalid_output
        failure = await post()
        assert failure.status_code in (502, 503, 504), failure.text
    payload = json.dumps(data, ensure_ascii=False)
    result = await post()
    assert result.status_code == 200, result.text
    body = result.json()
    assert body["data"] == data
    assert body["credits_used"] > 0
    assert body["remaining_credits"] == fixture.json()["remaining_credits"] - body["credits_used"]
    assert len(calls) == 4




@pytest.mark.asyncio
async def test_vision_concurrent_credit_limit(db_engine, db_session, regular_user):
    import asyncio

    from sqlalchemy.ext.asyncio import async_sessionmaker

    from app.core.config import get_settings
    from app.core.exceptions import QuotaExceededError
    from app.modules.ai.service import get_or_refresh_credits, reserve_ai_credits

    settings = get_settings().model_copy(update={"ai_free_daily_credits": 3})
    balance = await get_or_refresh_credits(db_session, regular_user, settings=settings)
    assert balance.free_daily_remaining == 3
    await db_session.commit()
    factory = async_sessionmaker(db_engine, expire_on_commit=False)

    async def reserve():
        async with factory() as session:
            try:
                remaining = await reserve_ai_credits(
                    session, regular_user, credit_cost=2, settings=settings, in_transaction=True
                )
                await session.commit()
                return remaining
            except QuotaExceededError:
                await session.rollback()
                return None

    results = await asyncio.gather(reserve(), reserve())
    assert results.count(1) == results.count(None) == 1
    await db_session.refresh(balance)
    assert balance.free_daily_remaining == 1

