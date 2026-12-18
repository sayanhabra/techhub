"""Notifications & FCM registration service."""

import uuid

from sqlalchemy import or_, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.exceptions import NotFoundError
from app.modules.auth.models import User
from app.modules.notifications.models import DeviceToken, NotificationLog
from app.modules.notifications.schemas import (
    DeviceTokenRegisterRequest,
    NotificationCreate,
)


async def register_device_token(
    db: AsyncSession,
    payload: DeviceTokenRegisterRequest,
    user: User | None = None,
) -> DeviceToken:
    existing = await db.execute(
        select(DeviceToken).where(DeviceToken.fcm_token == payload.fcm_token)
    )
    token = existing.scalar_one_or_none()
    if token is None:
        token = DeviceToken(
            user_id=user.id if user else None,
            fcm_token=payload.fcm_token,
            platform=payload.platform,
            app_version=payload.app_version,
            is_active=True,
        )
        db.add(token)
    else:
        if user is not None:
            token.user_id = user.id
        token.platform = payload.platform
        token.app_version = payload.app_version
        token.is_active = True

    await db.commit()
    await db.refresh(token)
    return token


async def list_user_notifications(
    db: AsyncSession, user: User, *, limit: int = 30
) -> list[NotificationLog]:
    stmt = (
        select(NotificationLog)
        .where(
            or_(
                NotificationLog.user_id == user.id,
                NotificationLog.user_id.is_(None),
            )
        )
        .order_by(NotificationLog.created_at.desc())
        .limit(limit)
    )
    return list((await db.execute(stmt)).scalars().all())


async def mark_notification_read(
    db: AsyncSession, user: User, notification_id: uuid.UUID
) -> NotificationLog:
    notif = await db.get(NotificationLog, notification_id)
    if notif is None or (notif.user_id is not None and notif.user_id != user.id):
        raise NotFoundError("Notification not found")
    notif.is_read = True
    await db.commit()
    await db.refresh(notif)
    return notif


async def create_notification_log(db: AsyncSession, payload: NotificationCreate) -> NotificationLog:
    notif = NotificationLog(**payload.model_dump())
    db.add(notif)
    await db.commit()
    await db.refresh(notif)
    return notif
