"""Notifications & FCM registration service."""

import uuid

from sqlalchemy import or_, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.exceptions import ForbiddenError, NotFoundError
from app.modules.auth.models import User
from app.modules.notifications.models import DeviceToken, NotificationLog, NotificationRead
from app.modules.notifications.schemas import (
    DeviceTokenRegisterRequest,
    NotificationCreate,
    NotificationOut,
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
        if token.user_id is not None and user is None:
            raise ForbiddenError("Authentication required to update an existing user device token")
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
) -> list[NotificationOut]:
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
    rows = list((await db.execute(stmt)).scalars().all())
    if not rows:
        return []

    notif_ids = [r.id for r in rows]
    read_rows = await db.execute(
        select(NotificationRead.notification_id).where(
            NotificationRead.user_id == user.id,
            NotificationRead.notification_id.in_(notif_ids),
        )
    )
    read_ids = set(read_rows.scalars().all())

    return [
        NotificationOut(
            id=row.id,
            user_id=row.user_id,
            title=row.title,
            body=row.body,
            deep_link=row.deep_link,
            is_read=bool(row.is_read or row.id in read_ids),
            created_at=row.created_at,
        )
        for row in rows
    ]


async def mark_notification_read(
    db: AsyncSession, user: User, notification_id: uuid.UUID
) -> NotificationOut:
    notif = await db.get(NotificationLog, notification_id)
    if notif is None or (notif.user_id is not None and notif.user_id != user.id):
        raise NotFoundError("Notification not found")

    if notif.user_id == user.id:
        notif.is_read = True

    existing_read = (
        await db.execute(
            select(NotificationRead).where(
                NotificationRead.notification_id == notif.id,
                NotificationRead.user_id == user.id,
            )
        )
    ).scalar_one_or_none()
    if existing_read is None:
        try:
            async with db.begin_nested():
                db.add(NotificationRead(notification_id=notif.id, user_id=user.id))
                await db.flush()
        except IntegrityError:
            pass

    await db.commit()
    await db.refresh(notif)
    return NotificationOut(
        id=notif.id,
        user_id=notif.user_id,
        title=notif.title,
        body=notif.body,
        deep_link=notif.deep_link,
        is_read=True,
        created_at=notif.created_at,
    )


async def create_notification_log(db: AsyncSession, payload: NotificationCreate) -> NotificationLog:
    notif = NotificationLog(**payload.model_dump())
    db.add(notif)
    await db.commit()
    await db.refresh(notif)
    return notif
