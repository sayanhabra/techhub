"""Pytest fixtures for TechHub+ FastAPI backend tests."""

import os
from collections.abc import AsyncGenerator

os.environ["ENVIRONMENT"] = "test"
os.environ["DATABASE_URL"] = "sqlite+aiosqlite:///:memory:"

import pytest
import pytest_asyncio
from httpx import ASGITransport, AsyncClient
from sqlalchemy.ext.asyncio import (
    AsyncSession,
    async_sessionmaker,
    create_async_engine,
)
from sqlalchemy.pool import StaticPool

from app.core.config import Settings
from app.core.database import get_db
from app.core.security import create_access_token, hash_password
from app.main import create_app
from app.modules.auth.models import User
from app.modules.users.models import UserPreference
from app.shared import model_registry  # noqa: F401
from app.shared.models import Base

TEST_SETTINGS = Settings(
    environment="test",
    jwt_secret_key="test-suite-secret-key-at-least-32-bytes-long",
    database_url="sqlite+aiosqlite:///:memory:",
    ai_provider="stub",
    ai_free_daily_credits=3,
)


@pytest_asyncio.fixture()
async def db_session() -> AsyncGenerator[AsyncSession, None]:
    engine = create_async_engine(
        "sqlite+aiosqlite:///:memory:",
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)

    session_maker = async_sessionmaker(
        bind=engine,
        class_=AsyncSession,
        expire_on_commit=False,
        autoflush=False,
    )
    async with session_maker() as session:
        yield session

    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.drop_all)
    await engine.dispose()


@pytest_asyncio.fixture()
async def client(db_session: AsyncSession) -> AsyncGenerator[AsyncClient, None]:
    app = create_app(TEST_SETTINGS)

    async def override_get_db() -> AsyncGenerator[AsyncSession, None]:
        yield db_session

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
    token, _ = create_access_token(regular_user.id, regular_user.role)
    return {"Authorization": f"Bearer {token}"}


@pytest.fixture()
def admin_headers(admin_user: User) -> dict[str, str]:
    token, _ = create_access_token(admin_user.id, admin_user.role)
    return {"Authorization": f"Bearer {token}"}
