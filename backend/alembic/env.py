"""Async Alembic environment configuration for TechHub+."""

import asyncio
from logging.config import fileConfig
from typing import Any

from sqlalchemy import pool
from sqlalchemy.engine import Connection
from sqlalchemy.ext.asyncio import create_async_engine

from alembic import context
from app.core.config import get_settings
from app.core.db_url import (
    NormalizedDatabaseConfig,
    normalize_database_url,
    resolve_migration_database_url,
)
from app.shared import model_registry  # noqa: F401
from app.shared.models import Base

config = context.config

if config.config_file_name is not None:
    fileConfig(config.config_file_name, disable_existing_loggers=False)

target_metadata = Base.metadata


def get_database_config() -> NormalizedDatabaseConfig:
    """Resolve and normalize the Alembic target database URL and TLS options."""
    settings = get_settings()
    x_args = context.get_x_argument(as_dictionary=True)
    raw_url = resolve_migration_database_url(
        database_url=settings.database_url,
        migration_database_url=settings.migration_database_url,
        x_db_url=x_args.get("db_url"),
        ini_url=config.get_main_option("sqlalchemy.url"),
    )
    is_sqlite = raw_url.startswith("sqlite")
    return normalize_database_url(
        raw_url,
        connect_timeout=None if is_sqlite else settings.db_connect_timeout,
    )


def get_database_url() -> str:
    """Return normalized database URL string for Alembic offline/online runs."""
    return get_database_config().url


def run_migrations_offline() -> None:
    """Run migrations in 'offline' mode."""
    url = get_database_url()
    context.configure(
        url=url,
        target_metadata=target_metadata,
        literal_binds=True,
        dialect_opts={"paramstyle": "named"},
        compare_type=True,
    )

    with context.begin_transaction():
        context.run_migrations()


def do_run_migrations(connection: Connection) -> None:
    """Execute migrations against an active synchronous connection."""
    context.configure(
        connection=connection,
        target_metadata=target_metadata,
        compare_type=True,
    )

    with context.begin_transaction():
        context.run_migrations()


async def run_async_migrations() -> None:
    """Create async engine with NullPool and run migrations via run_sync."""
    settings = get_settings()
    db_cfg = get_database_config()

    kwargs: dict[str, Any] = {
        "poolclass": pool.NullPool,
        "echo": settings.db_echo,
    }
    if db_cfg.connect_args:
        kwargs["connect_args"] = db_cfg.connect_args

    connectable = create_async_engine(db_cfg.url, **kwargs)

    async with connectable.connect() as connection:
        await connection.run_sync(do_run_migrations)

    await connectable.dispose()


def run_migrations_online() -> None:
    """Run migrations in 'online' mode."""
    asyncio.run(run_async_migrations())


if context.is_offline_mode():
    run_migrations_offline()
else:
    run_migrations_online()
