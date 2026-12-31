"""Server-authoritative subscription lifecycle and idempotent credit grant service."""

import logging
import uuid
from datetime import UTC, datetime

from sqlalchemy import select, update
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_settings
from app.core.exceptions import BadRequestError, ConflictError, NotFoundError
from app.modules.ai.service import (
    get_or_refresh_credits,
    get_reserved_credits,
    grant_credits_to_source,
    to_credit_balance_out,
)
from app.modules.auth.models import User

from .models import SubscriptionPlan, UserSubscription
from .providers import (
    SubscriptionVerificationProvider,
    get_subscription_provider,
    hash_purchase_token,
    mask_purchase_token,
)
from .schemas import (
    BillingPeriod,
    CurrentSubscriptionOut,
    GooglePlayVerifyRequest,
    SubscriptionCreditGrantResponse,
    SubscriptionPlanOut,
    SubscriptionStatus,
    SubscriptionVerifyResponse,
    UserSubscriptionOut,
)
from .token_crypto import encrypt_purchase_token_if_configured

logger = logging.getLogger("techhub.subscriptions")


def _as_utc(dt: datetime | None) -> datetime | None:
    if dt is None:
        return None
    return dt if dt.tzinfo is not None else dt.replace(tzinfo=UTC)


def is_subscription_active(
    subscription: UserSubscription | None,
    *,
    now: datetime | None = None,
) -> bool:
    """Return True when subscription grants Premium access at `now`.

    - ACTIVE / GRACE_PERIOD: active while period_end is absent or in the future.
    - CANCELLED: remains active until current_period_end passes (paid-through access).
    - PENDING / EXPIRED / REVOKED: never active.
    """
    if subscription is None:
        return False
    status = subscription.status.lower()
    if status not in {
        SubscriptionStatus.ACTIVE.value,
        SubscriptionStatus.GRACE_PERIOD.value,
        SubscriptionStatus.CANCELLED.value,
    }:
        return False
    current = _as_utc(now) or datetime.now(UTC)
    period_end = _as_utc(subscription.current_period_end)
    if period_end is None:
        return status in {SubscriptionStatus.ACTIVE.value, SubscriptionStatus.GRACE_PERIOD.value}
    return period_end > current


async def get_active_subscription(
    db: AsyncSession,
    user_id: uuid.UUID,
    *,
    now: datetime | None = None,
) -> UserSubscription | None:
    """Return the user's most relevant active subscription, if any."""
    current = _as_utc(now) or datetime.now(UTC)
    rows = (
        await db.execute(
            select(UserSubscription)
            .where(
                UserSubscription.user_id == user_id,
                UserSubscription.status.in_(
                    [
                        SubscriptionStatus.ACTIVE.value,
                        SubscriptionStatus.GRACE_PERIOD.value,
                        SubscriptionStatus.CANCELLED.value,
                    ]
                ),
            )
            .order_by(UserSubscription.current_period_end.desc())
        )
    ).scalars().all()
    for sub in rows:
        if is_subscription_active(sub, now=current):
            return sub
    return None


async def grant_subscription_period_credits(
    db: AsyncSession,
    subscription_id: uuid.UUID,
    period_key: str,
    *,
    settings: Settings | None = None,
    now: datetime | None = None,
) -> SubscriptionCreditGrantResponse:
    """Idempotently grant subscription credits once per (subscription, period_key).

    Only valid for active subscriptions (`active` or `grace_period`).
    Never called from unverified client payloads.
    """
    cfg = settings or get_settings()
    current = _as_utc(now) or datetime.now(UTC)
    cleaned_key = period_key.strip()
    if not cleaned_key or len(cleaned_key) > 64:
        raise BadRequestError("Invalid subscription period key")

    sub = await db.get(UserSubscription, subscription_id)
    if sub is None:
        raise NotFoundError("Subscription not found")
    if sub.status not in {SubscriptionStatus.ACTIVE.value, SubscriptionStatus.GRACE_PERIOD.value}:
        raise BadRequestError("Cannot grant credits for an inactive subscription")
    if not is_subscription_active(sub, now=current):
        raise BadRequestError("Subscription billing period has expired")

    plan = await db.get(SubscriptionPlan, sub.plan_id)
    if plan is None or not plan.active:
        raise BadRequestError("Associated subscription plan is unavailable")

    target_user = await db.get(User, sub.user_id)
    if target_user is None:
        raise NotFoundError("User not found")

    balance = await get_or_refresh_credits(db, target_user, settings=cfg)

    # Atomic guard ensures repeated calls for the same period_key cannot double-grant.
    claimed = (
        await db.execute(
            update(UserSubscription)
            .where(
                UserSubscription.id == sub.id,
                (UserSubscription.last_grant_period_key.is_(None))
                | (UserSubscription.last_grant_period_key != cleaned_key),
            )
            .values(last_grant_period_key=cleaned_key)
            .returning(UserSubscription.id)
        )
    ).first()

    if claimed is None:
        return SubscriptionCreditGrantResponse(
            subscription_id=sub.id,
            user_id=sub.user_id,
            period_key=cleaned_key,
            credits_granted=0,
            already_granted=True,
            ai_credit_balance=balance.total_available,
        )

    grant_amount = max(0, int(plan.monthly_ai_credits))
    if grant_amount > 0:
        balance = await grant_credits_to_source(
            db,
            target_user.id,
            source="subscription",
            amount=grant_amount,
            reason=f"subscription_grant:{plan.code}:{cleaned_key}",
            idempotency_key=f"sub_grant:{sub.id}:{cleaned_key}",
            settings=cfg,
        )
    else:
        await db.commit()
        await db.refresh(balance)

    return SubscriptionCreditGrantResponse(
        subscription_id=sub.id,
        user_id=sub.user_id,
        period_key=cleaned_key,
        credits_granted=grant_amount,
        already_granted=False,
        ai_credit_balance=balance.total_available,
    )


