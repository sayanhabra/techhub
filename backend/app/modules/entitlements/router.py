"""Account entitlement and admin-only internal tester management routes."""

import uuid

from fastapi import APIRouter, Depends, status
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_request_settings
from app.core.database import get_db
from app.core.security import get_current_user, require_admin
from app.modules.auth.models import User

from .schemas import (
    EntitlementResponse,
    InternalTesterCreate,
    InternalTesterOut,
    InternalTesterUpdate,
    TesterCreditGrantResponse,
)
from .service import (
    create_tester,
    grant_monthly_tester_credits,
    list_testers,
    resolve_entitlements,
    revoke_tester,
    update_tester,
)

account_router = APIRouter(prefix="/account", tags=["Account Entitlements"])
admin_router = APIRouter(
    prefix="/admin/internal-testers",
    tags=["Admin - Internal Testers"],
    dependencies=[Depends(require_admin)],
)


@account_router.get("/entitlements", response_model=EntitlementResponse)
async def get_my_entitlements(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> EntitlementResponse:
    """Return authoritative entitlements for the authenticated user only."""
    return await resolve_entitlements(db, current_user, settings)


@admin_router.get("", response_model=list[InternalTesterOut])
async def admin_list_testers(
    db: AsyncSession = Depends(get_db),
) -> list[InternalTesterOut]:
    rows = await list_testers(db)
    return [InternalTesterOut.model_validate(r) for r in rows]


@admin_router.post("", response_model=InternalTesterOut, status_code=status.HTTP_201_CREATED)
async def admin_create_tester(
    payload: InternalTesterCreate,
    admin_user: User = Depends(require_admin),
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> InternalTesterOut:
    row = await create_tester(db, payload, admin_user=admin_user, settings=settings)
    return InternalTesterOut.model_validate(row)


@admin_router.patch("/{tester_id}", response_model=InternalTesterOut)
async def admin_update_tester(
    tester_id: uuid.UUID,
    payload: InternalTesterUpdate,
    db: AsyncSession = Depends(get_db),
) -> InternalTesterOut:
    row = await update_tester(db, tester_id, payload)
    return InternalTesterOut.model_validate(row)


@admin_router.delete("/{tester_id}", response_model=InternalTesterOut)
async def admin_revoke_tester(
    tester_id: uuid.UUID,
    db: AsyncSession = Depends(get_db),
) -> InternalTesterOut:
    row = await revoke_tester(db, tester_id)
    return InternalTesterOut.model_validate(row)


@admin_router.post("/{tester_id}/grant-credits", response_model=TesterCreditGrantResponse)
async def admin_grant_tester_credits(
    tester_id: uuid.UUID,
    db: AsyncSession = Depends(get_db),
    settings: Settings = Depends(get_request_settings),
) -> TesterCreditGrantResponse:
    return await grant_monthly_tester_credits(db, tester_id, settings)
