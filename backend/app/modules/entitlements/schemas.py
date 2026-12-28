"""Pydantic schemas for server-authoritative entitlements and internal testers."""

import uuid
from datetime import datetime
from enum import StrEnum

from pydantic import BaseModel, ConfigDict, Field


class AccessLevel(StrEnum):
    FREE = "free"
    PREMIUM = "premium"
    INTERNAL_TESTER = "internal_tester"


class EntitlementResponse(BaseModel):
    """Public entitlement contract returned for the authenticated user only."""

    access_level: AccessLevel
    is_internal_tester: bool
    premium_enabled: bool
    ads_enabled: bool
    subscription_required: bool
    local_premium_unlimited: bool
    can_access_premium_tools: bool
    can_access_premium_templates: bool
    can_access_premium_export: bool
    can_access_premium_history: bool
    can_use_advanced_ai_tools: bool
    ai_credit_balance: int = Field(ge=0)
    ai_credit_limit: int = Field(ge=0)
    daily_ai_request_limit: int | None = None
    tester_expires_at: datetime | None = None


class InternalTesterCreate(BaseModel):
    user_id: uuid.UUID
    enabled: bool = True
    expires_at: datetime | None = None
    ai_credit_allowance: int | None = Field(default=None, ge=0, le=10000)


class InternalTesterUpdate(BaseModel):
    enabled: bool | None = None
    expires_at: datetime | None = None
    ai_credit_allowance: int | None = Field(default=None, ge=0, le=10000)


class InternalTesterOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    user_id: uuid.UUID
    enabled: bool
    expires_at: datetime | None
    ai_credit_allowance: int
    last_grant_month: str | None
    revoked_at: datetime | None
    created_by: uuid.UUID | None
    created_at: datetime
    updated_at: datetime


class TesterCreditGrantResponse(BaseModel):
    tester_id: uuid.UUID
    user_id: uuid.UUID
    grant_month: str
    credits_granted: int = Field(ge=0)
    already_granted: bool
    ai_credit_balance: int = Field(ge=0)
