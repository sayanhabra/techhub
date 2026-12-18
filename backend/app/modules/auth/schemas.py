"""Authentication request and response schemas."""

import uuid
from datetime import datetime

from pydantic import EmailStr, Field

from app.shared.schemas import APIModel


class RegisterRequest(APIModel):
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)
    full_name: str = Field(min_length=2, max_length=120)
    device_name: str | None = Field(default=None, max_length=120)


class LoginRequest(APIModel):
    email: EmailStr
    password: str = Field(min_length=1, max_length=128)
    device_name: str | None = Field(default=None, max_length=120)


class RefreshRequest(APIModel):
    refresh_token: str = Field(min_length=16, max_length=256)
    device_name: str | None = Field(default=None, max_length=120)


class LogoutRequest(APIModel):
    refresh_token: str = Field(min_length=16, max_length=256)


class UserPublic(APIModel):
    id: uuid.UUID
    email: EmailStr
    full_name: str
    role: str
    is_active: bool
    is_premium: bool
    last_login_at: datetime | None = None
    created_at: datetime


class TokenPairResponse(APIModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    expires_in: int
    user: UserPublic
