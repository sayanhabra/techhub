"""Catalog, tool config, and feature flag schemas."""

import uuid
from typing import Any, Literal

from pydantic import Field

from app.shared.schemas import APIModel


class CategoryOut(APIModel):
    id: uuid.UUID
    slug: str
    name: str
    description: str
    icon_name: str
    accent_hex: str
    sort_order: int
    is_active: bool


class CategoryCreate(APIModel):
    slug: str = Field(min_length=2, max_length=64, pattern=r"^[a-z0-9-]+$")
    name: str = Field(min_length=2, max_length=100)
    description: str = ""
    icon_name: str = Field(default="apps", max_length=64)
    accent_hex: str = Field(default="#2563EB", pattern=r"^#[0-9A-Fa-f]{6}$")
    sort_order: int = 0
    is_active: bool = True


class ToolOut(APIModel):
    id: uuid.UUID
    category_id: uuid.UUID
    slug: str
    name: str
    short_description: str
    icon_name: str
    execution_mode: str
    is_premium: bool
    is_featured: bool
    is_active: bool
    min_app_version: str
    sort_order: int
    config_json: dict[str, Any]


class ToolCreate(APIModel):
    category_id: uuid.UUID
    slug: str = Field(min_length=2, max_length=80, pattern=r"^[a-z0-9-]+$")
    name: str = Field(min_length=2, max_length=120)
    short_description: str = Field(default="", max_length=255)
    icon_name: str = Field(default="build", max_length=64)
    execution_mode: Literal["offline", "online", "hybrid"] = "offline"
    is_premium: bool = False
    is_featured: bool = False
    is_active: bool = True
    min_app_version: str = Field(default="1.0.0", max_length=24)
    sort_order: int = 0
    config_json: dict[str, Any] = Field(default_factory=dict)


class ToolUpdate(APIModel):
    name: str | None = Field(default=None, min_length=2, max_length=120)
    short_description: str | None = Field(default=None, max_length=255)
    icon_name: str | None = Field(default=None, max_length=64)
    execution_mode: Literal["offline", "online", "hybrid"] | None = None
    is_premium: bool | None = None
    is_featured: bool | None = None
    is_active: bool | None = None
    min_app_version: str | None = Field(default=None, max_length=24)
    sort_order: int | None = None
    config_json: dict[str, Any] | None = None


class FeatureFlagOut(APIModel):
    key: str
    is_enabled: bool
    description: str
    payload_json: dict[str, Any]


class FeatureFlagUpsert(APIModel):
    key: str = Field(min_length=2, max_length=80, pattern=r"^[a-z0-9_.-]+$")
    is_enabled: bool
    description: str = Field(default="", max_length=255)
    payload_json: dict[str, Any] = Field(default_factory=dict)


class BootstrapResponse(APIModel):
    """Single startup payload for Flutter offline cache hydration."""

    categories: list[CategoryOut]
    tools: list[ToolOut]
    feature_flags: dict[str, FeatureFlagOut]
    theme_palette: dict[str, str]
