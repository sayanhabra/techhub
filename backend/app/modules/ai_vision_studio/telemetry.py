"""Privacy-safe usage telemetry for AI Vision Studio (Phase 16.10).

Strictly forbids logging raw images, base64 payloads, OCR contents, private
user prompts, API keys, or full provider responses. Distinguishes estimated
cost from actual billed cost.
"""

import logging
from dataclasses import dataclass
from decimal import Decimal

logger = logging.getLogger(__name__)


@dataclass(frozen=True, slots=True)
class VisionTelemetryEvent:
    tool_id: str
    provider: str
    model: str
    input_image_count: int
    generation_count: int
    credits_charged: int
    credits_refunded: int
    latency_ms: int
    status: str  # "ok" | "error" | "blocked" | "provider_not_configured"
    estimated_cost_usd: Decimal
    # Explicitly None until reconciled against actual provider billing invoices.
    actual_billed_cost_usd: Decimal | None = None
    prompt_tokens: int | None = None
    completion_tokens: int | None = None
    error_category: str | None = None
    request_count: int = 1


def emit_vision_telemetry(event: VisionTelemetryEvent) -> None:
    """Emit structured, non-sensitive operational telemetry."""
    logger.info(
        "vision_telemetry tool_id=%s provider=%s model=%s req=%d "
        "in_img=%d gen=%d in_tok=%s out_tok=%s est_usd=%s actual_usd=%s "
        "credits_charged=%d credits_refunded=%d latency_ms=%d status=%s err=%s",
        event.tool_id,
        event.provider,
        event.model[:80],
        event.request_count,
        event.input_image_count,
        event.generation_count,
        event.prompt_tokens,
        event.completion_tokens,
        event.estimated_cost_usd,
        event.actual_billed_cost_usd,
        event.credits_charged,
        event.credits_refunded,
        event.latency_ms,
        event.status,
        event.error_category or "none",
    )
