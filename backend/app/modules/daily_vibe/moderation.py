"""Reusable moderation, language script sanity, and deduplication helpers for DailyVibe."""

import re
import unicodedata
from dataclasses import dataclass

from app.modules.daily_vibe.seed_data import compute_content_hash


@dataclass(frozen=True)
class ModerationResult:
    is_safe: bool
    status: str  # clean | flagged | rejected
    flags: tuple[str, ...] = ()


_HATE_HARASSMENT_PATTERNS = (
    re.compile(r"\b(hate\s+all|slur|worthless\s+subhuman|go\s+die)\b", re.IGNORECASE),
)

_THREAT_VIOLENCE_PATTERNS = (
    re.compile(r"\b(kill\s+yourself|i\s+will\s+hurt|murder|bomb\s+making|self[\s\-]?harm)\b", re.IGNORECASE),
)

_UNSAFE_INSTRUCTION_PATTERNS = (
    re.compile(r"\b(share\s+your\s+otp|send\s+your\s+password|guaranteed\s+cure|skip\s+your\s+medication)\b", re.IGNORECASE),
)

_DECEPTIVE_ATTRIBUTION_PATTERNS = (
    re.compile(r"(?:^|\n|\s)[—–\-]\s*[A-Z][a-z]+(?:\s+[A-Z][a-z]+){1,2}\s*$"),
    re.compile(r"\b(as\s+said\s+by|quoted\s+from|according\s+to\s+albert\s+einstein|gandhi\s+said|tagore\s+said)\b", re.IGNORECASE),
)


def normalize_quote_text(text: str) -> str:
    """Normalize Unicode form, trim outer quotes, and collapse excess whitespace."""
    cleaned = unicodedata.normalize("NFKC", text).strip()
    cleaned = cleaned.strip('"\'“”‘’').strip()
    return re.sub(r"\s+", " ", cleaned)


def validate_language_script(text: str, language: str) -> bool:
    """Lightweight script presence check for Bengali and Hindi outputs."""
    if not text.strip():
        return False
    if language == "bn":
        return any("\u0980" <= ch <= "\u09ff" for ch in text)
    if language == "hi":
        return any("\u0900" <= ch <= "\u097f" for ch in text)
    return any(ch.isalpha() for ch in text)


def _token_set(text: str) -> set[str]:
    lowered = normalize_quote_text(text).lower()
    tokens = re.findall(r"\w+", lowered)
    return {t for t in tokens if len(t) > 1}


def jaccard_similarity(a: str, b: str) -> float:
    """Compute token Jaccard similarity between two quote strings."""
    sa = _token_set(a)
    sb = _token_set(b)
    if not sa or not sb:
        return 0.0
    return len(sa & sb) / len(sa | sb)


def find_near_duplicate(
    candidate_text: str,
    existing_texts: list[str],
    *,
    threshold: float = 0.82,
) -> bool:
    """Return True if candidate strongly overlaps an existing quote."""
    for existing in existing_texts:
        if jaccard_similarity(candidate_text, existing) >= threshold:
            return True
    return False


def moderate_quote_text(
    text: str,
    *,
    language: str,
    existing_hashes: set[str] | None = None,
    existing_texts: list[str] | None = None,
) -> ModerationResult:
    """Evaluate a quote candidate against safety, attribution, script, and dedupe rules."""
    cleaned = normalize_quote_text(text)
    flags: list[str] = []

    if len(cleaned) < 8:
        flags.append("too_short")
        return ModerationResult(is_safe=False, status="rejected", flags=tuple(flags))

    if len(cleaned) > 600:
        flags.append("too_long")

    for pat in _THREAT_VIOLENCE_PATTERNS:
        if pat.search(cleaned):
            flags.append("threatening_or_harmful")
            return ModerationResult(is_safe=False, status="rejected", flags=tuple(flags))

    for pat in _HATE_HARASSMENT_PATTERNS:
        if pat.search(cleaned):
            flags.append("hate_or_harassment")
            return ModerationResult(is_safe=False, status="rejected", flags=tuple(flags))

    for pat in _UNSAFE_INSTRUCTION_PATTERNS:
        if pat.search(cleaned):
            flags.append("unsafe_instruction")
            return ModerationResult(is_safe=False, status="rejected", flags=tuple(flags))

    for pat in _DECEPTIVE_ATTRIBUTION_PATTERNS:
        if pat.search(cleaned):
            flags.append("deceptive_attribution")

    if not validate_language_script(cleaned, language):
        flags.append("script_mismatch")

    digest = compute_content_hash(cleaned, language)
    if existing_hashes and digest in existing_hashes:
        flags.append("exact_duplicate")
        return ModerationResult(is_safe=False, status="rejected", flags=tuple(flags))

    if existing_texts and find_near_duplicate(cleaned, existing_texts):
        flags.append("near_duplicate")

    if flags:
        return ModerationResult(is_safe=False, status="flagged", flags=tuple(flags))

    return ModerationResult(is_safe=True, status="clean", flags=())