async def expire_elapsed_subscriptions(
    db: AsyncSession,
    *,
    now: datetime | None = None,
) -> int:
    """Transition subscriptions whose current_period_end has elapsed to `expired`.

    Does NOT delete purchased credits, bonus credits, or internal tester grants.
    """
    current = _as_utc(now) or datetime.now(UTC)
    result = await db.execute(
        update(UserSubscription)
        .where(
            UserSubscription.status.in_(
                [
                    SubscriptionStatus.ACTIVE.value,
                    SubscriptionStatus.GRACE_PERIOD.value,
                    SubscriptionStatus.CANCELLED.value,
                ]
            ),
            UserSubscription.current_period_end.is_not(None),
            UserSubscription.current_period_end <= current,
        )
        .values(status=SubscriptionStatus.EXPIRED.value, auto_renewing=False)
        .execution_options(synchronize_session=False)
    )
    await db.commit()
    return int(result.rowcount or 0)


async def ensure_default_plans(
    db: AsyncSession,
    settings: Settings,
) -> list[SubscriptionPlan]:
    """Idempotently ensure TechHub+ Premium Monthly and Yearly plans exist."""
    product_id = settings.techhub_premium_product_id
    desired = [
        (
            "premium_monthly",
            "TechHub+ Premium Monthly",
            "Monthly recurring Premium access with monthly AI credit allowance.",
            BillingPeriod.MONTHLY.value,
            settings.techhub_premium_monthly_base_plan_id,
            settings.premium_monthly_ai_credits,
        ),
        (
            "premium_yearly",
            "TechHub+ Premium Yearly",
            "Yearly recurring Premium access with monthly AI credit allowance.",
            BillingPeriod.YEARLY.value,
            settings.techhub_premium_yearly_base_plan_id,
            settings.premium_yearly_monthly_ai_credits,
        ),
    ]
    plans: list[SubscriptionPlan] = []
    created_any = False
    for code, name, desc, period, base_plan, monthly_credits in desired:
        plan = (
            await db.execute(select(SubscriptionPlan).where(SubscriptionPlan.code == code))
        ).scalar_one_or_none()
        if plan is None:
            plan = SubscriptionPlan(
                code=code,
                display_name=name,
                description=desc,
                billing_period=period,
                monthly_ai_credits=monthly_credits,
                google_play_product_id=f"{product_id}:{base_plan}",
                base_plan_id=base_plan,
                active=True,
            )
            db.add(plan)
            created_any = True
        plans.append(plan)
    if created_any:
        try:
            await db.commit()
        except IntegrityError:
            await db.rollback()
            plans = list(
                (
                    await db.execute(
                        select(SubscriptionPlan).where(
                            SubscriptionPlan.code.in_(["premium_monthly", "premium_yearly"])
                        )
                    )
                )
                .scalars()
                .all()
            )
        else:
            for p in plans:
                await db.refresh(p)
    return plans


