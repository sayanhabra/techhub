"""Structured output extraction and safety validation for AI Writing Lab."""

import re

_CODE_FENCE_PATTERN = re.compile(r"^```(?:json)?\s*\n?(.*?)\n?\s*```$", re.DOTALL | re.IGNORECASE)


def extract_json_payload(raw_text: str) -> str:
    """Safely extract JSON text from raw or markdown-fenced model output."""
    text = raw_text.strip()
    if not text:
        raise ValueError("Model returned empty output")

    match = _CODE_FENCE_PATTERN.match(text)
    if match:
        return match.group(1).strip()

    # Fallback: locate the outermost JSON object if wrapped with brief prose.
    start = text.find("{")
    end = text.rfind("}")
    if start != -1 and end > start:
        return text[start : end + 1].strip()
    return text


def validate_completion_envelope(
    *,
    output_text: str,
    finish_reason: str | None,
    truncated: bool,
    completion_tokens: int | None,
    max_output_tokens: int,
    max_response_chars: int = 24000,
) -> None:
    """Reject empty, truncated, oversized, or abnormally terminated responses."""
    if truncated:
        raise ValueError("Provider output was truncated")
    if not output_text or not output_text.strip():
        raise ValueError("Provider output was empty")
    if len(output_text) > max_response_chars:
        raise ValueError("Provider output exceeded maximum allowed size")
    if finish_reason not in (None, "stop"):
        raise ValueError("Provider stopped abnormally")
    if completion_tokens is not None and not 0 < completion_tokens <= max_output_tokens:
        raise ValueError("Provider completion token count exceeded tool budget")
