"""Pluggable AI providers (Stub for zero-cost dev/test + OpenAI-compatible HTTP client)."""

from dataclasses import dataclass
from typing import Protocol

import httpx

from app.core.config import Settings
from app.core.exceptions import ExternalServiceError


@dataclass(frozen=True)
class AIProviderResult:
    output_text: str
    provider: str
    model_name: str
    estimated_cost_usd: float
    prompt_tokens: int | None = None
    completion_tokens: int | None = None
    finish_reason: str | None = None
    truncated: bool = False


class AIProvider(Protocol):
    async def complete(
        self,
        *,
        system_prompt: str,
        user_prompt: str,
        max_tokens: int = 2048,
        temperature: float = 0.4,
    ) -> AIProviderResult:
        """Run a text completion request."""


class StubAIProvider:
    """Deterministic local AI stub for offline development, testing, and fallback."""

    def __init__(self, model_name: str = "techhub-stub-v1") -> None:
        self.model_name = model_name

    async def complete(
        self,
        *,
        system_prompt: str,
        user_prompt: str,
        max_tokens: int = 2048,
        temperature: float = 0.4,
    ) -> AIProviderResult:
        excerpt = " ".join(user_prompt.strip().split())[:220]
        return AIProviderResult(
            output_text=f"[{system_prompt.split('.')[0]}] {excerpt}",
            provider="stub",
            model_name=self.model_name,
            estimated_cost_usd=0.0,
        )


class OpenAICompatibleProvider:
    """HTTP adapter for OpenAI-compatible chat completion APIs."""

    def __init__(self, settings: Settings) -> None:
        self._settings = settings

    async def complete(
        self,
        *,
        system_prompt: str,
        user_prompt: str,
        max_tokens: int = 2048,
        temperature: float = 0.4,
    ) -> AIProviderResult:
        if not self._settings.ai_api_key:
            raise ExternalServiceError("AI provider API key is not configured")

        url = f"{self._settings.ai_api_base_url.rstrip('/')}/chat/completions"
        headers = {
            "Authorization": f"Bearer {self._settings.ai_api_key}",
            "Content-Type": "application/json",
        }
        body = {
            "model": self._settings.ai_default_model,
            "messages": [
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": user_prompt},
            ],
            "temperature": temperature,
            "max_tokens": max_tokens,
        }

        try:
            async with httpx.AsyncClient(timeout=25.0) as client:
                response = await client.post(url, headers=headers, json=body)
                response.raise_for_status()
                data = response.json()
        except httpx.HTTPError as exc:
            raise ExternalServiceError("AI upstream request failed") from exc

        choices = data.get("choices") or []
        if not choices or "message" not in choices[0]:
            raise ExternalServiceError("Malformed response from AI provider")

        text = str(choices[0]["message"].get("content", "")).strip()
        if not text:
            raise ExternalServiceError("AI provider returned empty output")
        truncated=len(text)>self._settings.ai_max_input_chars
        if truncated:
            text = text[: self._settings.ai_max_input_chars]
        usage = data.get("usage") or {}
        total_tokens = int(usage.get("total_tokens") or 0)
        estimated_cost = round(total_tokens * 0.0000006, 6)

        return AIProviderResult(
            output_text=text,
            provider="openai_compatible",
            model_name=self._settings.ai_default_model,
            estimated_cost_usd=estimated_cost,
            truncated=truncated,
            prompt_tokens=usage.get("prompt_tokens"),
            completion_tokens=usage.get("completion_tokens"),
            finish_reason=choices[0].get("finish_reason"),
        )


def get_ai_provider(settings: Settings) -> AIProvider:
    """Resolve the configured AI provider implementation."""
    if settings.ai_provider == "openai_compatible":
        return OpenAICompatibleProvider(settings)
    return StubAIProvider()
