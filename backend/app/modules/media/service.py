"""Entertainment media service with S3 presigned URL generation."""

import re
import uuid
from pathlib import Path

from sqlalchemy import func, select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.core.exceptions import ConflictError, ForbiddenError, NotFoundError, UnauthorizedError
from app.core.storage import get_storage_service
from app.modules.auth.models import User
from app.modules.entitlements.service import has_effective_premium
from app.modules.media.models import MediaCategory, MediaItem
from app.modules.media.schemas import (
    MediaCategoryCreate,
    MediaDownloadResponse,
    MediaItemCreate,
    MediaItemOut,
)


def to_media_item_out(item: MediaItem) -> MediaItemOut:
    storage = get_storage_service()
    return MediaItemOut(
        id=item.id,
        category_id=item.category_id,
        title=item.title,
        media_type=item.media_type,
        mime_type=item.mime_type,
        file_size_bytes=item.file_size_bytes,
        duration_seconds=item.duration_seconds,
        resolution=item.resolution,
        license_type=item.license_type,
        attribution=item.attribution,
        download_count=item.download_count,
        is_premium=item.is_premium,
        preview_url=storage.build_download_url(item.s3_object_key),
        thumbnail_url=(
            storage.build_download_url(item.thumbnail_object_key)
            if item.thumbnail_object_key
            else None
        ),
    )


async def list_media_categories(
    db: AsyncSession, *, media_type: str | None = None
) -> list[MediaCategory]:
    stmt = select(MediaCategory).where(MediaCategory.is_active.is_(True))
    if media_type:
        stmt = stmt.where(MediaCategory.media_type == media_type)
    stmt = stmt.order_by(MediaCategory.sort_order.asc(), MediaCategory.name.asc())
    return list((await db.execute(stmt)).scalars().all())


async def list_media_items(
    db: AsyncSession,
    *,
    media_type: str | None = None,
    category_slug: str | None = None,
    limit: int = 20,
    offset: int = 0,
) -> tuple[list[MediaItem], int]:
    base = (
        select(MediaItem)
        .join(MediaCategory, MediaItem.category_id == MediaCategory.id)
        .where(MediaItem.is_active.is_(True), MediaCategory.is_active.is_(True))
    )
    count_stmt = (
        select(func.count(MediaItem.id))
        .join(MediaCategory, MediaItem.category_id == MediaCategory.id)
        .where(MediaItem.is_active.is_(True), MediaCategory.is_active.is_(True))
    )

    if media_type:
        base = base.where(MediaItem.media_type == media_type)
        count_stmt = count_stmt.where(MediaItem.media_type == media_type)
    if category_slug:
        base = base.where(MediaCategory.slug == category_slug)
        count_stmt = count_stmt.where(MediaCategory.slug == category_slug)

    total = int((await db.execute(count_stmt)).scalar_one() or 0)
    rows = (
        (
            await db.execute(
                base.order_by(MediaItem.download_count.desc(), MediaItem.created_at.desc())
                .limit(limit)
                .offset(offset)
            )
        )
        .scalars()
        .all()
    )
    return list(rows), total


async def generate_media_download(
    db: AsyncSession, item_id: uuid.UUID, *, user: User | None = None
) -> MediaDownloadResponse:
    stmt = (
        select(MediaItem)
        .join(MediaCategory, MediaItem.category_id == MediaCategory.id)
        .where(
            MediaItem.id == item_id,
            MediaItem.is_active.is_(True),
            MediaCategory.is_active.is_(True),
        )
    )
    item = (await db.execute(stmt)).scalar_one_or_none()
    if item is None:
        raise NotFoundError("Media item not found")

    if item.is_premium:
        if user is None:
            raise UnauthorizedError("Authentication required to download premium media")
        if user.role != "admin" and not await has_effective_premium(db, user, get_settings()):
            raise ForbiddenError("Premium subscription required to download this media item")

    await db.execute(
        update(MediaItem)
        .where(MediaItem.id == item_id)
        .values(download_count=MediaItem.download_count + 1)
    )
    await db.commit()

    storage = get_storage_service()
    settings = get_settings()
    stem = re.sub(r"[^a-z0-9_-]+", "_", item.title.lower()).strip("_-") or "media"
    ext = Path(item.s3_object_key).suffix
    safe_filename = f"{stem}{ext}"
    return MediaDownloadResponse(
        item_id=item.id,
        download_url=storage.build_download_url(item.s3_object_key, filename=safe_filename),
        expires_in_seconds=settings.s3_presigned_expires_seconds,
        license_type=item.license_type,
        attribution=item.attribution,
    )


async def create_media_category(db: AsyncSession, payload: MediaCategoryCreate) -> MediaCategory:
    existing = await db.execute(select(MediaCategory).where(MediaCategory.slug == payload.slug))
    if existing.scalar_one_or_none() is not None:
        raise ConflictError(f"Media category '{payload.slug}' already exists")
    cat = MediaCategory(**payload.model_dump())
    db.add(cat)
    await db.commit()
    await db.refresh(cat)
    return cat


async def create_media_item(db: AsyncSession, payload: MediaItemCreate) -> MediaItem:
    cat = await db.get(MediaCategory, payload.category_id)
    if cat is None:
        raise NotFoundError("Media category not found")
    item = MediaItem(**payload.model_dump())
    db.add(item)
    await db.commit()
    await db.refresh(item)
    return item
