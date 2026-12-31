"""Pydantic schemas for rewarded AdMob attempts and policy."""

import uuid
from datetime import datetime

from app.shared.schemas import APIModel


class RewardPolicyOut(APIModel):
    enabled: bool
    reward_credit_amount: int
    daily_limit: int
    daily_credit_cap: int
    used_today: int
    remaining_today: int


class RewardAttemptOut(APIModel):
    id: uuid.UUID
    reward_type: str
    expected_credit_amount: int
    status: str
    expires_at: datetime
    verified_at: datetime | None = None
