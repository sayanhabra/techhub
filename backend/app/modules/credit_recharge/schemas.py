"""Pydantic schemas for AI credit packs and consumable recharge purchases."""

import uuid
from datetime import datetime
from typing import Literal

from pydantic import Field

from app.shared.schemas import APIModel


class CreditPackOut(APIModel):
    id: uuid.UUID
    code: str
    google_play_product_id: str
    display_name: str
    description: str
    credits: int
    active: bool
    sort_order: int
    configured: bool = False


class CreditPurchaseOut(APIModel):
    id: uuid.UUID
    user_id: uuid.UUID
    pack_id: uuid.UUID
    google_play_product_id: str
    provider: str
    external_order_id: str | None = None
    purchase_state: str
    acknowledgement_state: str
    consumption_state: str
    granted_credits: int
    purchased_at: datetime | None = None
    verified_at: datetime | None = None
    consumed_at: datetime | None = None
    revoked_at: datetime | None = None
    last_error: str | None = None
    created_at: datetime


class CreditRechargeVerifyRequest(APIModel):
    """Minimal client payload — user identity and credit quantity are server-derived."""

    purchase_token: str = Field(min_length=8, max_length=2048)
    product_id: str = Field(min_length=1, max_length=120)
    platform: Literal["android"] = "android"


class CreditRechargeVerifyResponse(APIModel):
    purchase: CreditPurchaseOut
    credits_granted: int
    already_granted: bool
    purchased_credits_balance: int
    total_available_credits: int
    needs_consume_retry: bool = False


class CreditLedgerEntryOut(APIModel):
    id: uuid.UUID
    transaction_type: str
    credit_source: str
    amount: int
    balance_before: int
    balance_after: int
    status: str
    reason: str
    created_at: datetime


class PaginatedCreditHistoryOut(APIModel):
    items: list[CreditLedgerEntryOut]
    total: int
    limit: int
    offset: int


class PaginatedPurchaseHistoryOut(APIModel):
    items: list[CreditPurchaseOut]
    total: int
    limit: int
    offset: int
