"""Notifications & device token API routes."""

import uuid

from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.security import get_current_user, get_optional_current_user
from app.modules.auth.models import User
from app.modules.notifications.schemas import (
    DeviceTokenOut,
    DeviceTokenRegisterRequest,
    NotificationOut,
)
from app.modules.notifications.service import (
    list_user_notifications,
    mark_notification_read,
    register_device_token,
)

router = APIRouter(prefix="/notifications", tags=["Notifications"])


@router.post("/devices", response_model=DeviceTokenOut)
async def register_device(
    payload: DeviceTokenRegisterRequest,
    user: User | None = Depends(get_optional_current_user),
    db: AsyncSession = Depends(get_db),
) -> DeviceTokenOut:
    """Register or refresh an FCM device token (works for guest or signed-in users)."""
    row = await register_device_token(db, payload, user=user)
    return DeviceTokenOut.model_validate(row)


@router.get("", response_model=list[NotificationOut])
async def get_notifications(
    limit: int = Query(default=30, ge=1, le=100),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> list[NotificationOut]:
    """List personal and broadcast notifications for the authenticated user."""
    rows = await list_user_notifications(db, current_user, limit=limit)
    return [NotificationOut.model_validate(r) for r in rows]


@router.post("/{notification_id}/read", response_model=NotificationOut)
async def read_notification(
    notification_id: uuid.UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> NotificationOut:
    """Mark a notification as read."""
    row = await mark_notification_read(db, current_user, notification_id)
    return NotificationOut.model_validate(row)
