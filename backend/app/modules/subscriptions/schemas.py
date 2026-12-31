"""Pydantic schemas for Premium subscriptions and Google Play verification."""

import uuid
from datetime import datetime
from enum import StrEnum
from typing import Literal

from pydantic import Field

from app.modules.ai.schemas import AICreditBalanceOut
from app.shared.schemas import APIModel


class SubscriptionStatus(StrEnum):
    PENDING = "pending"
    ACTIVE = "active"
    GRACE_PERIOD = "grace_period"
    ACCOUNT_HOLD = "account_hold"
    PAUSED = "paused"
    CANCELLED = "cancelled"
    EXPIRED = "expired"
    REVOKED = "revoked"


class BillingPeriod(StrEnum):
    MONTHLY = "monthly"
    YEARLY = "yearly"


class SubscriptionPlanOut(APIModel):
    id: uuid.UUID
    code: str
    display_name: str
    description: str
    monthly_ai_credits: int
    billing_period: str
    google_play_product_id: str | None
    base_plan_id: str | None = None
    active: bool
    configured: bool = False


class UserSubscriptionOut(APIModel):
    id: uuid.UUID
    user_id: uuid.UUID
    plan_id: uuid.UUID
    status: str
    provider: str
    google_play_product_id: str | None = None
    base_plan_id: str | None = None
    external_order_id: str | None = None
    acknowledgement_state: str = "unknown"
    current_period_start: datetime | None
    current_period_end: datetime | None
    auto_renewing: bool
    cancelled_at: datetime | None
    last_verified_at: datetime | None = None


class GooglePlayVerifyRequest(APIModel):
    """Minimal client purchase payload — user identity comes strictly from JWT."""

    purchase_token: str = Field(min_length=8, max_length=2048)
    product_id: str = Field(min_length=1, max_length=120)
    base_plan_id: str | None = Field(default=None, max_length=64)
    platform: Literal["android"] = "android"


class SubscriptionCreditGrantResponse(APIModel):
    subscription_id: uuid.UUID
    user_id: uuid.UUID
    period_key: str
    credits_granted: int
    already_granted: bool
    ai_credit_balance: int


class SubscriptionVerifyResponse(APIModel):
    subscription: UserSubscriptionOut
    effective_access_level: str
    premium_enabled: bool
    credits_granted: int
    already_granted: bool
    ai_credit_balance: int
    needs_acknowledgement: bool = False


class CurrentSubscriptionOut(APIModel):
    has_active_subscription: bool
    effective_access_level: str
    premium_enabled: bool
    subscription: UserSubscriptionOut | None
    monthly_ai_credit_allowance: int
    wallet: AICreditBalanceOut
