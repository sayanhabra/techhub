# TechHub+ FastAPI Backend

**TechHub+ — Smart Tools. Smarter Life.**

Modular Monolith backend built with **FastAPI**, **SQLAlchemy 2 (async)**, **PostgreSQL**, **Alembic**, **Pydantic v2**, and **JWT authentication**.

## Architecture

- `app/core/`: Config (`pydantic-settings`), async SQLAlchemy engine, JWT (`iss`/`aud` validated) + `bcrypt` security, sliding-window rate limiter, S3-compatible presigned URL service (with key/filename validation), structured logging (`X-Request-ID`), security headers, centralized exception handlers.
- `app/shared/`: Declarative `Base`, UUID primary keys, UTC timestamps, PostgreSQL `JSONB` (with SQLite variant for tests), pagination wrappers.
- `app/modules/`:
  - `health`: `/health/live`, `/health/ready`
  - `auth`: `/api/v1/auth/*` (register, login, refresh token rotation + reuse revocation, logout, Play Store account deletion)
  - `users`: `/api/v1/users/me`, `/api/v1/users/me/preferences`
  - `catalog`: `/api/v1/catalog/bootstrap`, `/categories`, `/tools`, `/flags`
  - `sync`: `/api/v1/sync/favorites`, `/history` (metadata only), `/notes/batch`
  - `guides`: `/api/v1/guides` (Recovery Assistant official backup guides + disclaimers)
  - `media`: `/api/v1/media/*` (ringtones, notification sounds, alarm tones, wallpapers via S3 URLs with premium gating)
  - `offers`: `/api/v1/offers/*` (verified recharge, coupon, cashback, affiliate deals)
  - `notifications`: `/api/v1/notifications/*` (FCM device token registration & per-user read-isolated feed; note: external Firebase push dispatch is not yet wired)
  - `ai`: `/api/v1/ai/*` (optional, credit-gated AI summarizer, translator, grammar, caption, email writer; uses `stub` or `openai_compatible` provider)
  - `admin`: `/api/v1/admin/*` (admin-only RBAC management endpoints)

## Quick Start (Local Windows / Python)

```powershell
cd d:\TechHub\backend
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -e ".[dev]"
Copy-Item .env.example .env
```

1. Ensure PostgreSQL is running and create the database (e.g. `techhubdb`), or set `DATABASE_URL=sqlite+aiosqlite:///./techhub_dev.db` in `.env` for zero-setup local testing.
2. Run migrations and seed initial data:
   ```powershell
   alembic upgrade head
   # Optional admin creation:
   # $env:SEED_ADMIN_EMAIL="admin@techhub.in"; $env:SEED_ADMIN_PASSWORD="YourStrongPassword123!"
   python -m scripts.seed
   ```
3. Start the server:
   ```powershell
   uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
   ```
   - Swagger UI (non-production only): http://127.0.0.1:8000/docs
   - Health probes: `/health/live` and `/health/ready`

## Database Migrations & Deployment Procedure

Alembic revision IDs such as `0003_sync_idempotency_and_versions` (34 chars) and
`0004_guides_multilingual_and_progress` (37 chars) exceed Alembic's default
PostgreSQL `VARCHAR(32)` limit on `alembic_version.version_num`.

[alembic/env.py](file:///d:/TechHub/backend/alembic/env.py) handles this automatically and idempotently via `ensure_version_table_width()` on every mutating PostgreSQL migration:

- **Fresh PostgreSQL databases:** creates `alembic_version` with `version_num VARCHAR(128)` before applying revisions.
- **Older PostgreSQL databases (e.g., at `0001_initial_schema` or `0002_notification_reads`):** widens `alembic_version.version_num` from `VARCHAR(32)` to `VARCHAR(128)` before upgrading.
- **Already-widened databases (e.g., production Neon at `VARCHAR(128)`):** no-op; existing revision history and data are untouched.
- **Read-only commands (`current`, `heads`, `history`, etc.):** skipped without modifying the database.
- **Revision naming rule:** keep new revision IDs concise (`<= 32` chars) going forward; do not rename already-deployed revisions.

Standard upgrade & seed workflow (always use the direct non-pooled PostgreSQL URL via `MIGRATION_DATABASE_URL` on Neon):

```powershell
alembic upgrade head
alembic current
python -m scripts.seed
```

## Verification Commands

```powershell
ruff check .
python -m compileall -q app alembic tests scripts
pytest -v
```

## Docker Setup (Development)

```powershell
cd d:\TechHub\backend
docker compose config
docker compose up --build
```

Run initial catalog seed inside the running API container:

```powershell
docker compose exec api python -m scripts.seed
```

> **Note:** [docker-compose.yml](file:///d:/TechHub/backend/docker-compose.yml) uses development credentials and exposes ports `5432`, `9000`, `9001`, and `8000` on localhost for convenience. Never use it directly in production.

## Production Deployment Prerequisites

Use [docker-compose.prod.yml](file:///d:/TechHub/backend/docker-compose.prod.yml) with a private `.env.prod` (modeled on [.env.prod.example](file:///d:/TechHub/backend/.env.prod.example)):

1. **Secrets & Environment:** Set `ENVIRONMENT=production`, `DEBUG=false`, a high-entropy `JWT_SECRET_KEY`, production PostgreSQL credentials, and non-default S3 credentials (`Settings.validate_production_secrets` enforces these at startup).
2. **TLS & Reverse Proxy:** Place Nginx or Caddy in front of `127.0.0.1:8000` for HTTPS termination and set `TRUST_PROXY_HEADERS=true` with exact `TRUSTED_PROXY_IPS`.
3. **Rate Limiting Note:** The current rate limiter uses an in-memory per-process sliding window (`RATE_LIMIT_BACKEND=memory`). Run a single Uvicorn worker or enforce rate limiting at Nginx/Caddy until a Redis-backed limiter is implemented.
4. **Push Notifications:** `FCM_PROJECT_ID` and `FCM_SERVICE_ACCOUNT_JSON` are configuration placeholders; external Firebase Cloud Messaging dispatch is not yet implemented.

## Troubleshooting

- **`Could not parse SQLAlchemy URL`:** Check `.env` `DATABASE_URL` has no duplicated `DATABASE_URL=` prefix and uses `postgresql+asyncpg://...` (not `postgresql+psycopg://`).
- **`/health/ready` returns `503`:** PostgreSQL is unreachable or the target database does not exist yet.
- **Port `8000` already in use:** Stop existing Uvicorn processes or run with `--port 8001`.
