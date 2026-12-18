"""Public Entertainment media routes (ringtones, notification sounds, alarm tones, wallpapers)."""

import uuid

from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.rate_limit import rate_limit
from app.core.security import get_optional_current_user
from app.modules.auth.models import User
from app.modules.media.schemas import MediaCategoryOut, MediaDownloadResponse, MediaItemOut
from app.modules.media.service import (
    generate_media_download,
    list_media_categories,
    list_media_items,
    to_media_item_out,
)
from app.shared.schemas import PaginatedResponse

router = APIRouter(prefix="/media", tags=["Entertainment Media"])


@router.get("/categories", response_model=list[MediaCategoryOut])
async def get_media_categories(
    media_type: str | None = Query(default=None),
    db: AsyncSession = Depends(get_db),
) -> list[MediaCategoryOut]:
    rows = await list_media_categories(db, media_type=media_type)
    return [MediaCategoryOut.model_validate(r) for r in rows]


@router.get("/items", response_model=PaginatedResponse[MediaItemOut])
async def get_media_items(
    media_type: str | None = Query(default=None),
    category: str | None = Query(default=None, description="Media category slug"),
    limit: int = Query(default=20, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    db: AsyncSession = Depends(get_db),
) -> PaginatedResponse[MediaItemOut]:
    rows, total = await list_media_items(
        db,
        media_type=media_type,
        category_slug=category,
        limit=limit,
        offset=offset,
    )
    return PaginatedResponse(
        items=[to_media_item_out(r) for r in rows],
        total=total,
        limit=limit,
        offset=offset,
    )


media_download_limit = rate_limit("media_download", lambda s: s.rate_limit_public_action_per_minute)


@router.post(
    "/items/{item_id}/download",
    response_model=MediaDownloadResponse,
    dependencies=[Depends(media_download_limit)],
)
async def download_media_item(
    item_id: uuid.UUID,
    current_user: User | None = Depends(get_optional_current_user),
    db: AsyncSession = Depends(get_db),
) -> MediaDownloadResponse:
    """Issue a time-limited download URL and record a privacy-safe download counter."""
    return await generate_media_download(db, item_id, user=current_user)
