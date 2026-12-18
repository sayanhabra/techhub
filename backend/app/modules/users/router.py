"""User profile and preferences API routes."""

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.security import get_current_user
from app.modules.auth.models import User
from app.modules.auth.schemas import UserPublic
from app.modules.users.schemas import (
    UpdatePreferencesRequest,
    UpdateProfileRequest,
    UserPreferenceOut,
)
from app.modules.users.service import (
    get_or_create_preferences,
    update_user_preferences,
    update_user_profile,
)

router = APIRouter(prefix="/users", tags=["Users"])


@router.get("/me", response_model=UserPublic)
async def get_me(current_user: User = Depends(get_current_user)) -> UserPublic:
    """Get the authenticated user's profile."""
    return UserPublic.model_validate(current_user)


@router.patch("/me", response_model=UserPublic)
async def patch_me(
    payload: UpdateProfileRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> UserPublic:
    """Update the authenticated user's profile."""
    user = await update_user_profile(db, current_user, payload)
    return UserPublic.model_validate(user)


@router.get("/me/preferences", response_model=UserPreferenceOut)
async def get_preferences(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> UserPreferenceOut:
    """Fetch synced user preferences."""
    prefs = await get_or_create_preferences(db, current_user)
    return UserPreferenceOut.model_validate(prefs)


@router.patch("/me/preferences", response_model=UserPreferenceOut)
async def patch_preferences(
    payload: UpdatePreferencesRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> UserPreferenceOut:
    """Update synced user preferences."""
    prefs = await update_user_preferences(db, current_user, payload)
    return UserPreferenceOut.model_validate(prefs)
