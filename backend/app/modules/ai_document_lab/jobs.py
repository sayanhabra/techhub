"""Bounded, TTL-expiring, user-scoped in-memory job store for AI Document Lab.

Stores metadata and structured summary responses only — never raw PDF bytes,
raw extracted text, or full prompts. Designed for single-process MVP usage
without introducing Redis/Celery prematurely.
"""

import time
import uuid
from dataclasses import dataclass
from threading import Lock

from app.modules.ai_document_lab.schemas import DocumentJobOut

DEFAULT_JOB_TTL_SECONDS = 3600
MAX_STORED_JOBS = 200


@dataclass
class _StoredJob:
    owner_user_id: uuid.UUID
    expires_at: float
    payload: DocumentJobOut


class InMemoryDocumentJobStore:
    """Thread-safe bounded job cache enforcing per-user ownership."""

    def __init__(
        self,
        *,
        ttl_seconds: int = DEFAULT_JOB_TTL_SECONDS,
        max_entries: int = MAX_STORED_JOBS,
    ) -> None:
        self._ttl_seconds = ttl_seconds
        self._max_entries = max_entries
        self._entries: dict[str, _StoredJob] = {}
        self._lock = Lock()

    def _prune(self, now: float) -> None:
        expired = [job_id for job_id, entry in self._entries.items() if entry.expires_at <= now]
        for job_id in expired:
            self._entries.pop(job_id, None)
        while len(self._entries) > self._max_entries:
            oldest_key = next(iter(self._entries))
            self._entries.pop(oldest_key, None)

    def put(self, *, owner_user_id: uuid.UUID, job: DocumentJobOut) -> None:
        now = time.monotonic()
        with self._lock:
            self._entries[job.job_id] = _StoredJob(
                owner_user_id=owner_user_id,
                expires_at=now + self._ttl_seconds,
                payload=job,
            )
            self._prune(now)

    def get_for_user(
        self,
        *,
        job_id: str,
        owner_user_id: uuid.UUID,
    ) -> DocumentJobOut | None:
        now = time.monotonic()
        with self._lock:
            self._prune(now)
            entry = self._entries.get(job_id)
            if entry is None or entry.owner_user_id != owner_user_id:
                return None
            return entry.payload


document_job_store = InMemoryDocumentJobStore()
