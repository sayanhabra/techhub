"""Authentication API routes."""

from fastapi import APIRouter, Depends, status
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.security import get_current_user
from app.modules.auth.models import User
from app.modules.auth.schemas import (
    LoginRequest,
    LogoutRequest,
    RefreshRequest,
    RegisterRequest,
    TokenPairResponse,
)
from app.modules.auth.service import (
    authenticate_user,
    delete_user_account,
    refresh_session,
    register_user,
    revoke_refresh_token,
)
from app.shared.schemas import MessageResponse

router = APIRouter(prefix="/auth", tags=["Auth"])


@router.post("/register", response_model=TokenPairResponse, status_code=status.HTTP_201_CREATED)
async def register(
    payload: RegisterRequest, db: AsyncSession = Depends(get_db)
) -> TokenPairResponse:
    """Register a new TechHub+ account."""
    return await register_user(db, payload)


@router.post("/login", response_model=TokenPairResponse)
async def login(payload: LoginRequest, db: AsyncSession = Depends(get_db)) -> TokenPairResponse:
    """Authenticate with email and password."""
    return await authenticate_user(
        db,
        payload.email,
        payload.password,
        device_name=payload.device_name,
    )


@router.post("/refresh", response_model=TokenPairResponse)
async def refresh(payload: RefreshRequest, db: AsyncSession = Depends(get_db)) -> TokenPairResponse:
    """Exchange a valid refresh token for a rotated access/refresh token pair."""
    return await refresh_session(db, payload.refresh_token, device_name=payload.device_name)


@router.post("/logout", response_model=MessageResponse)
async def logout(
    payload: LogoutRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    """Revoke the provided refresh token."""
    await revoke_refresh_token(db, payload.refresh_token, current_user)
    return MessageResponse(message="Logged out successfully")


@router.delete("/account", response_model=MessageResponse)
async def delete_account(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    """Delete the authenticated user account and all associated synced records."""
    await delete_user_account(db, current_user)
    return MessageResponse(message="Account and synced data deleted")