def _plan_to_out(plan: SubscriptionPlan, settings: Settings) -> SubscriptionPlanOut:
    raw_gp = plan.google_play_product_id or ""
    public_product = raw_gp.split(":", 1)[0] if raw_gp else settings.techhub_premium_product_id
    configured = settings.google_play_subscription_provider in {"google_play", "mock"}
    return SubscriptionPlanOut(
        id=plan.id,
        code=plan.code,
        display_name=plan.display_name,
        description=plan.description,
        monthly_ai_credits=plan.monthly_ai_credits,
        billing_period=plan.billing_period,
        google_play_product_id=public_product,
        base_plan_id=plan.base_plan_id,
        active=plan.active,
        configured=configured,
    )


async def list_subscription_plans(
    db: AsyncSession,
    settings: Settings,
) -> list[SubscriptionPlanOut]:
    plans = await ensure_default_plans(db, settings)
    return [_plan_to_out(p, settings) for p in plans if p.active]


async def grant_due_monthly_subscription_credits(
    db: AsyncSession,
    user_id: uuid.UUID,
    settings: Settings,
    *,
    now: datetime | None = None,
) -> SubscriptionCreditGrantResponse | None:
    """Idempotently grant the current UTC month's credits for an active/grace subscription.

    Safe to call from both scheduled jobs and lazy reads (e.g. GET /subscriptions/current).
    Yearly plans receive 100 credits/month per period key (never 1,200 upfront).
    """
    current = _as_utc(now) or datetime.now(UTC)
    active_sub = await get_active_subscription(db, user_id, now=current)
    if active_sub is None or active_sub.status not in {
        SubscriptionStatus.ACTIVE.value,
        SubscriptionStatus.GRACE_PERIOD.value,
    }:
        return None
    period_key = current.strftime("%Y-%m")
    return await grant_subscription_period_credits(
        db, active_sub.id, period_key, settings=settings, now=current
    )


async def get_current_subscription_summary(
    db: AsyncSession,
    user: User,
    settings: Settings,
) -> CurrentSubscriptionOut:
    from app.modules.entitlements.service import resolve_entitlements

    await grant_due_monthly_subscription_credits(db, user.id, settings)
    entitlement = await resolve_entitlements(db, user, settings)
    active_sub = await get_active_subscription(db, user.id)
    balance = await get_or_refresh_credits(db, user, settings=settings)
    reserved = await get_reserved_credits(db, user.id)
    monthly_allowance = 0
    if active_sub is not None:
        plan = await db.get(SubscriptionPlan, active_sub.plan_id)
        if plan is not None:
            monthly_allowance = int(plan.monthly_ai_credits)

    return CurrentSubscriptionOut(
        has_active_subscription=active_sub is not None,
        effective_access_level=entitlement.access_level.value,
        premium_enabled=entitlement.premium_enabled,
        subscription=UserSubscriptionOut.model_validate(active_sub) if active_sub else None,
        monthly_ai_credit_allowance=monthly_allowance,
        wallet=to_credit_balance_out(balance, reserved_credits=reserved),
    )


