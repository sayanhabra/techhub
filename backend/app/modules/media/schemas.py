"""Entertainment media schemas."""

import uuid
from typing import Literal

from pydantic import Field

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
    file_size_bytes: int = Field(default=0, ge=0)
    duration_seconds: int | None = Field(default=None, ge=1, le=300)
    resolution: str | None = Field(default=None, max_length=32)
    license_type: Literal["original", "public_domain", "cc0", "licensed"] = "cc0"
    attribution: str = ""
    is_premium: bool = False
    is_active: bool = True


class MediaDownloadResponse(APIModel):
    item_id: uuid.UUID
    download_url: str
    expires_in_seconds: int
    license_type: str
    attribution: str
