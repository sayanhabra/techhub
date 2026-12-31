"""AI utilities schemas."""

from datetime import date
from typing import Literal

from pydantic import Field

from app.shared.schemas import APIModel


class AICreditBalanceOut(APIModel):
    free_daily_remaining: int
    last_free_reset_date: date
    paid_credits: int
    total_available: int
    subscription_credits: int = 0
    tester_credits: int = 0
    bonus_credits: int = 0
    purchased_credits: int = 0
    reserved_credits: int = 0


class AISummarizeRequest(APIModel):
    text: str = Field(min_length=20, max_length=8000)
    style: Literal["bullet_points", "short", "executive"] = "bullet_points"


class AITranslateRequest(APIModel):
    text: str = Field(min_length=1, max_length=8000)
    target_language: str = Field(min_length=2, max_length=40, pattern=r"^[A-Za-z0-9 _()-]+$")
    source_language: str | None = Field(default=None, max_length=40, pattern=r"^[A-Za-z0-9 _()-]+$")


class AIGrammarRequest(APIModel):
    text: str = Field(min_length=3, max_length=8000)
    tone: Literal["neutral", "professional", "friendly"] = "neutral"


class AICaptionRequest(APIModel):
    topic: str = Field(min_length=3, max_length=1000)
    platform: Literal["instagram", "youtube", "linkedin", "whatsapp"] = "instagram"
    include_hashtags: bool = True


class AIEmailRequest(APIModel):
    purpose: str = Field(min_length=5, max_length=2000)
    recipient_role: str = Field(default="colleague", max_length=80, pattern=r"^[A-Za-z0-9 _()-]+$")
    tone: Literal["formal", "friendly", "concise"] = "formal"


class AIUtilityResponse(APIModel):
    task_type: str
    output_text: str
    provider: str
    model_name: str
    credits_charged: int
    credits_remaining: int
