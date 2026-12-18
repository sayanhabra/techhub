"""Public & authenticated Recovery Assistant guide endpoints."""

from typing import Literal

from fastapi import APIRouter, Depends, Path, Query
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.security import get_current_user
from app.modules.auth.models import User
from app.modules.guides.schemas import (
    GuideBookmarkOut,
    GuideCategoryOut,
    GuideProgressOut,
    GuideProgressUpdateRequest,
    RecoveryGuideOut,
)
from app.modules.guides.service import (
    get_guide_by_slug,
    list_guide_categories,
    list_guides,
    list_user_bookmarks,
    list_user_progress,
    remove_user_bookmark,
    serialize_guide,
    upsert_user_bookmark,
    upsert_user_progress,
)
from app.shared.schemas import MessageResponse, PaginatedResponse

router = APIRouter(prefix="/guides", tags=["Recovery Guides"])


@router.get("", response_model=list[RecoveryGuideOut])
async def get_guides(
    platform: str | None = Query(default=None),
    category: str | None = Query(default=None),
    q: str | None = Query(default=None, max_length=120),
    featured: bool | None = Query(default=None),
    difficulty: str | None = Query(default=None),
    lang: str = Query(default="en", min_length=2, max_length=12),
    sort: Literal["order", "updated", "read_time"] = Query(default="order"),
    limit: int = Query(default=50, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    db: AsyncSession = Depends(get_db),
) -> list[RecoveryGuideOut]:
    """List published recovery and backup guides with filtering and localization."""
    rows, _ = await list_guides(
        db,
        platform=platform,
        category=category,
        q=q,
        featured=featured,
        difficulty=difficulty,
        lang=lang,
        sort=sort,
        limit=limit,
        offset=offset,
        published_only=True,
    )
    return rows


@router.get("/categories", response_model=list[GuideCategoryOut])
async def get_guide_categories(
    lang: str = Query(default="en", min_length=2, max_length=12),
    db: AsyncSession = Depends(get_db),
) -> list[GuideCategoryOut]:
    """List active recovery guide categories with published counts."""
    return await list_guide_categories(db, lang=lang)


@router.get("/browse", response_model=PaginatedResponse[RecoveryGuideOut])
async def browse_guides(
    platform: str | None = Query(default=None),
    category: str | None = Query(default=None),
    q: str | None = Query(default=None, max_length=120),
    featured: bool | None = Query(default=None),
    difficulty: str | None = Query(default=None),
    lang: str = Query(default="en", min_length=2, max_length=12),
    sort: Literal["order", "updated", "read_time"] = Query(default="order"),
    limit: int = Query(default=20, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    db: AsyncSession = Depends(get_db),
) -> PaginatedResponse[RecoveryGuideOut]:
    """Paginated recovery guide listing with search, category, difficulty, and localization."""
    items, total = await list_guides(
        db,
        platform=platform,
        category=category,
        q=q,
        featured=featured,
        difficulty=difficulty,
        lang=lang,
        sort=sort,
        limit=limit,
        offset=offset,
        published_only=True,
    )
    return PaginatedResponse(items=items, total=total, limit=limit, offset=offset)


@router.get("/me/bookmarks", response_model=list[GuideBookmarkOut])
async def get_my_guide_bookmarks(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> list[GuideBookmarkOut]:
    rows = await list_user_bookmarks(db, current_user)
    return [GuideBookmarkOut.model_validate(r) for r in rows]


@router.get("/me/progress", response_model=list[GuideProgressOut])
async def get_my_guide_progress(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> list[GuideProgressOut]:
    return await list_user_progress(db, current_user)


@router.get("/{slug}", response_model=RecoveryGuideOut)
async def get_guide(
    slug: str = Path(min_length=2, max_length=100),
    lang: str = Query(default="en", min_length=2, max_length=12),
    db: AsyncSession = Depends(get_db),
) -> RecoveryGuideOut:
    """Fetch full step-by-step instructions for a single recovery guide."""
    guide = await get_guide_by_slug(db, slug)
    return serialize_guide(guide, lang=lang)


@router.put("/{slug}/bookmark", response_model=GuideBookmarkOut)
async def put_guide_bookmark(
    slug: str = Path(min_length=2, max_length=100),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> GuideBookmarkOut:
    bookmark = await upsert_user_bookmark(db, current_user, slug)
    return GuideBookmarkOut.model_validate(bookmark)


@router.delete("/{slug}/bookmark", response_model=MessageResponse)
async def delete_guide_bookmark(
    slug: str = Path(min_length=2, max_length=100),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    await remove_user_bookmark(db, current_user, slug)
    return MessageResponse(message="Guide bookmark removed")


@router.put("/{slug}/progress", response_model=GuideProgressOut)
async def put_guide_progress(
    payload: GuideProgressUpdateRequest,
    slug: str = Path(min_length=2, max_length=100),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> GuideProgressOut:
    return await upsert_user_progress(db, current_user, slug, payload.completed_steps)
