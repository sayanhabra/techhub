"""Strict Pydantic v2 schemas for Phase 16.4 OCR, translation, and receipt tools."""

from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


class _StrictOcrModel(BaseModel):
    model_config = ConfigDict(frozen=True, extra="forbid", str_strip_whitespace=True)


class OcrTextOutput(_StrictOcrModel):
    extracted_text: str = Field(max_length=8000)
    detected_language: str | None = Field(default=None, max_length=32)
    uncertain_segments: list[str] = Field(default_factory=list, max_length=20)
    limitations: str | None = Field(default=None, max_length=400)


class ImageTranslationOutput(_StrictOcrModel):
    source_language: str | None = Field(default=None, max_length=32)
    target_language: Literal["en", "bn", "hi"] = "en"
    original_text: str = Field(max_length=6000)
    translated_text: str = Field(max_length=6000)
    notes: str | None = Field(default=None, max_length=400)


class ReceiptLineItem(_StrictOcrModel):
    name: str = Field(min_length=1, max_length=200)
    quantity: str | None = Field(default=None, max_length=40)
    unit_price: str | None = Field(default=None, max_length=40)
    line_total: str | None = Field(default=None, max_length=40)


class ReceiptScanOutput(_StrictOcrModel):
    merchant_name: str | None = Field(default=None, max_length=200)
    date: str | None = Field(default=None, max_length=60)
    receipt_number: str | None = Field(default=None, max_length=80)
    currency: str | None = Field(default=None, max_length=16)
    items: list[ReceiptLineItem] = Field(default_factory=list, max_length=50)
    subtotal: str | None = Field(default=None, max_length=40)
    tax: str | None = Field(default=None, max_length=40)
    discount: str | None = Field(default=None, max_length=40)
    total: str | None = Field(default=None, max_length=40)
    payment_method: str | None = Field(default=None, max_length=80)
    warnings: list[str] = Field(default_factory=list, max_length=10)


class TableExtractorOutput(_StrictOcrModel):
    title: str | None = Field(default=None, max_length=200)
    headers: list[str] = Field(default_factory=list, max_length=30)
    rows: list[list[str | None]] = Field(default_factory=list, max_length=200)
    notes: str | None = Field(default=None, max_length=400)
    warnings: list[str] = Field(default_factory=list, max_length=10)


VisionOcrPayload = (
    OcrTextOutput | ImageTranslationOutput | ReceiptScanOutput | TableExtractorOutput
)


class VisionOcrResponse(_StrictOcrModel):
    tool_id: str
    language: Literal["en", "bn", "hi"] = "en"
    provider: str
    model: str
    is_mock: bool = False
    credits_used: int = Field(ge=0)
    remaining_credits: int = Field(ge=0)
    prompt_tokens: int | None = None
    completion_tokens: int | None = None
    data: VisionOcrPayload
