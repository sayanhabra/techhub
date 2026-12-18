"""Authentication service handling registration, login, token rotation, and account deletion."""

from datetime import UTC, datetime, timedelta

from sqlalchemy import delete, select, update
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import Settings, get_settings
from app.core.exceptions import ConflictError, UnauthorizedError
from app.core.security import (
    create_access_token,
    generate_refresh_token,
    hash_password,
    hash_refresh_token,
    verify_password,
)
from app.modules.auth.models import RefreshToken, User
from app.modules.auth.schemas import RegisterRequest, TokenPairResponse, UserPublic
from app.modules.users.models import UserPreference


async def _issue_token_pair(
    db: AsyncSession,
    user: User,
    *,
    device_name: str | None = None,
    settings: Settings | None = None,
) -> TokenPairResponse:
    cfg = settings or get_settings()
    access_token, expires_in = create_access_token(user.id, user.role, settings=cfg)
    raw_refresh = generate_refresh_token()
    expires_at = datetime.now(UTC) + timedelta(days=cfg.refresh_token_expire_days)

    db.add(
        RefreshToken(
            user_id=user.id,
            token_hash=hash_refresh_token(raw_refresh),
            device_name=device_name,
            expires_at=expires_at,
        )
    )
    await db.commit()
    await db.refresh(user)

    return TokenPairResponse(
        access_token=access_token,
        refresh_token=raw_refresh,
        expires_in=expires_in,
        user=UserPublic.model_validate(user),
    )


async def register_user(
    db: AsyncSession,
    payload: RegisterRequest,
    *,
    settings: Settings | None = None,
) -> TokenPairResponse:
    """Create a new user with default preferences and issue initial tokens."""
    normalized_email = payload.email.strip().lower()
    existing = await db.execute(select(User).where(User.email == normalized_email))
    if existing.scalar_one_or_none() is not None:
        raise ConflictError("An account with this email already exists")

    user = User(
        email=normalized_email,
        password_hash=hash_password(payload.password),
        full_name=payload.full_name.strip(),
        role="user",
        last_login_at=datetime.now(UTC),
    )
    db.add(user)
    await db.flush()
    db.add(UserPreference(user_id=user.id))

    return await _issue_token_pair(db, user, device_name=payload.device_name, settings=settings)


async def authenticate_user(
    db: AsyncSession,
    email: str,
    password: str,
    *,
    device_name: str | None = None,
    settings: Settings | None = None,
) -> TokenPairResponse:
    """Verify credentials and issue JWT access + refresh token pair."""
    normalized_email = email.strip().lower()
    result = await db.execute(select(User).where(User.email == normalized_email))
    user = result.scalar_one_or_none()

    if user is None or not verify_password(password, user.password_hash):
        raise UnauthorizedError("Invalid email or password")
    if not user.is_active:
        raise UnauthorizedError("User account is disabled")

    user.last_login_at = datetime.now(UTC)
    return await _issue_token_pair(db, user, device_name=device_name, settings=settings)


async def refresh_session(
    db: AsyncSession,
    raw_refresh_token: str,
    *,
    device_name: str | None = None,
    settings: Settings | None = None,
) -> TokenPairResponse:
    """Rotate a valid refresh token; revoke all user sessions on reuse detection."""
    token_hash = hash_refresh_token(raw_refresh_token)
    result = await db.execute(select(RefreshToken).where(RefreshToken.token_hash == token_hash))
    stored = result.scalar_one_or_none()

    if stored is None:
        raise UnauthorizedError("Invalid refresh token")

    now = datetime.now(UTC)
    if stored.revoked_at is not None:
        # Refresh token reuse detected -> revoke all active sessions for this user.
        await db.execute(
            update(RefreshToken)
            .where(RefreshToken.user_id == stored.user_id, RefreshToken.revoked_at.is_(None))
            .values(revoked_at=now)
        )
        await db.commit()
        raise UnauthorizedError("Refresh token has been revoked")

    expires_at = stored.expires_at
    if expires_at.tzinfo is None:
        expires_at = expires_at.replace(tzinfo=UTC)
    if expires_at <= now:
        stored.revoked_at = now
        await db.commit()
        raise UnauthorizedError("Refresh token has expired")

    user_result = await db.execute(select(User).where(User.id == stored.user_id))
    user = user_result.scalar_one_or_none()
    if user is None or not user.is_active:
        raise UnauthorizedError("User account is inactive")

    stored.revoked_at = now
    return await _issue_token_pair(
        db,
        user,
        device_name=device_name or stored.device_name,
        settings=settings,
    )


async def revoke_refresh_token(db: AsyncSession, raw_refresh_token: str, user: User) -> None:
    """Revoke a specific refresh token belonging to the authenticated user."""
    token_hash = hash_refresh_token(raw_refresh_token)
    await db.execute(
        update(RefreshToken)
        .where(
            RefreshToken.token_hash == token_hash,
            RefreshToken.user_id == user.id,
            RefreshToken.revoked_at.is_(None),
        )
        .values(revoked_at=datetime.now(UTC))
    )
    await db.commit()


async def delete_user_account(db: AsyncSession, user: User) -> None:
    """Permanently delete a user and cascade all synced data (Play Store compliance)."""
    await db.execute(delete(User).where(User.id == user.id))
    await db.commit()
