"""Unit tests for database URL normalization, Neon TLS/pooler support, and Alembic URL selection."""

from __future__ import annotations

import ssl

from sqlalchemy.engine import make_url
from sqlalchemy.pool import StaticPool

from app.core.config import Settings
from app.core.database import create_engine_from_settings
from app.core.db_url import (
    mask_database_url,
    normalize_database_url,
    resolve_migration_database_url,
)


def test_standard_postgresql_and_postgres_schemes_normalize_to_asyncpg() -> None:
    standard = normalize_database_url(
        "postgresql://appuser:p%40ssword123@db.internal:5433/techhubdb"
    )
    assert standard.is_sqlite is False
    assert standard.is_neon is False
    assert standard.is_pooler is False
    assert standard.url == "postgresql+asyncpg://appuser:p%40ssword123@db.internal:5433/techhubdb"
    assert "ssl" not in standard.connect_args
    assert "statement_cache_size" not in standard.connect_args

    legacy = normalize_database_url("postgres://appuser:secret@localhost:5432/techhub")
    assert legacy.url == "postgresql+asyncpg://appuser:secret@localhost:5432/techhub"


def test_neon_pooled_url_normalization_ssl_strip_and_statement_cache() -> None:
    cfg = normalize_database_url(
        "postgresql://neon_user:sup3rS3cret@ep-icy-smoke-1234-pooler.ap-southeast-1.aws.neon.tech/neondb"
        "?sslmode=require&channel_binding=require&application_name=techhub",
        connect_timeout=15,
    )

    assert cfg.is_sqlite is False
    assert cfg.is_neon is True
    assert cfg.is_pooler is True

    parsed = make_url(cfg.url)
    assert parsed.drivername == "postgresql+asyncpg"
    assert parsed.username == "neon_user"
    assert parsed.password == "sup3rS3cret"
    assert parsed.host == "ep-icy-smoke-1234-pooler.ap-southeast-1.aws.neon.tech"
    assert parsed.database == "neondb"
    assert "sslmode" not in parsed.query
    assert "channel_binding" not in parsed.query
    assert parsed.query["application_name"] == "techhub"

    assert isinstance(cfg.connect_args["ssl"], ssl.SSLContext)
    assert cfg.connect_args["statement_cache_size"] == 0
    assert cfg.connect_args["timeout"] == 15


def test_neon_direct_url_enables_tls_without_disabling_prepared_statements() -> None:
    cfg = normalize_database_url(
        "postgresql://neon_user:secret@ep-icy-smoke-1234.ap-southeast-1.aws.neon.tech/neondb?sslmode=require"
    )

    assert cfg.is_neon is True
    assert cfg.is_pooler is False
    assert isinstance(cfg.connect_args["ssl"], ssl.SSLContext)
    assert "statement_cache_size" not in cfg.connect_args
    assert "sslmode" not in make_url(cfg.url).query


def test_explicit_sslmode_disable_respects_disabling_tls() -> None:
    cfg = normalize_database_url(
        "postgresql://user:pass@ep-test.aws.neon.tech/neondb?sslmode=disable"
    )
    assert "ssl" not in cfg.connect_args


def test_preserves_valid_query_parameters() -> None:
    cfg = normalize_database_url(
        "postgresql://user:pass@localhost:5432/techhub?sslmode=verify-full&application_name=api&target_session_attrs=read-write"
    )
    parsed = make_url(cfg.url)
    assert dict(parsed.query) == {
        "application_name": "api",
        "target_session_attrs": "read-write",
    }
    assert isinstance(cfg.connect_args["ssl"], ssl.SSLContext)


def test_sqlite_compatibility_and_engine_pool_settings() -> None:
    sqlite_norm = normalize_database_url("sqlite+aiosqlite:///:memory:")
    assert sqlite_norm.is_sqlite is True
    assert sqlite_norm.is_neon is False
    assert sqlite_norm.url == "sqlite+aiosqlite:///:memory:"
    assert sqlite_norm.connect_args == {"check_same_thread": False}
    assert "ssl" not in sqlite_norm.connect_args

    sqlite_settings = Settings(
        _env_file=None,
        environment="test",
        database_url="sqlite+aiosqlite:///:memory:",
    )
    sqlite_engine = create_engine_from_settings(sqlite_settings)
    assert isinstance(sqlite_engine.pool, StaticPool)

    neon_settings = Settings(
        _env_file=None,
        environment="development",
        database_url=(
            "postgresql://user:secret@ep-demo-pooler.ap-southeast-1.aws.neon.tech/neondb"
            "?sslmode=require&channel_binding=require"
        ),
    )
    neon_engine = create_engine_from_settings(neon_settings)
    assert neon_engine.url.drivername == "postgresql+asyncpg"
    assert neon_engine.pool.size() == 5
    assert neon_engine.pool._max_overflow == 5
    assert neon_engine.pool._recycle == 300
    assert neon_engine.pool._pre_ping is True


def test_credential_masking_for_logs() -> None:
    raw = "postgresql://alice:TopSecret99!@ep-test-pooler.neon.tech:5432/neondb?sslmode=require"
    masked = mask_database_url(raw)
    assert "TopSecret99!" not in masked
    assert "alice" not in masked
    assert "***:***@" in masked
    assert "ep-test-pooler.neon.tech:5432/neondb" in masked

    err_text = "Connection failed for postgresql+asyncpg://bob:HiddenPass@host.neon.tech/db"
    masked_err = mask_database_url(err_text)
    assert "HiddenPass" not in masked_err
    assert "bob" not in masked_err
    assert "***:***@" in masked_err


def test_alembic_migration_url_selection_prefers_direct_migration_url() -> None:
    pooled = "postgresql://u:p@ep-abc-pooler.neon.tech/neondb?sslmode=require&channel_binding=require"
    direct = "postgresql://u:p@ep-abc.neon.tech/neondb?sslmode=require"

    # Prefer MIGRATION_DATABASE_URL over DATABASE_URL when set.
    chosen = resolve_migration_database_url(
        database_url=pooled,
        migration_database_url=direct,
    )
    assert chosen == direct
    normalized_direct = normalize_database_url(chosen)
    assert normalized_direct.is_pooler is False
    assert normalized_direct.is_neon is True
    assert isinstance(normalized_direct.connect_args["ssl"], ssl.SSLContext)

    # Fall back to DATABASE_URL when MIGRATION_DATABASE_URL is absent or blank.
    fallback = resolve_migration_database_url(
        database_url=pooled,
        migration_database_url="   ",
    )
    assert fallback == pooled

    # CLI -x db_url and explicit ini_url keep precedence for tooling/tests.
    assert (
        resolve_migration_database_url(
            database_url=pooled,
            migration_database_url=direct,
            ini_url="sqlite+aiosqlite:///test.db",
        )
        == "sqlite+aiosqlite:///test.db"
    )
    assert (
        resolve_migration_database_url(
            database_url=pooled,
            migration_database_url=direct,
            ini_url="sqlite+aiosqlite:///test.db",
            x_db_url="postgresql://cli:pass@localhost/other",
        )
        == "postgresql://cli:pass@localhost/other"
    )
