"""Sliding-window rate limiter with trusted-proxy-safe client IP resolution."""

import asyncio
import math
import time
from collections import defaultdict, deque
from collections.abc import Callable
from dataclasses import dataclass

from fastapi import Depends, Request, Response

from app.core.config import Settings, get_request_settings
from app.core.exceptions import RateLimitExceededError


@dataclass(frozen=True)
class RateLimitResult:
    allowed: bool
    limit: int
    remaining: int
    reset_after_seconds: int


class InMemorySlidingWindowLimiter:
    """Thread/async-safe per-key sliding-window rate limiter (single-worker dev/test)."""

    def __init__(self, window_seconds: int = 60) -> None:
        self._window = window_seconds
        self._buckets: dict[str, deque[float]] = defaultdict(deque)
        self._lock = asyncio.Lock()

    async def check(self, key: str, limit: int) -> RateLimitResult:
        now = time.monotonic()
        cutoff = now - self._window
        async with self._lock:
            bucket = self._buckets[key]
            while bucket and bucket[0] <= cutoff:
                bucket.popleft()

            if len(bucket) >= limit:
                oldest = bucket[0]
                retry_after = max(1, math.ceil(self._window - (now - oldest)))
                return RateLimitResult(
                    allowed=False,
                    limit=limit,
                    remaining=0,
                    reset_after_seconds=retry_after,
                )

            bucket.append(now)
            remaining = max(0, limit - len(bucket))
            oldest = bucket[0]
            reset_after = max(1, math.ceil(self._window - (now - oldest)))
            return RateLimitResult(
                allowed=True,
                limit=limit,
                remaining=remaining,
                reset_after_seconds=reset_after,
            )


def extract_client_ip(request: Request, settings: Settings) -> str:
    """Extract client IP without trusting spoofable X-Forwarded-For unless proxy-verified."""
    peer_ip = request.client.host if request.client else "unknown"
    if not settings.trust_proxy_headers:
        return peer_ip

    if peer_ip not in settings.trusted_proxy_ips:
        return peer_ip

    forwarded_for = request.headers.get("X-Forwarded-For")
    if forwarded_for:
        # Walk right-to-left skipping trusted proxies to find the first untrusted client IP.
        hops = [ip.strip() for ip in forwarded_for.split(",") if ip.strip()]
        for hop in reversed(hops):
            if hop not in settings.trusted_proxy_ips:
                return hop
        if hops:
            return hops[0]

    real_ip = request.headers.get("X-Real-IP")
    if real_ip:
        return real_ip.strip()

    return peer_ip


def rate_limit(
    scope: str,
    limit_getter: Callable[[Settings], int],
    *,
    key_suffix_fn: Callable[[Request], str] | None = None,
) -> Callable[..., object]:
    """Build a FastAPI dependency enforcing per-scope sliding-window rate limits."""

    async def _enforce(
        request: Request,
        response: Response,
        settings: Settings = Depends(get_request_settings),
    ) -> None:
        if not settings.rate_limit_enabled:
            return

        limiter: InMemorySlidingWindowLimiter = getattr(
            request.app.state, "rate_limiter", InMemorySlidingWindowLimiter()
        )
        request.app.state.rate_limiter = limiter

        client_ip = extract_client_ip(request, settings)
        extra = key_suffix_fn(request) if key_suffix_fn else ""
        bucket_key = f"{scope}:{client_ip}:{extra}"
        limit = limit_getter(settings)
        res = await limiter.check(bucket_key, limit)

        headers = {
            "X-RateLimit-Limit": str(res.limit),
            "X-RateLimit-Remaining": str(res.remaining),
            "X-RateLimit-Reset": str(res.reset_after_seconds),
        }
        if not res.allowed:
            headers["Retry-After"] = str(res.reset_after_seconds)
            request.state.rate_limit_headers = headers
            raise RateLimitExceededError(
                f"Rate limit exceeded for {scope}. Try again in {res.reset_after_seconds}s.",
                headers=headers,
            )

        request.state.rate_limit_headers = headers
        for header_name, header_val in headers.items():
            response.headers[header_name] = header_val

    return _enforce
