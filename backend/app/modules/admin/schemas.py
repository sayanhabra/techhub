"""Admin schemas."""

from pydantic import Field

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


class MediaUploadUrlResponse(APIModel):
    object_key: str
    upload_url: str
    expires_in_seconds: int
