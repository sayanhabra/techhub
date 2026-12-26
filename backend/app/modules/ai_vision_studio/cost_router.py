"""Cost-aware provider routing, circuit breaker, and idempotency guard (Phase 16.10).

Enforces:
- Gemini / configured OpenAI-compatible provider as default for vision & OCR.
- Explicit capability validation (no silent expensive fallback).
- Maximum estimated cost ceiling per request.
- Lightweight per-worker circuit breaker to avoid wasting spend during outages.
- Duplicate-request idempotency guard to prevent double deduction on retries.
"""

import time
from dataclasses import dataclass
from decimal import Decimal
from uuid import UUID

from app.core.config import Settings
from app.core.exceptions import AppError, ExternalServiceError

from .pricing import VisionExecutionMode


@dataclass(frozen=True, slots=True)
class VisionProviderRoute:
    provider_name: str
    model_name: str
    execution_mode: VisionExecutionMode
    enabled: bool
    max_request_cost_usd: Decimal
    max_retries: int
    timeout_seconds: float


DEFAULT_MAX_COST_USD = Decimal("0.0200")
DEFAULT_GENERATION_MAX_COST_USD = Decimal("0.0800")


def select_vision_route(
    execution_mode: VisionExecutionMode,
    settings: Settings,
    *,
    estimated_cost_usd: Decimal,
) -> VisionProviderRoute:
    """Select the cheapest capable configured route without silent expensive fallback."""
    if execution_mode == VisionExecutionMode.LOCAL_ONLY:
        return VisionProviderRoute(
            provider_name="local",
            model_name="deterministic",
            execution_mode=execution_mode,
            enabled=True,
            max_request_cost_usd=Decimal("0.0000"),
            max_retries=0,
            timeout_seconds=10.0,
        )

    if execution_mode in (
        VisionExecutionMode.IMAGE_GENERATION,
        VisionExecutionMode.IMAGE_EDITING,
    ):
        raise AppError(
            "No dedicated image generation/editing provider is configured. "
            "Refusing silent fallback; 0 credits charged.",
            status_code=501,
            code="IMAGE_PROVIDER_NOT_CONFIGURED",
        )

    if estimated_cost_usd > DEFAULT_MAX_COST_USD:
        raise AppError(
            "Requested operation exceeds the maximum allowed per-request cost cap.",
            status_code=400,
            code="COST_CAP_EXCEEDED",
        )

    return VisionProviderRoute(
        provider_name=settings.ai_provider,
        model_name=settings.ai_default_model,
        execution_mode=execution_mode,
        enabled=True,
        max_request_cost_usd=DEFAULT_MAX_COST_USD,
        max_retries=1,
        timeout_seconds=35.0,
    )


class VisionCircuitBreaker:
    """Simple per-worker circuit breaker to avoid repeated paid failures during outages."""

    def __init__(self, *, failure_threshold: int = 5, cooldown_seconds: float = 45.0) -> None:
        self._failure_threshold = failure_threshold
        self._cooldown_seconds = cooldown_seconds
        self._failures = 0
        self._opened_at: float | None = None

    def check(self) -> None:
        if self._opened_at is None:
            return
        if (time.monotonic() - self._opened_at) >= self._cooldown_seconds:
            # Allow a single half-open probe.
            self._opened_at = None
            self._failures = max(0, self._failure_threshold - 1)
            return
        raise ExternalServiceError(
            "Vision AI provider is temporarily paused after repeated failures. "
            "No credits were charged."
        )

    def record_success(self) -> None:
        self._failures = 0
        self._opened_at = None

    def record_failure(self) -> None:
        self._failures += 1
        if self._failures >= self._failure_threshold:
            self._opened_at = time.monotonic()


class VisionIdempotencyGuard:
    """Bounded in-memory guard preventing duplicate charges on client retries.

    Note: single-worker process-local. Replace with Redis SET NX EX before
    scaling to multiple Render instances.
    """

    def __init__(self, *, ttl_seconds: float = 300.0, max_entries: int = 2048) -> None:
        self._ttl_seconds = ttl_seconds
        self._max_entries = max_entries
        self._active: dict[tuple[UUID, str], float] = {}

    def _prune(self, now: float) -> None:
        expired = [k for k, ts in self._active.items() if (now - ts) > self._ttl_seconds]
        for key in expired:
            self._active.pop(key, None)
        if len(self._active) > self._max_entries:
            # Drop oldest keys deterministically.
            oldest = sorted(self._active.items(), key=lambda item: item[1])
            for key, _ in oldest[: len(self._active) - self._max_entries]:
                self._active.pop(key, None)

    def acquire(self, user_id: UUID, idempotency_key: str | None) -> bool:
        """Return True if this request may proceed; False if duplicate."""
        if not idempotency_key or not idempotency_key.strip():
            return True
        now = time.monotonic()
        self._prune(now)
        composite = (user_id, idempotency_key.strip()[:128])
        if composite in self._active:
            return False
        self._active[composite] = now
        return True

    def release(self, user_id: UUID, idempotency_key: str | None) -> None:
        """Release key after a refundable failure so the user can retry safely."""
        if not idempotency_key or not idempotency_key.strip():
            return
        self._active.pop((user_id, idempotency_key.strip()[:128]), None)


vision_circuit_breaker = VisionCircuitBreaker()
vision_idempotency_guard = VisionIdempotencyGuard()
