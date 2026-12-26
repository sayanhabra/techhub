"""Async Alembic environment configuration for TechHub+."""

import asyncio
from logging.config import fileConfig
from typing import Any

from sqlalchemy import inspect, pool, text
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

# Existing deployed revisions include:
# - '0003_sync_idempotency_and_versions' (34 chars)
# - '0004_guides_multilingual_and_progress' (37 chars)
# Both exceed Alembic's default PostgreSQL VARCHAR(32) alembic_version column.
ALEMBIC_VERSION_NUM_LENGTH = 128
_READ_ONLY_ALEMBIC_COMMANDS = frozenset(
    {"current", "heads", "branches", "show", "history", "check"}
)

config = context.config

if config.config_file_name is not None:
    fileConfig(config.config_file_name, disable_existing_loggers=False)

target_metadata = Base.metadata


def _is_read_only_command() -> bool:
    """Return True when Alembic is invoked with a read-only CLI command."""
    cmd_opts = getattr(config, "cmd_opts", None)
    cmd = getattr(cmd_opts, "cmd", None)
    if isinstance(cmd, tuple) and cmd:
        return getattr(cmd[0], "__name__", None) in _READ_ONLY_ALEMBIC_COMMANDS
    return False


def ensure_version_table_width(
    connection: Connection,
    min_length: int = ALEMBIC_VERSION_NUM_LENGTH,
) -> None:
    """Ensure PostgreSQL alembic_version.version_num can store long revision IDs.

    Idempotently creates alembic_version with VARCHAR(128) on fresh databases
    and widens legacy VARCHAR(32) columns on existing databases before Alembic
    writes revision IDs. Safe no-op on SQLite and already-widened databases.
    """
    if connection.dialect.name != "postgresql":
        return
    if _is_read_only_command():
        return

    inspector = inspect(connection)
    if not inspector.has_table("alembic_version"):
        connection.execute(
            text(
                f"CREATE TABLE IF NOT EXISTS alembic_version ("
                f"version_num VARCHAR({min_length}) NOT NULL, "
                f"CONSTRAINT alembic_version_pkc PRIMARY KEY (version_num)"
                f")"
            )
        )
        return

    current_length = connection.execute(
        text(
            "SELECT character_maximum_length "
            "FROM information_schema.columns "
            "WHERE table_schema = current_schema() "
            "AND table_name = 'alembic_version' "
            "AND column_name = 'version_num'"
        )
    ).scalar_one_or_none()

    if current_length is not None and current_length < min_length:
        connection.execute(
            text(
                f"ALTER TABLE alembic_version "
                f"ALTER COLUMN version_num TYPE VARCHAR({min_length})"
            )
        )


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
        ensure_version_table_width(connection)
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
