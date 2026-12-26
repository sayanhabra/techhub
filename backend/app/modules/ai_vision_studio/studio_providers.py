"""Separate binary image processing/generation contracts (Phase 16.6).

Keeps binary image generation and editing out of the text-only Chat Completions
contract so dedicated Gemini Imagen / OpenAI-compatible / local providers can
be wired independently.
"""

from typing import Protocol

from .studio_schemas import BackgroundStylePreset, PhotoRestylePreset


class BackgroundRemovalProvider(Protocol):
    async def remove_background(
        self,
        *,
        image_bytes: bytes,
        mime_type: str,
        background_hex: str | None = None,
    ) -> bytes:
        """Return transparent PNG or color-composited image bytes."""


class ImageEnhancementProvider(Protocol):
    async def enhance(
        self,
        *,
        image_bytes: bytes,
        mime_type: str,
        brightness: float = 0.0,
        contrast: float = 0.0,
        sharpness: float = 0.0,
    ) -> bytes:
        """Apply deterministic image enhancement and return output bytes."""


class BackgroundGenerationProvider(Protocol):
    async def generate_background(
        self,
        *,
        subject_bytes: bytes,
        mime_type: str,
        prompt: str,
        style: BackgroundStylePreset,
        aspect_ratio: str,
        max_dimension: int = 1024,
    ) -> bytes:
        """Composite subject onto a newly generated background."""


class PhotoRestyleProvider(Protocol):
    async def restyle(
        self,
        *,
        image_bytes: bytes,
        mime_type: str,
        preset: PhotoRestylePreset,
        instruction: str = "",
        max_dimension: int = 1024,
    ) -> bytes:
        """Restyle an uploaded image using a dedicated image-editing provider."""
