"""User profile and preference service."""

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.auth.models import User
from app.modules.users.models import UserPreference
from app.modules.users.schemas import UpdatePreferencesRequest, UpdateProfileRequest


async def update_user_profile(db: AsyncSession, user: User, payload: UpdateProfileRequest) -> User:
    """Update basic profile fields for the current user."""
    user.full_name = payload.full_name.strip()
    await db.commit()
    await db.refresh(user)
    return user


async def get_or_create_preferences(db: AsyncSession, user: User) -> UserPreference:
    """Fetch user preferences, creating default row if absent."""
    result = await db.execute(select(UserPreference).where(UserPreference.user_id == user.id))
    prefs = result.scalar_one_or_none()
    if prefs is None:
        prefs = UserPreference(user_id=user.id)
        db.add(prefs)
        await db.commit()
        await db.refresh(prefs)
    return prefs


async def update_user_preferences(
    db: AsyncSession,
    user: User,
    payload: UpdatePreferencesRequest,
) -> UserPreference:
    """Partially update user preferences."""
    prefs = await get_or_create_preferences(db, user)
    for field, value in payload.model_dump(exclude_none=True).items():
        setattr(prefs, field, value)
    await db.commit()
    await db.refresh(prefs)
    return prefs
