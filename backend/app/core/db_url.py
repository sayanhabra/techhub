"""Database URL normalization, TLS configuration, and credential masking helpers."""

from __future__ import annotations

import re
import ssl
from dataclasses import dataclass
from typing import Any

from sqlalchemy.engine import make_url
from sqlalchemy.exc import ArgumentError

ASYNCPG_UNSUPPORTED_PARAMS: frozenset[str] = frozenset({"sslmode", "channel_binding"})
_TLS_REQUIRED_SSLMODES: frozenset[str] = frozenset({"require", "verify-ca", "verify-full"})
_POSTGRES_SCHEMES: frozenset[str] = frozenset(
    {
        "postgres",
        "postgresql",
        "postgresql+asyncpg",
        "postgresql+psycopg",
        "postgresql+psycopg2",
    }
)
_CREDENTIAL_PATTERN = re.compile(r"([a-zA-Z0-9_+.-]+://)([^/@\s]+)@")


@dataclass(frozen=True, slots=True)
class NormalizedDatabaseConfig:
    """Normalized SQLAlchemy async database URL and driver connection options."""

    url: str
    connect_args: dict[str, Any]
    is_sqlite: bool
    is_neon: bool
    is_pooler: bool


def mask_database_url(raw_url: str) -> str:
    """Return a credential-safe representation of a database URL or error message."""
    cleaned = raw_url.strip()
    if not cleaned:
        return ""
    try:
        parsed = make_url(cleaned)
        if parsed.username is not None or parsed.password is not None:
            masked_user = "__USER_MASK__" if parsed.username is not None else None
            masked_pass = "__PASS_MASK__" if parsed.password is not None else None
            rendered = parsed.set(
                username=masked_user,
                password=masked_pass,
            ).render_as_string(hide_password=False)
            return rendered.replace("__USER_MASK__", "***").replace("__PASS_MASK__", "***")
        return cleaned
    except ArgumentError:
        return _CREDENTIAL_PATTERN.sub(r"\1***:***@", cleaned)


def _extract_sslmode(raw_value: str | tuple[str, ...] | list[str] | None) -> str:
    if raw_value is None:
        return ""
    if isinstance(raw_value, (list, tuple)):
        return str(raw_value[-1]).strip().lower() if raw_value else ""
    return str(raw_value).strip().lower()


def normalize_database_url(
    raw_url: str,
    *,
    connect_timeout: int | float | None = None,
    disable_prepared_statements_for_pooler: bool = True,
) -> NormalizedDatabaseConfig:
    """Normalize PostgreSQL/Neon/SQLite URLs for async SQLAlchemy 2.0.

    - Converts ``postgres://`` and ``postgresql://`` URLs to ``postgresql+asyncpg://``.
    - Strips libpq-only ``sslmode`` and ``channel_binding`` parameters that ``asyncpg`` rejects,
      while preserving valid query parameters.
    - Enables TLS via ``ssl.create_default_context()`` for Neon hosts (unless ``sslmode=disable``)
      or explicit ``sslmode`` values requiring encryption.
    - Configures ``statement_cache_size=0`` when a Neon ``-pooler`` host is detected.
    - Leaves SQLite URLs untouched while keeping ``check_same_thread=False``.
    """
    cleaned = raw_url.strip()
    if not cleaned:
        raise ValueError("Database URL must not be empty.")

    parsed = make_url(cleaned)
    driver = parsed.drivername.lower()

    if driver.startswith("sqlite"):
        return NormalizedDatabaseConfig(
            url=cleaned,
            connect_args={"check_same_thread": False},
            is_sqlite=True,
            is_neon=False,
            is_pooler=False,
        )

    if driver not in _POSTGRES_SCHEMES and not driver.startswith("postgres"):
        return NormalizedDatabaseConfig(
            url=cleaned,
            connect_args={},
            is_sqlite=False,
            is_neon=False,
            is_pooler=False,
        )

    host = (parsed.host or "").strip().lower()
    is_neon = host == "neon.tech" or host.endswith(".neon.tech")
    is_pooler = is_neon and "-pooler" in host

    query: dict[str, str | tuple[str, ...]] = dict(parsed.query)
    sslmode = _extract_sslmode(query.get("sslmode"))
    for unsupported in ASYNCPG_UNSUPPORTED_PARAMS:
        query.pop(unsupported, None)

    connect_args: dict[str, Any] = {}
    if (is_neon and sslmode != "disable") or sslmode in _TLS_REQUIRED_SSLMODES:
        connect_args["ssl"] = ssl.create_default_context()

    if is_pooler and disable_prepared_statements_for_pooler:
        connect_args["statement_cache_size"] = 0

    if connect_timeout is not None:
        connect_args["timeout"] = connect_timeout

    normalized_url = parsed.set(
        drivername="postgresql+asyncpg",
        query=query,
    ).render_as_string(hide_password=False)

    return NormalizedDatabaseConfig(
        url=normalized_url,
        connect_args=connect_args,
        is_sqlite=False,
        is_neon=is_neon,
        is_pooler=is_pooler,
    )


def resolve_migration_database_url(
    *,
    database_url: str,
    migration_database_url: str | None = None,
    x_db_url: str | None = None,
    ini_url: str | None = None,
) -> str:
    """Select migration URL: -x db_url > alembic.ini > MIGRATION_DATABASE_URL > DATABASE_URL."""
    for candidate in (x_db_url, ini_url, migration_database_url):
        if candidate and candidate.strip():
            return candidate.strip()
    return database_url.strip()
