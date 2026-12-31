"""Server-authoritative AI credit recharge verification, consumption, and history service."""

from __future__ import annotations

import logging
import uuid
from datetime import UTC, datetime

from sqlalchemy import func, select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings
from app.core.exceptions import BadRequestError, ConflictError, NotFoundError
from app.modules.ai.models import AICreditLedgerEntry
from app.modules.ai.service import get_or_refresh_credits, grant_credits_to_source
from app.modules.auth.models import User
from app.modules.subscriptions.providers import hash_purchase_token, mask_purchase_token
from app.modules.subscriptions.token_crypto import (
    decrypt_purchase_token,
    encrypt_purchase_token_if_configured,
)

from .models import CreditPack, CreditPurchase
from .providers import OneTimePurchaseProvider, get_one_time_purchase_provider
from .schemas import (
    CreditLedgerEntryOut,
    CreditPackOut,
    CreditPurchaseOut,
    CreditRechargeVerifyRequest,
    CreditRechargeVerifyResponse,
    PaginatedCreditHistoryOut,
    PaginatedPurchaseHistoryOut,
)

logger = logging.getLogger("techhub.credit_recharge")

# Provisional development placeholder credit packs (no hardcoded commercial prices).
DEFAULT_CREDIT_PACKS: tuple[tuple[str, str, str, str, int, int], ...] = (
    (
        "credits_100",
        "techhub_credits_100",
        "100 AI Credits",
        "Starter one-time AI credit pack (provisional quantity).",
        100,
        10,
    ),
    (
        "credits_250",
        "techhub_credits_250",
        "250 AI Credits",
        "Standard one-time AI credit pack (provisional quantity).",
        250,
        20,
    ),
    (
        "credits_600",
        "techhub_credits_600",
        "600 AI Credits",
        "Value one-time AI credit pack (provisional quantity).",
        600,
        30,
    ),
)


async def ensure_default_credit_packs(db: AsyncSession) -> list[CreditPack]:
    """Idempotently ensure the default configurable credit packs exist."""
    packs: list[CreditPack] = []
    created = False
    for code, product_id, name, desc, credits, order in DEFAULT_CREDIT_PACKS:
        pack = (
            await db.execute(select(CreditPack).where(CreditPack.code == code))
        ).scalar_one_or_none()
        if pack is None:
            pack = CreditPack(
                code=code,
                google_play_product_id=product_id,
                display_name=name,
                description=desc,
                credits=credits,
                active=True,
                sort_order=order,
            )
            db.add(pack)
            created = True
        packs.append(pack)

    if created:
        try:
            await db.commit()
        except IntegrityError:
            await db.rollback()
            packs = list(
                (await db.execute(select(CreditPack).order_by(CreditPack.sort_order.asc())))
                .scalars()
                .all()
            )
        else:
            for p in packs:
                await db.refresh(p)
    return sorted(packs, key=lambda p: p.sort_order)


async def list_credit_packs(db: AsyncSession, settings: Settings) -> list[CreditPackOut]:
    packs = await ensure_default_credit_packs(db)
    configured = settings.google_play_subscription_provider in {"google_play", "mock"}
    return [
        CreditPackOut(
            id=p.id,
            code=p.code,
            google_play_product_id=p.google_play_product_id,
            display_name=p.display_name,
            description=p.description,
            credits=p.credits,
            active=p.active,
            sort_order=p.sort_order,
            configured=configured,
        )
        for p in packs
        if p.active
    ]


