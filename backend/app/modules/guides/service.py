"""Recovery Assistant guides service."""

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.exceptions import ConflictError, NotFoundError
from app.modules.guides.models import RecoveryGuide
from app.modules.guides.schemas import RecoveryGuideCreate


async def list_guides(
    db: AsyncSession,
    *,
    platform: str | None = None,
    published_only: bool = True,
) -> list[RecoveryGuide]:
    stmt = select(RecoveryGuide)
    if published_only:
        stmt = stmt.where(RecoveryGuide.is_published.is_(True))
    if platform:
        stmt = stmt.where(RecoveryGuide.platform == platform)
    stmt = stmt.order_by(RecoveryGuide.sort_order.asc(), RecoveryGuide.title.asc())
    result = await db.execute(stmt)
    return list(result.scalars().all())


async def get_guide_by_slug(db: AsyncSession, slug: str) -> RecoveryGuide:
    result = await db.execute(
        select(RecoveryGuide).where(
            RecoveryGuide.slug == slug,
            RecoveryGuide.is_published.is_(True),
        )
    )
    guide = result.scalar_one_or_none()
    if guide is None:
        raise NotFoundError("Recovery guide not found")
    return guide


async def create_guide(db: AsyncSession, payload: RecoveryGuideCreate) -> RecoveryGuide:
    existing = await db.execute(select(RecoveryGuide).where(RecoveryGuide.slug == payload.slug))
    if existing.scalar_one_or_none() is not None:
        raise ConflictError(f"Guide '{payload.slug}' already exists")
    data = payload.model_dump()
    data["steps_json"] = [step.model_dump() for step in payload.steps_json]
    guide = RecoveryGuide(**data)
    db.add(guide)
    await db.commit()
    await db.refresh(guide)
    return guide