async def verify_and_sync_google_play_subscription(
    db: AsyncSession,
    user: User,
    payload: GooglePlayVerifyRequest,
    settings: Settings,
    *,
    provider: SubscriptionVerificationProvider | None = None,
    now: datetime | None = None,
) -> SubscriptionVerifyResponse:
    """Verify a Google Play purchase token server-side and sync subscription state."""
    from app.modules.entitlements.service import resolve_entitlements

    current = _as_utc(now) or datetime.now(UTC)
    if payload.product_id.strip() != settings.techhub_premium_product_id:
        raise BadRequestError("Unsupported subscription product ID.")

    active_provider = provider or get_subscription_provider(settings)
    masked = mask_purchase_token(payload.purchase_token)
    token_hash = hash_purchase_token(payload.purchase_token)
    logger.info("Verifying subscription token=%s user=%s", masked, user.id)

    verified = await active_provider.verify_subscription(
        purchase_token=payload.purchase_token,
        product_id=payload.product_id,
        base_plan_id=payload.base_plan_id,
        package_name=settings.google_play_package_name,
    )

    if verified.package_name != settings.google_play_package_name:
        raise BadRequestError("Purchase package name does not match TechHub+.")
    if verified.product_id != settings.techhub_premium_product_id:
        raise BadRequestError("Purchase product ID does not match expected Premium product.")

    plans = await ensure_default_plans(db, settings)
    plan_by_base = {p.base_plan_id: p for p in plans}
    matched_plan = plan_by_base.get(verified.base_plan_id)
    if matched_plan is None:
        raise BadRequestError("Purchase base plan ID does not match an active plan.")

    # Reject cross-user purchase token replay atomically.
    existing = (
        await db.execute(
            select(UserSubscription).where(UserSubscription.purchase_token_hash == token_hash)
        )
    ).scalar_one_or_none()
    if existing is not None and existing.user_id != user.id:
        raise ConflictError("Purchase token is already linked to another account.")

    # Reject cross-user linked purchase token replay if Google reports a linked token.
    if verified.linked_purchase_token_hash:
        linked_existing = (
            await db.execute(
                select(UserSubscription).where(
                    UserSubscription.purchase_token_hash == verified.linked_purchase_token_hash
                )
            )
        ).scalar_one_or_none()
        if linked_existing is not None and linked_existing.user_id != user.id:
            raise ConflictError("Linked purchase token is already linked to another account.")

    enc_token, enc_key_id = encrypt_purchase_token_if_configured(
        payload.purchase_token, settings
    )

    if existing is None:
        sub = UserSubscription(
            user_id=user.id,
            plan_id=matched_plan.id,
            status=verified.status.value,
            provider=verified.provider,
            google_play_product_id=verified.product_id,
            base_plan_id=verified.base_plan_id,
            purchase_token_hash=token_hash,
            purchase_token_encrypted=enc_token,
            purchase_token_key_id=enc_key_id,
            provider_subscription_reference=verified.external_order_id,
            external_order_id=verified.external_order_id,
            acknowledgement_state=verified.acknowledgement_state,
            current_period_start=verified.current_period_start,
            current_period_end=verified.current_period_end,
            auto_renewing=verified.auto_renewing,
            cancelled_at=verified.cancelled_at,
            last_verified_at=current,
        )
        db.add(sub)
        try:
            await db.commit()
            await db.refresh(sub)
        except IntegrityError:
            await db.rollback()
            existing = (
                await db.execute(
                    select(UserSubscription).where(
                        UserSubscription.purchase_token_hash == token_hash
                    )
                )
            ).scalar_one_or_none()
            if existing is None or existing.user_id != user.id:
                raise ConflictError(
                    "Purchase token is already linked to another account."
                ) from None
            sub = existing
    else:
        sub = existing
        sub.plan_id = matched_plan.id
        sub.status = verified.status.value
        sub.provider = verified.provider
        sub.google_play_product_id = verified.product_id
        sub.base_plan_id = verified.base_plan_id
        sub.external_order_id = verified.external_order_id
        sub.acknowledgement_state = verified.acknowledgement_state
        sub.current_period_start = verified.current_period_start
        sub.current_period_end = verified.current_period_end
        sub.auto_renewing = verified.auto_renewing
        sub.cancelled_at = verified.cancelled_at
        sub.last_verified_at = current
        await db.commit()
        await db.refresh(sub)

    credits_granted = 0
    already_granted = False
    period_key = current.strftime("%Y-%m")
    if sub.status in {
        SubscriptionStatus.ACTIVE.value,
        SubscriptionStatus.GRACE_PERIOD.value,
    } and is_subscription_active(sub, now=current):
        grant_res = await grant_subscription_period_credits(
            db, sub.id, period_key, settings=settings, now=current
        )
        credits_granted = grant_res.credits_granted
        already_granted = grant_res.already_granted

    entitlement = await resolve_entitlements(db, user, settings)
    balance = await get_or_refresh_credits(db, user, settings=settings)

    # Attempt server-side Google Play acknowledgment only for verified active/grace purchases.
    needs_ack = (
        sub.status in {SubscriptionStatus.ACTIVE.value, SubscriptionStatus.GRACE_PERIOD.value}
        and verified.acknowledgement_state == "ACKNOWLEDGEMENT_STATE_PENDING"
    )
    if needs_ack:
        acked = await active_provider.acknowledge_subscription(
            purchase_token=payload.purchase_token,
            product_id=verified.product_id,
            package_name=settings.google_play_package_name,
        )
        if acked:
            sub.acknowledgement_state = "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED"
            await db.commit()
            await db.refresh(sub)
            needs_ack = False

    return SubscriptionVerifyResponse(
        subscription=UserSubscriptionOut.model_validate(sub),
        effective_access_level=entitlement.access_level.value,
        premium_enabled=entitlement.premium_enabled,
        credits_granted=credits_granted,
        already_granted=already_granted,
        ai_credit_balance=balance.total_available,
        needs_acknowledgement=needs_ack,
    )


async def restore_google_play_subscription(
    db: AsyncSession,
    user: User,
    payload: GooglePlayVerifyRequest,
    settings: Settings,
    *,
    provider: SubscriptionVerificationProvider | None = None,
) -> SubscriptionVerifyResponse:
    """Restore a subscription via server-side verification (never transfers ownership)."""
    return await verify_and_sync_google_play_subscription(
        db, user, payload, settings, provider=provider
    )
