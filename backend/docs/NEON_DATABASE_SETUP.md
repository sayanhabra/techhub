# Neon PostgreSQL Setup & Async Connection Guide — TechHub+ Backend

**Last Updated:** 2026-12-18  
**Scope:** `d:\TechHub\backend\` (`app/core/db_url.py`, `app/core/config.py`, `app/core/database.py`, `alembic/env.py`, `.env.example`)

---

## 1. Overview

Neon dashboard connection strings default to standard libpq format:

```text
postgresql://USER:PASSWORD@HOST.neon.tech/neondb?sslmode=require&channel_binding=require
```

SQLAlchemy's async PostgreSQL engine (`asyncpg`) requires:
1. Driver prefix `postgresql+asyncpg://` instead of `postgresql://` or `postgres://`.
2. Removal of libpq-only query parameters (`sslmode`, `channel_binding`), which `asyncpg.connect()` rejects with `TypeError`.
3. A Python `ssl.SSLContext` passed via `connect_args={"ssl": ssl.create_default_context()}` to preserve TLS encryption.
4. `statement_cache_size=0` when connecting through Neon's PgBouncer `-pooler` host.

---

## 2. Shared Normalizer & Pool Configuration

### Shared Helper (`app/core/db_url.py`)
Both the FastAPI engine and Alembic reuse `normalize_database_url(...)`:
- Converts `postgresql://`, `postgres://`, `postgresql+psycopg://`, and `postgresql+psycopg2://` to `postgresql+asyncpg://`.
- Strips `sslmode` and `channel_binding` from URL query parameters while preserving valid parameters (for example `application_name` or `target_session_attrs`).
- Enables TLS (`ssl.create_default_context()`) automatically for `*.neon.tech` hosts (unless `sslmode=disable`) and for explicit `sslmode` values requiring TLS (`require`, `verify-ca`, `verify-full`).
- Detects `-pooler` in `.neon.tech` hostnames and sets `connect_args["statement_cache_size"] = 0` for PgBouncer transaction pooling.
- Leaves SQLite test/local URLs untouched (`is_sqlite=True`, `connect_args={"check_same_thread": False}`, `StaticPool` for `:memory:`).
- Provides `mask_database_url()` so logs and diagnostics never expose usernames or passwords.

### FastAPI Engine Pool Defaults (`app/core/config.py` + `app/core/database.py`)
Configurable via `.env`:

| Variable | Default | Purpose |
|---|---|---|
| `DATABASE_URL` | local dev placeholder | Runtime PostgreSQL/Neon URL (prefer pooled `-pooler` Neon URL) |
| `MIGRATION_DATABASE_URL` | `None` | Optional direct (unpooled) Neon URL preferred by Alembic |
| `DB_POOL_SIZE` | `5` | Baseline SQLAlchemy async connection pool size |
| `DB_MAX_OVERFLOW` | `5` | Burst overflow connections above `DB_POOL_SIZE` |
| `DB_POOL_RECYCLE` | `300` | Recycles connections after 300s to avoid stale idle TLS sockets |
| `DB_CONNECT_TIMEOUT` | `15` | `asyncpg` TCP/TLS connect timeout in seconds |
| `DB_ECHO` | `false` | SQL statement logging toggle |

PostgreSQL engines always enable `pool_pre_ping=True` to recover cleanly when Neon scales compute to zero.

---

## 3. Pooled vs. Direct Connection URLs

### Runtime API (`DATABASE_URL` — Pooled)
Use Neon's **Pooled connection** (`ep-...-pooler.<region>.aws.neon.tech`) for FastAPI runtime traffic:
- Handled by PgBouncer for higher concurrency under serverless compute limits.
- `app/core/db_url.py` automatically detects `-pooler` and sets `statement_cache_size=0`.

### Migrations (`MIGRATION_DATABASE_URL` — Direct)
Use Neon's **Direct connection** (`ep-...<region>.aws.neon.tech` without `-pooler`) for `alembic` commands:
- Avoids PgBouncer transaction-pooling limitations during DDL statements and Alembic advisory/table locks.
- `alembic/env.py` uses `pool.NullPool` and selects the first configured source in order:
  1. CLI `-x db_url=...`
  2. `sqlalchemy.url` (used programmatically in tests)
  3. `MIGRATION_DATABASE_URL`
  4. `DATABASE_URL` fallback (if `MIGRATION_DATABASE_URL` is absent)

---

## 4. Environment Configuration (`.env`)

Never commit `.env` to Git (verified excluded by `backend/.gitignore` line `.env`).

```dotenv
# Runtime API (Neon pooled URL)
DATABASE_URL=postgresql://USER:PASSWORD@YOUR-POOLER-HOST.neon.tech/techhubdb?sslmode=require&channel_binding=require

# Migrations (Neon direct URL without -pooler)
MIGRATION_DATABASE_URL=postgresql://USER:PASSWORD@YOUR-DIRECT-HOST.neon.tech/techhubdb?sslmode=require

DB_POOL_SIZE=5
DB_MAX_OVERFLOW=5
DB_POOL_RECYCLE=300
DB_CONNECT_TIMEOUT=15
DB_ECHO=false
```

To run Alembic migrations manually once both URLs are set:

```powershell
cd d:\TechHub\backend
.\.venv\Scripts\alembic.exe current
.\.venv\Scripts\alembic.exe upgrade head
```
