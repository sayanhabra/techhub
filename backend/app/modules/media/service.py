"""Entertainment media service with S3 presigned URL generation."""

import uuid

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.core.exceptions import ConflictError, NotFoundError
from app.core.storage import get_storage_service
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
    base = select(MediaItem).where(MediaItem.is_active.is_(True))
    count_stmt = select(func.count(MediaItem.id)).where(MediaItem.is_active.is_(True))

    if media_type:
        base = base.where(MediaItem.media_type == media_type)
        count_stmt = count_stmt.where(MediaItem.media_type == media_type)
    if category_slug:
        base = base.join(MediaCategory, MediaItem.category_id == MediaCategory.id).where(
            MediaCategory.slug == category_slug
        )
        count_stmt = count_stmt.join(
            MediaCategory, MediaItem.category_id == MediaCategory.id
        ).where(MediaCategory.slug == category_slug)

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


async def generate_media_download(db: AsyncSession, item_id: uuid.UUID) -> MediaDownloadResponse:
    item = await db.get(MediaItem, item_id)
    if item is None or not item.is_active:
        raise NotFoundError("Media item not found")

    item.download_count += 1
    await db.commit()

    storage = get_storage_service()
    settings = get_settings()
    safe_filename = f"{item.title.lower().replace(' ', '_')}"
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
