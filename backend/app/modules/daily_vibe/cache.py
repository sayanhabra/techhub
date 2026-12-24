"""Redis-ready DailyVibe feed cache keyed by language, category, and date.

NOTE: The `redis` Python client is not currently listed in `requirements.txt`.
This module ships a safe in-memory TTL cache default and a deterministic key
builder so switching to Redis requires only adding `redis>=5.0` and wiring a
Redis backend adapter without changing service or router signatures.
"""

import asyncio
import time
from typing import Any, Protocol


def build_feed_cache_key(
    *,
    language: str,
    category: str | None,
    tone: str | None,
    date_key: str,
    limit: int,
    offset: int,
) -> str:
    """Build canonical Redis-compatible cache key scoped by lang, category, and date."""
    cat_part = (category or "all").strip().lower()
    tone_part = (tone or "all").strip().lower()
    return f"daily_vibe:feed:{language}:{cat_part}:{tone_part}:{date_key}:{limit}:{offset}"


class DailyVibeCache(Protocol):
    async def get(self, key: str) -> Any | None: ...

    async def set(self, key: str, value: Any, *, ttl_seconds: int = 900) -> None: ...

    async def invalidate_prefix(self, prefix: str) -> None: ...


class InMemoryDailyVibeCache:
    """Async-safe TTL cache used when Redis is not configured."""

    def __init__(self) -> None:
        self._store: dict[str, tuple[float, Any]] = {}
        self._lock = asyncio.Lock()

    async def get(self, key: str) -> Any | None:
        async with self._lock:
            entry = self._store.get(key)
            if entry is None:
                return None
            expires_at, payload = entry
            if time.monotonic() >= expires_at:
                self._store.pop(key, None)
                return None
            return payload

    async def set(self, key: str, value: Any, *, ttl_seconds: int = 900) -> None:
        async with self._lock:
            self._store[key] = (time.monotonic() + max(1, ttl_seconds), value)

    async def invalidate_prefix(self, prefix: str) -> None:
        async with self._lock:
            stale = [k for k in self._store if k.startswith(prefix)]
            for key in stale:
                self._store.pop(key, None)


default_daily_vibe_cache = InMemoryDailyVibeCache()
