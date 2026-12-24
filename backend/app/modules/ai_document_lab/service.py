"""Service resolving AI Document Lab availability from config and existing FeatureFlags."""

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_settings
from app.modules.ai_document_lab.catalog import (
    CATALOG_VERSION,
    DOCUMENT_LAB_CATEGORIES,
    DOCUMENT_LAB_TOOLS,
    MODULE_FLAG_KEY,
)
from app.modules.ai_document_lab.schemas import (
    DocumentLabAvailability,
    DocumentLabCategoryOut,
    DocumentLabFeaturesResponse,
    DocumentLabToolOut,
)
from app.modules.catalog.models import FeatureFlag


async def get_document_lab_features(
    db: AsyncSession,
    *,
    settings: Settings | None = None,
) -> DocumentLabFeaturesResponse:
    """Return catalog metadata merged with runtime settings and existing feature_flags."""
    cfg = settings or get_settings()

    flag_keys = [MODULE_FLAG_KEY, *(tool.feature_flag_key for tool in DOCUMENT_LAB_TOOLS)]
    result = await db.execute(select(FeatureFlag).where(FeatureFlag.key.in_(flag_keys)))
    db_flags = {row.key: row.is_enabled for row in result.scalars().all()}

    module_enabled = cfg.ai_document_lab_enabled and db_flags.get(MODULE_FLAG_KEY, True)

    counts_by_category: dict[str, int] = {}
    for tool in DOCUMENT_LAB_TOOLS:
        counts_by_category[tool.category_id] = counts_by_category.get(tool.category_id, 0) + 1

    categories = [
        DocumentLabCategoryOut(
            category_id=cat.category_id,
            title_key=cat.title_key,
            description_key=cat.description_key,
            icon_name=cat.icon_name,
            accent_hex=cat.accent_hex,
            sort_order=cat.sort_order,
            tool_count=counts_by_category.get(cat.category_id, 0),
        )
        for cat in sorted(DOCUMENT_LAB_CATEGORIES, key=lambda c: c.sort_order)
    ]

    tools: list[DocumentLabToolOut] = []
    for tool in DOCUMENT_LAB_TOOLS:
        availability: DocumentLabAvailability = tool.default_availability
        if not module_enabled:
            availability = "disabled"
        elif tool.feature_flag_key in db_flags and not db_flags[tool.feature_flag_key]:
            availability = "disabled"

        tools.append(
            DocumentLabToolOut(
                tool_id=tool.tool_id,
                category_id=tool.category_id,
                title_key=tool.title_key,
                description_key=tool.description_key,
                icon_name=tool.icon_name,
                route_id=tool.route_id,
                feature_flag_key=tool.feature_flag_key,
                availability=availability,
                is_premium=tool.is_premium,
                requires_auth=tool.requires_auth,
                credit_config_ref=tool.credit_config_ref,
                sort_order=tool.sort_order,
            )
        )

    return DocumentLabFeaturesResponse(
        module_enabled=module_enabled,
        module_flag_key=MODULE_FLAG_KEY,
        version=CATALOG_VERSION,
        categories=categories,
        tools=tools,
    )