async def verify_and_grant_credit_purchase(
    db: AsyncSession,
    user: User,
    payload: CreditRechargeVerifyRequest,
    settings: Settings,
    *,
    provider: OneTimePurchaseProvider | None = None,
    now: datetime | None = None,
) -> CreditRechargeVerifyResponse:
    """Verify a consumable credit pack token, grant credits idempotently, and consume."""
    current = now or datetime.now(UTC)
    await ensure_default_credit_packs(db)

    pack = (
        await db.execute(
            select(CreditPack).where(CreditPack.google_play_product_id == payload.product_id)
        )
    ).scalar_one_or_none()
    if pack is None or not pack.active:
        raise BadRequestError("Unsupported or inactive AI credit pack product ID.")

    token_hash = hash_purchase_token(payload.purchase_token)
    masked = mask_purchase_token(payload.purchase_token)
    logger.info("Verifying credit purchase token=%s user=%s", masked, user.id)

    # Pre-check ownership before calling external Google Play API.
    existing = (
        await db.execute(
            select(CreditPurchase).where(CreditPurchase.purchase_token_hash == token_hash)
        )
    ).scalar_one_or_none()
    if existing is not None and existing.user_id != user.id:
        raise ConflictError("Purchase token is already linked to another account.")

    active_provider = provider or get_one_time_purchase_provider(settings)
    # External HTTP call executes OUTSIDE any DB row lock.
    verified = await active_provider.verify_product_purchase(
        purchase_token=payload.purchase_token,
        product_id=payload.product_id,
        package_name=settings.google_play_package_name,
    )
    if verified.package_name != settings.google_play_package_name:
        raise BadRequestError("Purchase package name does not match TechHub+.")
    if verified.product_id != pack.google_play_product_id:
        raise BadRequestError("Purchase product ID does not match expected credit pack.")

    enc_token, enc_key_id = encrypt_purchase_token_if_configured(payload.purchase_token, settings)

    if existing is None:
        purchase = CreditPurchase(
            user_id=user.id,
            pack_id=pack.id,
            google_play_product_id=pack.google_play_product_id,
            provider=verified.provider,
            purchase_token_hash=token_hash,
            purchase_token_encrypted=enc_token,
            purchase_token_key_id=enc_key_id,
            external_order_id=verified.external_order_id,
            purchase_state=verified.purchase_state,
            acknowledgement_state=verified.acknowledgement_state,
            consumption_state=verified.consumption_state,
            granted_credits=0,
            purchased_at=verified.purchased_at,
            verified_at=current,
            consumed_at=current if verified.consumption_state == "consumed" else None,
        )
        db.add(purchase)
        try:
            await db.commit()
            await db.refresh(purchase)
        except IntegrityError:
            await db.rollback()
            existing = (
                await db.execute(
                    select(CreditPurchase).where(CreditPurchase.purchase_token_hash == token_hash)
                )
            ).scalar_one_or_none()
            if existing is None or existing.user_id != user.id:
                raise ConflictError(
                    "Purchase token is already linked to another account."
                ) from None
            purchase = existing
    else:
        purchase = existing
        if purchase.purchase_state != "revoked":
            purchase.purchase_state = verified.purchase_state
        purchase.acknowledgement_state = verified.acknowledgement_state
        purchase.external_order_id = verified.external_order_id or purchase.external_order_id
        purchase.verified_at = current
        if verified.consumption_state == "consumed" and purchase.consumption_state != "consumed":
            purchase.consumption_state = "consumed"
            purchase.consumed_at = current
        await db.commit()
        await db.refresh(purchase)

    credits_granted = 0
    already_granted = purchase.granted_credits > 0
    idempotency_key = f"credit_purchase:{token_hash}"

    if purchase.purchase_state == "purchased":
        prior_entry = (
            await db.execute(
                select(AICreditLedgerEntry.id).where(
                    AICreditLedgerEntry.idempotency_key == idempotency_key
                )
            )
        ).scalar_one_or_none()
        if prior_entry is None:
            await grant_credits_to_source(
                db,
                user.id,
                source="purchased",
                amount=int(pack.credits),
                reason=f"credit_pack:{pack.code}",
                idempotency_key=idempotency_key,
                settings=settings,
            )
            purchase.granted_credits = int(pack.credits)
            credits_granted = int(pack.credits)
            already_granted = False
            await db.commit()
            await db.refresh(purchase)
        else:
            already_granted = True
            if purchase.granted_credits == 0:
                purchase.granted_credits = int(pack.credits)
                await db.commit()
                await db.refresh(purchase)

        # Consume verified purchase on Google Play idempotently.
        if purchase.consumption_state != "consumed":
            consumed = await active_provider.consume_product_purchase(
                purchase_token=payload.purchase_token,
                product_id=pack.google_play_product_id,
                package_name=settings.google_play_package_name,
            )
            if consumed:
                purchase.consumption_state = "consumed"
                purchase.consumed_at = current
                purchase.last_error = None
            else:
                purchase.consumption_state = "consume_pending_retry"
                purchase.last_error = "Temporary Google Play consumption failure; retry safe."
            await db.commit()
            await db.refresh(purchase)

    balance = await get_or_refresh_credits(db, user, settings=settings)
    return CreditRechargeVerifyResponse(
        purchase=CreditPurchaseOut.model_validate(purchase),
        credits_granted=credits_granted,
        already_granted=already_granted,
        purchased_credits_balance=int(balance.purchased_credits),
        total_available_credits=balance.total_available,
        needs_consume_retry=purchase.consumption_state == "consume_pending_retry",
    )


