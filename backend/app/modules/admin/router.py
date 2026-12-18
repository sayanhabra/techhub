"""Admin management routes protected by strict admin RBAC."""

import uuid

from fastapi import APIRouter, Depends, status
from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.core.database import get_db
from app.core.exceptions import NotFoundError
from app.core.security import require_admin
from app.core.storage import get_storage_service
from app.modules.admin.schemas import (
    AdminMetricsOut,
    GrantAICreditsRequest,
    MediaUploadUrlRequest,
    MediaUploadUrlResponse,
)
from app.modules.ai.schemas import AICreditBalanceOut
from app.modules.ai.service import add_paid_credits, to_credit_balance_out
from app.modules.auth.models import User
from app.modules.catalog.models import Tool
from app.modules.catalog.schemas import (
    CategoryCreate,
    CategoryOut,
    FeatureFlagOut,
    FeatureFlagUpsert,
    ToolCreate,
    ToolOut,
    ToolUpdate,
)
from app.modules.catalog.service import (
    create_category,
    create_tool,
    update_tool,
    upsert_feature_flag,
)
from app.modules.guides.models import RecoveryGuide
from app.modules.guides.schemas import RecoveryGuideCreate, RecoveryGuideOut
from app.modules.guides.service import create_guide
from app.modules.media.models import MediaItem
from app.modules.media.schemas import (
    MediaCategoryCreate,
    MediaCategoryOut,
    MediaItemCreate,
    MediaItemOut,
)
from app.modules.media.service import (
    create_media_category,
    create_media_item,
    to_media_item_out,
)
from app.modules.notifications.schemas import NotificationCreate, NotificationOut
from app.modules.notifications.service import create_notification_log
from app.modules.offers.models import Offer
from app.modules.offers.schemas import OfferCreate, OfferOut
from app.modules.offers.service import create_offer

router = APIRouter(
    prefix="/admin",
    tags=["Admin"],
    dependencies=[Depends(require_admin)],
)


@router.get("/metrics", response_model=AdminMetricsOut)
async def get_admin_metrics(db: AsyncSession = Depends(get_db)) -> AdminMetricsOut:
    """High-level platform counts for the admin dashboard."""
    users_count = int((await db.execute(select(func.count(User.id)))).scalar_one() or 0)
    tools_count = int(
        (await db.execute(select(func.count(Tool.id)).where(Tool.is_active.is_(True)))).scalar_one()
        or 0
    )
    guides_count = int(
        (
            await db.execute(
                select(func.count(RecoveryGuide.id)).where(RecoveryGuide.is_published.is_(True))
            )
        ).scalar_one()
        or 0
    )
    media_count = int(
        (
            await db.execute(select(func.count(MediaItem.id)).where(MediaItem.is_active.is_(True)))
        ).scalar_one()
        or 0
    )
    offers_count = int(
        (
            await db.execute(select(func.count(Offer.id)).where(Offer.is_active.is_(True)))
        ).scalar_one()
        or 0
    )
    return AdminMetricsOut(
        total_users=users_count,
        active_tools=tools_count,
        published_guides=guides_count,
        active_media_items=media_count,
        active_offers=offers_count,
    )


@router.post("/categories", response_model=CategoryOut, status_code=status.HTTP_201_CREATED)
async def admin_create_category(
    payload: CategoryCreate, db: AsyncSession = Depends(get_db)
) -> CategoryOut:
    cat = await create_category(db, payload)
    return CategoryOut.model_validate(cat)


@router.post("/tools", response_model=ToolOut, status_code=status.HTTP_201_CREATED)
async def admin_create_tool(payload: ToolCreate, db: AsyncSession = Depends(get_db)) -> ToolOut:
    tool = await create_tool(db, payload)
    return ToolOut.model_validate(tool)


@router.patch("/tools/{tool_id}", response_model=ToolOut)
async def admin_update_tool(
    tool_id: uuid.UUID,
    payload: ToolUpdate,
    db: AsyncSession = Depends(get_db),
) -> ToolOut:
    tool = await update_tool(db, tool_id, payload)
    return ToolOut.model_validate(tool)


@router.put("/flags", response_model=FeatureFlagOut)
async def admin_upsert_flag(
    payload: FeatureFlagUpsert, db: AsyncSession = Depends(get_db)
) -> FeatureFlagOut:
    flag = await upsert_feature_flag(db, payload)
    return FeatureFlagOut.model_validate(flag)


@router.post("/guides", response_model=RecoveryGuideOut, status_code=status.HTTP_201_CREATED)
async def admin_create_guide(
    payload: RecoveryGuideCreate, db: AsyncSession = Depends(get_db)
) -> RecoveryGuideOut:
    guide = await create_guide(db, payload)
    return RecoveryGuideOut.model_validate(guide)


@router.post(
    "/media/categories", response_model=MediaCategoryOut, status_code=status.HTTP_201_CREATED
)
async def admin_create_media_category(
    payload: MediaCategoryCreate, db: AsyncSession = Depends(get_db)
) -> MediaCategoryOut:
    cat = await create_media_category(db, payload)
    return MediaCategoryOut.model_validate(cat)


@router.post("/media/upload-url", response_model=MediaUploadUrlResponse)
async def admin_presign_media_upload(payload: MediaUploadUrlRequest) -> MediaUploadUrlResponse:
    storage = get_storage_service()
    settings = get_settings()
    return MediaUploadUrlResponse(
        object_key=payload.object_key,
        upload_url=storage.build_upload_url(payload.object_key, payload.content_type),
        expires_in_seconds=settings.s3_presigned_expires_seconds,
    )


@router.post("/media/items", response_model=MediaItemOut, status_code=status.HTTP_201_CREATED)
async def admin_create_media_item(
    payload: MediaItemCreate, db: AsyncSession = Depends(get_db)
) -> MediaItemOut:
    item = await create_media_item(db, payload)
    return to_media_item_out(item)


@router.post("/offers", response_model=OfferOut, status_code=status.HTTP_201_CREATED)
async def admin_create_offer(payload: OfferCreate, db: AsyncSession = Depends(get_db)) -> OfferOut:
    offer = await create_offer(db, payload)
    return OfferOut.model_validate(offer)


@router.post("/notifications", response_model=NotificationOut, status_code=status.HTTP_201_CREATED)
async def admin_send_notification(
    payload: NotificationCreate, db: AsyncSession = Depends(get_db)
) -> NotificationOut:
    notif = await create_notification_log(db, payload)
    return NotificationOut.model_validate(notif)


@router.post("/users/{user_id}/ai-credits", response_model=AICreditBalanceOut)
async def admin_grant_ai_credits(
    user_id: uuid.UUID,
    payload: GrantAICreditsRequest,
    db: AsyncSession = Depends(get_db),
) -> AICreditBalanceOut:
    user = await db.get(User, user_id)
    if user is None:
        raise NotFoundError("User not found")
    balance = await add_paid_credits(db, user_id, payload.credits)
    return to_credit_balance_out(balance)
