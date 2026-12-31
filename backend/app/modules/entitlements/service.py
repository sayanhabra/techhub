"""Server-authoritative entitlement resolver and tester credit grant logic."""

import uuid
from datetime import UTC, datetime, timedelta

from sqlalchemy import select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings
from app.core.exceptions import BadRequestError, ConflictError, NotFoundError
from app.modules.ai.service import get_or_refresh_credits, grant_credits_to_source
from app.modules.auth.models import User
from app.modules.subscriptions.service import get_active_subscription

from .models import InternalTester
from .schemas import (
    AccessLevel,
    EntitlementResponse,
    InternalTesterCreate,
    InternalTesterUpdate,
    TesterCreditGrantResponse,
)


def _as_utc(dt: datetime | None) -> datetime | None:
    if dt is None:
        return None
    return dt if dt.tzinfo is not None else dt.replace(tzinfo=UTC)


def is_tester_record_active(
    record: InternalTester | None,
    settings: Settings,
    *,
    now: datetime | None = None,
) -> bool:
    """Return True only when backend config, enabled flag, revocation, and expiry all pass."""
    if not settings.internal_tester_entitlements_enabled or record is None:
        return False
    if not record.enabled or record.revoked_at is not None:
        return False
    current = now or datetime.now(UTC)
    expires = _as_utc(record.expires_at)
    return expires is None or expires > current


async def get_active_tester(
    db: AsyncSession,
    user: User,
    settings: Settings,
) -> InternalTester | None:
    if not user.is_active or not settings.internal_tester_entitlements_enabled:
        return None
    record = (
        await db.execute(select(InternalTester).where(InternalTester.user_id == user.id))
    ).scalar_one_or_none()
    return record if is_tester_record_active(record, settings) else None


async def has_effective_premium(
    db: AsyncSession,
    user: User,
    settings: Settings,
) -> bool:
    """Read-only central premium check safe inside active DB transactions.

    Order: Active Internal Tester -> Active verified UserSubscription -> legacy User.is_premium.
    """
    if await get_active_tester(db, user, settings) is not None:
        return True
    if await get_active_subscription(db, user.id) is not None:
        return True
    return bool(user.is_premium)


async def resolve_entitlements(
    db: AsyncSession,
    user: User,
    settings: Settings,
) -> EntitlementResponse:
    """Resolve authenticated user's authoritative entitlement.

    Order: Active Internal Tester -> Existing Subscription -> Free.
    """
    balance = await get_or_refresh_credits(db, user, settings=settings)
    total_balance = balance.total_available

    tester = await get_active_tester(db, user, settings)
    if tester is not None:
        allowance = tester.ai_credit_allowance
        return EntitlementResponse(
            access_level=AccessLevel.INTERNAL_TESTER,
            is_internal_tester=True,
            premium_enabled=True,
            ads_enabled=False,
            subscription_required=False,
            local_premium_unlimited=True,
            can_access_premium_tools=True,
            can_access_premium_templates=True,
            can_access_premium_export=True,
            can_access_premium_history=True,
            can_use_advanced_ai_tools=True,
            ai_credit_balance=total_balance,
            ai_credit_limit=allowance,
            daily_ai_request_limit=settings.internal_tester_daily_ai_request_limit,
            tester_expires_at=_as_utc(tester.expires_at),
        )

    active_subscription = await get_active_subscription(db, user.id)
    if active_subscription is not None or user.is_premium:
        return EntitlementResponse(
            access_level=AccessLevel.PREMIUM,
            is_internal_tester=False,
            premium_enabled=True,
            ads_enabled=False,
            subscription_required=False,
            local_premium_unlimited=True,
            can_access_premium_tools=True,
            can_access_premium_templates=True,
            can_access_premium_export=True,
            can_access_premium_history=True,
            can_use_advanced_ai_tools=True,
            ai_credit_balance=total_balance,
            ai_credit_limit=max(total_balance, settings.ai_free_daily_credits),
            daily_ai_request_limit=None,
            tester_expires_at=None,
        )

    return EntitlementResponse(
        access_level=AccessLevel.FREE,
        is_internal_tester=False,
        premium_enabled=False,
        ads_enabled=True,
        subscription_required=True,
        local_premium_unlimited=False,
        can_access_premium_tools=False,
        can_access_premium_templates=False,
        can_access_premium_export=False,
        can_access_premium_history=False,
        can_use_advanced_ai_tools=False,
        ai_credit_balance=total_balance,
        ai_credit_limit=settings.ai_free_daily_credits,
        daily_ai_request_limit=None,
        tester_expires_at=None,
    )


