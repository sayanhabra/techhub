"""Provider-agnostic service interfaces for AI Vision Studio (Phase 16.1).

Supports future wiring to:
- Shared Gemini-compatible multimodal AI gateway (`app.modules.ai.providers`)
- Future OpenAI-compatible vision providers
- Local on-device/server image processing
- Dedicated image-generation and image-editing providers
"""

from typing import Protocol

from .schemas import (
    VisionAnalysisResponse,
    VisionEditResponse,
    VisionGenerationResponse,
    VisionOcrResponse,
    VisionTransformResponse,
)


class VisionAnalysisProvider(Protocol):
    async def analyze_image(
        self,
        *,
        image_bytes: bytes,
        mime_type: str,
        prompt: str,
        language: str,
        tool_id: str,
    ) -> VisionAnalysisResponse:
        """Analyze an image and return structured labels/summary."""


class VisionOcrProvider(Protocol):
    async def extract_text(
        self,
        *,
        image_bytes: bytes,
        mime_type: str,
        language: str,
        tool_id: str,
    ) -> VisionOcrResponse:
        """Extract text blocks from an image."""


class ImageTransformProvider(Protocol):
    async def transform_image(
        self,
        *,
        image_bytes: bytes,
        mime_type: str,
        options: dict[str, str],
        tool_id: str,
    ) -> VisionTransformResponse:
        """Run local or server-side image transformation."""


class ImageGenerationProvider(Protocol):
    async def generate_image(
        self,
        *,
        prompt: str,
        options: dict[str, str],
        tool_id: str,
    ) -> VisionGenerationResponse:
        """Generate a new image using a dedicated generation provider."""


class ImageEditingProvider(Protocol):
    async def edit_image(
        self,
        *,
        image_bytes: bytes,
        mime_type: str,
        instruction: str,
        options: dict[str, str],
        tool_id: str,
    ) -> VisionEditResponse:
        """Edit an existing image using a dedicated editing provider."""
