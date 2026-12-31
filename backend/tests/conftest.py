"""Pytest fixtures for TechHub+ FastAPI backend tests."""

import os
from collections.abc import AsyncGenerator
from pathlib import Path

os.environ["ENVIRONMENT"] = "test"
os.environ["DATABASE_URL"] = "sqlite+aiosqlite:///:memory:"
os.environ.pop("MIGRATION_DATABASE_URL", None)

import pytest
import pytest_asyncio
from httpx import ASGITransport, AsyncClient
from sqlalchemy import event
from sqlalchemy.ext.asyncio import (
    AsyncEngine,
    AsyncSession,
    async_sessionmaker,
    create_async_engine,
)

from app.core.config import Settings
from app.core.database import get_db
from app.core.security import create_access_token, hash_password
from app.main import create_app
from app.modules.auth.models import User
from app.modules.users.models import UserPreference
from app.shared import model_registry  # noqa: F401
from app.shared.models import Base

TEST_SETTINGS = Settings(
    _env_file=None,
    environment="test",
    jwt_secret_key="test-suite-secret-key-at-least-32-bytes-long",
    database_url="sqlite+aiosqlite:///:memory:",
    ai_provider="stub",
    ai_free_daily_credits=3,
)


@pytest_asyncio.fixture()
async def db_engine(tmp_path: Path) -> AsyncGenerator[AsyncEngine, None]:
    db_file = tmp_path / "test_suite.db"
    engine = create_async_engine(
        f"sqlite+aiosqlite:///{db_file.as_posix()}",
        connect_args={"check_same_thread": False, "timeout": 15},
    )

    @event.listens_for(engine.sync_engine, "connect")
    def _set_sqlite_pragma(dbapi_conn, _conn_record) -> None:
        cursor = dbapi_conn.cursor()
        cursor.execute("PRAGMA foreign_keys=ON")
        cursor.execute("PRAGMA busy_timeout=5000")
        cursor.close()

    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)

    yield engine

    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.drop_all)
    await engine.dispose()


@pytest_asyncio.fixture()
async def db_session(db_engine: AsyncEngine) -> AsyncGenerator[AsyncSession, None]:
    session_maker = async_sessionmaker(
        bind=db_engine,
        class_=AsyncSession,
        expire_on_commit=False,
        autoflush=False,
    )
    async with session_maker() as session:
        yield session


@pytest_asyncio.fixture()
async def client(db_engine: AsyncEngine) -> AsyncGenerator[AsyncClient, None]:
    app = create_app(TEST_SETTINGS)
    session_maker = async_sessionmaker(
        bind=db_engine,
        class_=AsyncSession,
        expire_on_commit=False,
        autoflush=False,
    )

    async def override_get_db() -> AsyncGenerator[AsyncSession, None]:
        async with session_maker() as session:
            try:
                yield session
            except Exception:
                await session.rollback()
                raise

    app.dependency_overrides[get_db] = override_get_db
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as ac:
        yield ac


@pytest_asyncio.fixture()
async def regular_user(db_session: AsyncSession) -> User:
    user = User(
        email="user@techhub.in",
        password_hash=hash_password("StrongPass123!"),
        full_name="Test User",
        role="user",
    )
    db_session.add(user)
    await db_session.flush()
    db_session.add(UserPreference(user_id=user.id))
    await db_session.commit()
    await db_session.refresh(user)
    return user


@pytest_asyncio.fixture()
async def admin_user(db_session: AsyncSession) -> User:
    admin = User(
        email="admin@techhub.in",
        password_hash=hash_password("AdminPass123!"),
        full_name="TechHub Admin",
        role="admin",
        is_premium=True,
    )
    db_session.add(admin)
    await db_session.flush()
    db_session.add(UserPreference(user_id=admin.id))
    await db_session.commit()
    await db_session.refresh(admin)
    return admin


@pytest.fixture()
def user_headers(regular_user: User) -> dict[str, str]:
    token, _ = create_access_token(regular_user.id, regular_user.role, settings=TEST_SETTINGS)
    return {"Authorization": f"Bearer {token}"}


@pytest.fixture()
def admin_headers(admin_user: User) -> dict[str, str]:
    token, _ = create_access_token(admin_user.id, admin_user.role, settings=TEST_SETTINGS)
    return {"Authorization": f"Bearer {token}"}
