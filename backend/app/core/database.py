"""Async SQLAlchemy 2.0 engine and session management."""

from collections.abc import AsyncGenerator
from typing import Any

from sqlalchemy.ext.asyncio import (
    AsyncEngine,
    AsyncSession,
    async_sessionmaker,
    create_async_engine,
)
from sqlalchemy.pool import StaticPool

from app.core.config import Settings, get_settings
from app.core.db_url import normalize_database_url


def create_engine_from_settings(settings: Settings) -> AsyncEngine:
    """Build an async SQLAlchemy engine configured for PostgreSQL/Neon or SQLite."""
    normalized = normalize_database_url(
        settings.database_url,
        connect_timeout=None if settings.is_sqlite else settings.db_connect_timeout,
    )
    kwargs: dict[str, Any] = {
        "echo": settings.db_echo,
    }
    if normalized.connect_args:
        kwargs["connect_args"] = normalized.connect_args

    if normalized.is_sqlite:
        if ":memory:" in normalized.url:
            kwargs["poolclass"] = StaticPool
    else:
        kwargs["pool_size"] = settings.db_pool_size
        kwargs["max_overflow"] = settings.db_max_overflow
        kwargs["pool_pre_ping"] = True
        kwargs["pool_recycle"] = settings.db_pool_recycle

    return create_async_engine(normalized.url, **kwargs)


_settings = get_settings()
engine: AsyncEngine = create_engine_from_settings(_settings)
async_session_factory: async_sessionmaker[AsyncSession] = async_sessionmaker(
    bind=engine,
    class_=AsyncSession,
    expire_on_commit=False,
    autoflush=False,
)


async def get_db() -> AsyncGenerator[AsyncSession, None]:
    """Yield a transactional async database session per request."""
    async with async_session_factory() as session:
        try:
            yield session
        except Exception:
            await session.rollback()
            raise
