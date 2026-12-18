"""Notifications & FCM device token schemas."""

import uuid
from datetime import datetime
from typing import Literal

from pydantic import Field

from app.shared.schemas import APIModel


class DeviceTokenRegisterRequest(APIModel):
    fcm_token: str = Field(min_length=10, max_length=255)
    platform: Literal["android", "ios", "web"] = "android"
    app_version: str = Field(default="1.0.0", max_length=24)


class DeviceTokenOut(APIModel):
    id: uuid.UUID
    fcm_token: str
    platform: str
    app_version: str
    is_active: bool


class NotificationCreate(APIModel):
    user_id: uuid.UUID | None = None
    title: str = Field(min_length=2, max_length=160)
    body: str = Field(min_length=2, max_length=2000)
    deep_link: str | None = Field(default=None, max_length=255)


class NotificationOut(APIModel):
    id: uuid.UUID
    user_id: uuid.UUID | None = None
    title: str
    body: str
    deep_link: str | None = None
    is_read: bool
    created_at: datetime
