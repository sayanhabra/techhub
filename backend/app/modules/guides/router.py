"""Public Recovery Assistant guide endpoints."""

from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.modules.guides.schemas import RecoveryGuideOut
from app.modules.guides.service import get_guide_by_slug, list_guides

router = APIRouter(prefix="/guides", tags=["Recovery Guides"])


@router.get("", response_model=list[RecoveryGuideOut])
async def get_guides(
    platform: str | None = Query(default=None, description="whatsapp|instagram|snapchat|android"),
    db: AsyncSession = Depends(get_db),
) -> list[RecoveryGuideOut]:
    """List published recovery and backup guides."""
    rows = await list_guides(db, platform=platform, published_only=True)
    return [RecoveryGuideOut.model_validate(r) for r in rows]


@router.get("/{slug}", response_model=RecoveryGuideOut)
async def get_guide(slug: str, db: AsyncSession = Depends(get_db)) -> RecoveryGuideOut:
    """Fetch full step-by-step instructions for a single recovery guide."""
    guide = await get_guide_by_slug(db, slug)
    return RecoveryGuideOut.model_validate(guide)