async def list_testers(db: AsyncSession) -> list[InternalTester]:
    rows = await db.execute(select(InternalTester).order_by(InternalTester.created_at.desc()))
    return list(rows.scalars().all())


async def create_tester(
    db: AsyncSession,
    payload: InternalTesterCreate,
    *,
    admin_user: User,
    settings: Settings,
) -> InternalTester:
    target = await db.get(User, payload.user_id)
    if target is None:
        raise NotFoundError("User not found")
    existing = (
        await db.execute(select(InternalTester).where(InternalTester.user_id == payload.user_id))
    ).scalar_one_or_none()
    if existing is not None:
        raise ConflictError("Internal tester record already exists for this user")

    default_expiry = datetime.now(UTC) + timedelta(
        days=settings.internal_tester_default_expiry_days
    )
    tester = InternalTester(
        user_id=payload.user_id,
        enabled=payload.enabled,
        expires_at=_as_utc(payload.expires_at) or default_expiry,
        ai_credit_allowance=(
            payload.ai_credit_allowance
            if payload.ai_credit_allowance is not None
            else settings.internal_tester_ai_monthly_credits
        ),
        created_by=admin_user.id,
    )
    db.add(tester)
    await db.commit()
    await db.refresh(tester)
    return tester


async def update_tester(
    db: AsyncSession,
    tester_id: uuid.UUID,
    payload: InternalTesterUpdate,
) -> InternalTester:
    tester = await db.get(InternalTester, tester_id)
    if tester is None:
        raise NotFoundError("Internal tester not found")
    if payload.enabled is not None:
        tester.enabled = payload.enabled
        if payload.enabled:
            tester.revoked_at = None
    if payload.expires_at is not None:
        tester.expires_at = _as_utc(payload.expires_at)
    if payload.ai_credit_allowance is not None:
        tester.ai_credit_allowance = payload.ai_credit_allowance
    await db.commit()
    await db.refresh(tester)
    return tester


async def revoke_tester(db: AsyncSession, tester_id: uuid.UUID) -> InternalTester:
    tester = await db.get(InternalTester, tester_id)
    if tester is None:
        raise NotFoundError("Internal tester not found")
    tester.enabled = False
    tester.revoked_at = datetime.now(UTC)
    await db.commit()
    await db.refresh(tester)
    return tester


async def grant_monthly_tester_credits(
    db: AsyncSession,
    tester_id: uuid.UUID,
    settings: Settings,
    *,
    now: datetime | None = None,
) -> TesterCreditGrantResponse:
    """Idempotently grant monthly tester credits without touching purchased credits."""
    current = now or datetime.now(UTC)
    grant_month = current.strftime("%Y-%m")

    tester = await db.get(InternalTester, tester_id)
    if tester is None:
        raise NotFoundError("Internal tester not found")
    if not is_tester_record_active(tester, settings, now=current):
        raise BadRequestError("Cannot grant credits to an inactive, expired, or revoked tester.")

    target_user = await db.get(User, tester.user_id)
    if target_user is None:
        raise NotFoundError("User not found")

    balance = await get_or_refresh_credits(db, target_user, settings=settings)

    # Atomic guard ensures repeated calls in the same YYYY-MM cannot double-grant.
    claimed = (
        await db.execute(
            update(InternalTester)
            .where(
                InternalTester.id == tester.id,
                (InternalTester.last_grant_month.is_(None))
                | (InternalTester.last_grant_month != grant_month),
            )
            .values(last_grant_month=grant_month)
            .returning(InternalTester.ai_credit_allowance)
        )
    ).first()

    if claimed is None:
        return TesterCreditGrantResponse(
            tester_id=tester.id,
            user_id=tester.user_id,
            grant_month=grant_month,
            credits_granted=0,
            already_granted=True,
            ai_credit_balance=balance.total_available,
        )

    grant_amount = max(0, int(claimed[0]))
    if grant_amount > 0:
        balance = await grant_credits_to_source(
            db,
            target_user.id,
            source="tester",
            amount=grant_amount,
            reason=f"tester_monthly_grant:{grant_month}",
            idempotency_key=f"tester_grant:{tester.id}:{grant_month}",
            settings=settings,
        )
    else:
        await db.commit()
        await db.refresh(balance)
    return TesterCreditGrantResponse(
        tester_id=tester.id,
        user_id=tester.user_id,
        grant_month=grant_month,
        credits_granted=grant_amount,
        already_granted=False,
        ai_credit_balance=balance.total_available,
    )
