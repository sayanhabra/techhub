"""Admin schemas."""

from pydantic import Field, field_validator

from app.core.storage import ALLOWED_MEDIA_MIME_TYPES, validate_object_key
from app.shared.schemas import APIModel


class AdminMetricsOut(APIModel):
    total_users: int
    active_tools: int
    published_guides: int
    active_media_items: int
    active_offers: int


class GrantAICreditsRequest(APIModel):
    credits: int = Field(ge=1, le=10000)


class MediaUploadUrlRequest(APIModel):
    object_key: str = Field(min_length=3, max_length=255)
    content_type: str = Field(min_length=3, max_length=80)

    @field_validator("object_key")
    @classmethod
    def check_object_key(cls, value: str) -> str:
        return validate_object_key(value)

    @field_validator("content_type")
    @classmethod
    def check_content_type(cls, value: str) -> str:
        normalized = value.strip().lower()
        if normalized not in ALLOWED_MEDIA_MIME_TYPES:
            raise ValueError("Unsupported media content_type")
        return normalized


class MediaUploadUrlResponse(APIModel):
    object_key: str
    upload_url: str
    expires_in_seconds: int