async def retry_consume_credit_purchase(
    db: AsyncSession,
    user: User,
    purchase_id: uuid.UUID,
    settings: Settings,
    *,
    provider: OneTimePurchaseProvider | None = None,
) -> CreditPurchaseOut:
    """Safely retry Google Play consumption without ever granting duplicate credits."""
    purchase = await db.get(CreditPurchase, purchase_id)
    if purchase is None or purchase.user_id != user.id:
        raise NotFoundError("Credit purchase not found.")
    if purchase.purchase_state != "purchased":
        raise BadRequestError("Only verified purchased records can be consumed.")
    if purchase.consumption_state == "consumed":
        return CreditPurchaseOut.model_validate(purchase)
    if not purchase.purchase_token_encrypted:
        raise BadRequestError(
            "Stored encrypted token unavailable; retry via /credits/google-play/verify."
        )

    raw_token = decrypt_purchase_token(purchase.purchase_token_encrypted, settings)
    active_provider = provider or get_one_time_purchase_provider(settings)
    consumed = await active_provider.consume_product_purchase(
        purchase_token=raw_token,
        product_id=purchase.google_play_product_id,
        package_name=settings.google_play_package_name,
    )
    if consumed:
        purchase.consumption_state = "consumed"
        purchase.consumed_at = datetime.now(UTC)
        purchase.last_error = None
    else:
        purchase.consumption_state = "consume_pending_retry"
        purchase.last_error = "Temporary Google Play consumption failure; retry safe."
    await db.commit()
    await db.refresh(purchase)
    return CreditPurchaseOut.model_validate(purchase)


async def mark_credit_purchase_revoked(
    db: AsyncSession,
    purchase_id: uuid.UUID,
    *,
    reason: str = "google_play_revoked",
) -> dict[str, object]:
    """Safe internal interface for future RTDN revocation/refund processing (Phase M.6).

    Never creates negative balances or silently deducts free/subscription credits.
    """
    purchase = await db.get(CreditPurchase, purchase_id)
    if purchase is None:
        raise NotFoundError("Credit purchase not found.")
    if purchase.purchase_state == "revoked":
        return {"purchase_id": str(purchase.id), "already_revoked": True, "affected_ledger": 0}

    purchase.purchase_state = "revoked"
    purchase.revoked_at = datetime.now(UTC)
    purchase.last_error = reason[:240]
    idempotency_key = f"credit_purchase:{purchase.purchase_token_hash}"
    ledger_rows = (
        await db.execute(
            select(AICreditLedgerEntry.id).where(
                AICreditLedgerEntry.idempotency_key == idempotency_key
            )
        )
    ).scalars().all()
    await db.commit()
    return {
        "purchase_id": str(purchase.id),
        "already_revoked": False,
        "granted_credits": purchase.granted_credits,
        "affected_ledger": len(ledger_rows),
        "policy": "manual_review_required_no_negative_balance",
    }


async def list_user_credit_history(
    db: AsyncSession,
    user_id: uuid.UUID,
    *,
    limit: int = 20,
    offset: int = 0,
) -> PaginatedCreditHistoryOut:
    total = int(
        (
            await db.execute(
                select(func.count(AICreditLedgerEntry.id)).where(
                    AICreditLedgerEntry.user_id == user_id
                )
            )
        ).scalar_one()
        or 0
    )
    rows = (
        (
            await db.execute(
                select(AICreditLedgerEntry)
                .where(AICreditLedgerEntry.user_id == user_id)
                .order_by(AICreditLedgerEntry.created_at.desc())
                .limit(limit)
                .offset(offset)
            )
        )
        .scalars()
        .all()
    )
    return PaginatedCreditHistoryOut(
        items=[CreditLedgerEntryOut.model_validate(r) for r in rows],
        total=total,
        limit=limit,
        offset=offset,
    )


async def list_user_purchase_history(
    db: AsyncSession,
    user_id: uuid.UUID,
    *,
    limit: int = 20,
    offset: int = 0,
) -> PaginatedPurchaseHistoryOut:
    total = int(
        (
            await db.execute(
                select(func.count(CreditPurchase.id)).where(CreditPurchase.user_id == user_id)
            )
        ).scalar_one()
        or 0
    )
    rows = (
        (
            await db.execute(
                select(CreditPurchase)
                .where(CreditPurchase.user_id == user_id)
                .order_by(CreditPurchase.created_at.desc())
                .limit(limit)
                .offset(offset)
            )
        )
        .scalars()
        .all()
    )
    return PaginatedPurchaseHistoryOut(
        items=[CreditPurchaseOut.model_validate(r) for r in rows],
        total=total,
        limit=limit,
        offset=offset,
    )
