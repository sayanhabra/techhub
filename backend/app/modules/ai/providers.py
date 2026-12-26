"""Pluggable AI providers (Stub for zero-cost dev/test + OpenAI-compatible HTTP client)."""

import asyncio
import base64
from dataclasses import dataclass
from typing import Protocol

import httpx

from app.core.config import Settings
from app.core.exceptions import ExternalServiceError


@dataclass(frozen=True)
class AIImageInput:
    """In-memory validated image payload for multimodal requests (never logged)."""

    data: bytes
    mime_type: str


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

    async def complete_multimodal(
        self,
        *,
        system_prompt: str,
        user_prompt: str,
        images: tuple[AIImageInput, ...],
        max_tokens: int = 1024,
        temperature: float = 0.3,
    ) -> AIProviderResult:
        excerpt = " ".join(user_prompt.strip().split())[:180]
        return AIProviderResult(
            output_text=f"[stub-vision images={len(images)}] {excerpt}",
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

    async def complete_multimodal(
        self,
        *,
        system_prompt: str,
        user_prompt: str,
        images: tuple[AIImageInput, ...],
        max_tokens: int = 1024,
        temperature: float = 0.3,
    ) -> AIProviderResult:
        """Send text + base64 images via OpenAI-compatible chat completions."""
        if not self._settings.ai_api_key:
            raise ExternalServiceError("AI provider API key is not configured")
        if not images:
            return await self.complete(
                system_prompt=system_prompt,
                user_prompt=user_prompt,
                max_tokens=max_tokens,
                temperature=temperature,
            )

        content: list[dict[str, object]] = [{"type": "text", "text": user_prompt}]
        for image in images:
            encoded = base64.b64encode(image.data).decode("ascii")
            content.append(
                {
                    "type": "image_url",
                    "image_url": {"url": f"data:{image.mime_type};base64,{encoded}"},
                }
            )

        url = f"{self._settings.ai_api_base_url.rstrip('/')}/chat/completions"
        headers = {
            "Authorization": f"Bearer {self._settings.ai_api_key}",
            "Content-Type": "application/json",
        }
        body = {
            "model": self._settings.ai_default_model,
            "messages": [
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": content},
            ],
            "temperature": temperature,
            "max_tokens": max_tokens,
        }

        last_exc: Exception | None = None
        data: dict | None = None
        for attempt in range(2):
            try:
                async with httpx.AsyncClient(timeout=30.0) as client:
                    response = await client.post(url, headers=headers, json=body)
                    if response.status_code in {429, 502, 503, 504} and attempt == 0:
                        await asyncio.sleep(0.5)
                        continue
                    response.raise_for_status()
                    data = response.json()
                    break
            except httpx.HTTPError as exc:
                last_exc = exc
                if attempt == 0:
                    await asyncio.sleep(0.5)
                    continue
                raise ExternalServiceError("AI vision request failed") from exc

        if data is None:
            raise ExternalServiceError("AI vision request failed") from last_exc

        choices = data.get("choices") or []
        if not choices or "message" not in choices[0]:
            raise ExternalServiceError("Malformed response from AI provider")

        text = str(choices[0]["message"].get("content", "")).strip()
        if not text:
            raise ExternalServiceError("AI provider returned empty output")
        truncated = len(text) > self._settings.ai_max_input_chars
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
