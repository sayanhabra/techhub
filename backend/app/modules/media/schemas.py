"""Entertainment media schemas."""

import uuid
from typing import Literal

from pydantic import Field, field_validator

from app.core.storage import (
    ALLOWED_MEDIA_MIME_TYPES,
    MAX_MEDIA_FILE_SIZE_BYTES,
    validate_object_key,
)
from app.shared.schemas import APIModel


class MediaCategoryOut(APIModel):
    id: uuid.UUID
    slug: str
    name: str
    media_type: str
    sort_order: int


class MediaCategoryCreate(APIModel):
    slug: str = Field(min_length=2, max_length=64, pattern=r"^[a-z0-9-]+$")
    name: str = Field(min_length=2, max_length=100)
    media_type: Literal["ringtone", "notification", "alarm", "wallpaper"]
    sort_order: int = 0
    is_active: bool = True


class MediaItemOut(APIModel):
    id: uuid.UUID
    category_id: uuid.UUID
    title: str
    media_type: str
    mime_type: str
    file_size_bytes: int
    duration_seconds: int | None = None
    resolution: str | None = None
    license_type: str
    attribution: str
    download_count: int
    is_premium: bool
    preview_url: str
    thumbnail_url: str | None = None


class MediaItemCreate(APIModel):
    category_id: uuid.UUID
    title: str = Field(min_length=2, max_length=160)
    media_type: Literal["ringtone", "notification", "alarm", "wallpaper"]
    s3_object_key: str = Field(min_length=3, max_length=255)
    thumbnail_object_key: str | None = Field(default=None, max_length=255)
    mime_type: str = Field(min_length=3, max_length=80)
    file_size_bytes: int = Field(default=0, ge=0, le=MAX_MEDIA_FILE_SIZE_BYTES)
    duration_seconds: int | None = Field(default=None, ge=1, le=300)
    resolution: str | None = Field(default=None, max_length=32)
    license_type: Literal["original", "public_domain", "cc0", "licensed"] = "cc0"
    attribution: str = ""
    is_premium: bool = False
    is_active: bool = True

    @field_validator("s3_object_key")
    @classmethod
    def check_s3_object_key(cls, value: str) -> str:
        return validate_object_key(value)

    @field_validator("thumbnail_object_key")
    @classmethod
    def check_thumbnail_object_key(cls, value: str | None) -> str | None:
        if value is None:
            return None
        return validate_object_key(value)

    @field_validator("mime_type")
    @classmethod
    def check_mime_type(cls, value: str) -> str:
        normalized = value.strip().lower()
        if normalized not in ALLOWED_MEDIA_MIME_TYPES:
            raise ValueError("Unsupported media mime_type")
        return normalized


class MediaDownloadResponse(APIModel):
    item_id: uuid.UUID
    download_url: str
    expires_in_seconds: int
    license_type: str
    attribution: str
