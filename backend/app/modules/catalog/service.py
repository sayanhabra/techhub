"""Catalog service for categories, dynamic tools, and remote feature flags."""

import uuid

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.exceptions import ConflictError, NotFoundError
from app.modules.catalog.models import Category, FeatureFlag, Tool
from app.modules.catalog.schemas import (
    BootstrapResponse,
    CategoryCreate,
    CategoryOut,
    FeatureFlagOut,
    FeatureFlagUpsert,
    ToolCreate,
    ToolOut,
    ToolUpdate,
)

TECHHUB_BRAND_PALETTE: dict[str, str] = {
    "primary": "#2563EB",
    "secondary": "#22D3EE",
    "accent": "#F59E0B",
    "light_background": "#F8FAFC",
    "dark_background": "#0B1220",
    "light_surface": "#FFFFFF",
    "dark_surface": "#151F32",
}


async def list_categories(db: AsyncSession, *, active_only: bool = True) -> list[Category]:
    stmt = select(Category)
    if active_only:
        stmt = stmt.where(Category.is_active.is_(True))
    stmt = stmt.order_by(Category.sort_order.asc(), Category.name.asc())
    result = await db.execute(stmt)
    return list(result.scalars().all())


async def list_tools(
    db: AsyncSession,
    *,
    category_slug: str | None = None,
    execution_mode: str | None = None,
    featured_only: bool = False,
    active_only: bool = True,
) -> list[Tool]:
    stmt = select(Tool).join(Category, Tool.category_id == Category.id)
    if active_only:
        stmt = stmt.where(Tool.is_active.is_(True), Category.is_active.is_(True))
    if featured_only:
        stmt = stmt.where(Tool.is_featured.is_(True))
    if execution_mode:
        stmt = stmt.where(Tool.execution_mode == execution_mode)
    if category_slug:
        stmt = stmt.where(Category.slug == category_slug)
    stmt = stmt.order_by(Tool.sort_order.asc(), Tool.name.asc())
    result = await db.execute(stmt)
    return list(result.scalars().all())


async def list_feature_flags(db: AsyncSession) -> list[FeatureFlag]:
    result = await db.execute(select(FeatureFlag).order_by(FeatureFlag.key.asc()))
    return list(result.scalars().all())


async def get_bootstrap_payload(db: AsyncSession) -> BootstrapResponse:
    """Return active categories, tools, feature flags, and official brand palette."""
    categories = await list_categories(db, active_only=True)
    tools = await list_tools(db, active_only=True)
    flags = await list_feature_flags(db)
    return BootstrapResponse(
        categories=[CategoryOut.model_validate(c) for c in categories],
        tools=[ToolOut.model_validate(t) for t in tools],
        feature_flags={f.key: FeatureFlagOut.model_validate(f) for f in flags},
        theme_palette=TECHHUB_BRAND_PALETTE,
    )


async def create_category(db: AsyncSession, payload: CategoryCreate) -> Category:
    existing = await db.execute(select(Category).where(Category.slug == payload.slug))
    if existing.scalar_one_or_none() is not None:
        raise ConflictError(f"Category '{payload.slug}' already exists")
    category = Category(**payload.model_dump())
    db.add(category)
    await db.commit()
    await db.refresh(category)
    return category


async def create_tool(db: AsyncSession, payload: ToolCreate) -> Tool:
    cat = await db.get(Category, payload.category_id)
    if cat is None:
        raise NotFoundError("Category not found")
    existing = await db.execute(select(Tool).where(Tool.slug == payload.slug))
    if existing.scalar_one_or_none() is not None:
        raise ConflictError(f"Tool '{payload.slug}' already exists")
    tool = Tool(**payload.model_dump())
    db.add(tool)
    await db.commit()
    await db.refresh(tool)
    return tool


async def update_tool(db: AsyncSession, tool_id: uuid.UUID, payload: ToolUpdate) -> Tool:
    tool = await db.get(Tool, tool_id)
    if tool is None:
        raise NotFoundError("Tool not found")
    for field, value in payload.model_dump(exclude_none=True).items():
        setattr(tool, field, value)
    await db.commit()
    await db.refresh(tool)
    return tool


async def upsert_feature_flag(db: AsyncSession, payload: FeatureFlagUpsert) -> FeatureFlag:
    result = await db.execute(select(FeatureFlag).where(FeatureFlag.key == payload.key))
    flag = result.scalar_one_or_none()
    if flag is None:
        flag = FeatureFlag(**payload.model_dump())
        db.add(flag)
    else:
        flag.is_enabled = payload.is_enabled
        flag.description = payload.description
        flag.payload_json = payload.payload_json
    await db.commit()
    await db.refresh(flag)
    return flag
