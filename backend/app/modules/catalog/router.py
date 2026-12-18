"""Public dynamic catalog and bootstrap routes."""

from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.modules.catalog.schemas import BootstrapResponse, CategoryOut, FeatureFlagOut, ToolOut
from app.modules.catalog.service import (
    get_bootstrap_payload,
    list_categories,
    list_feature_flags,
    list_tools,
)

router = APIRouter(prefix="/catalog", tags=["Catalog"])


@router.get("/bootstrap", response_model=BootstrapResponse)
async def bootstrap(db: AsyncSession = Depends(get_db)) -> BootstrapResponse:
    """Fetch initial app catalog, feature flags, and theme palette in one round-trip."""
    return await get_bootstrap_payload(db)


@router.get("/categories", response_model=list[CategoryOut])
async def get_categories(db: AsyncSession = Depends(get_db)) -> list[CategoryOut]:
    """List active utility categories."""
    rows = await list_categories(db, active_only=True)
    return [CategoryOut.model_validate(row) for row in rows]


@router.get("/tools", response_model=list[ToolOut])
async def get_tools(
    category: str | None = Query(default=None, description="Filter by category slug"),
    execution_mode: str | None = Query(default=None, description="offline | online | hybrid"),
    featured: bool = Query(default=False),
    db: AsyncSession = Depends(get_db),
) -> list[ToolOut]:
    """List active tools with optional filtering."""
    rows = await list_tools(
        db,
        category_slug=category,
        execution_mode=execution_mode,
        featured_only=featured,
        active_only=True,
    )
    return [ToolOut.model_validate(row) for row in rows]


@router.get("/flags", response_model=list[FeatureFlagOut])
async def get_flags(db: AsyncSession = Depends(get_db)) -> list[FeatureFlagOut]:
    """List all remote feature flags."""
    rows = await list_feature_flags(db)
    return [FeatureFlagOut.model_validate(row) for row in rows]
