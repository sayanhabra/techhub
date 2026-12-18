# TechHub+ FastAPI Backend

**TechHub+ — Smart Tools. Smarter Life.**

Production-oriented Modular Monolith backend built with **FastAPI**, **SQLAlchemy 2 (async)**, **PostgreSQL**, **Alembic**, **Pydantic v2**, and **JWT authentication**.

## Architecture

- `app/core/`: Config (`pydantic-settings`), async SQLAlchemy engine, JWT + bcrypt security, S3-compatible presigned URL service, structured logging (`X-Request-ID`), security headers, centralized exception handlers.
- `app/shared/`: Declarative `Base`, UUID primary keys, UTC timestamps, PostgreSQL `JSONB` (with SQLite variant for fast tests), pagination wrappers.
- `app/modules/`:
  - `health`: `/health/live`, `/health/ready`
  - `auth`: `/api/v1/auth/*` (register, login, refresh token rotation + reuse revocation, logout, Play Store account deletion)
  - `users`: `/api/v1/users/me`, `/api/v1/users/me/preferences`
  - `catalog`: `/api/v1/catalog/bootstrap`, `/categories`, `/tools`, `/flags`
  - `sync`: `/api/v1/sync/favorites`, `/history` (metadata only, never personal files), `/notes/batch`
  - `guides`: `/api/v1/guides` (Recovery Assistant official backup guides + disclaimers)
  - `media`: `/api/v1/media/*` (licensed ringtones, notification sounds, alarm tones, wallpapers via S3 presigned URLs)
  - `offers`: `/api/v1/offers/*` (verified recharge, coupon, cashback, affiliate deals)
  - `notifications`: `/api/v1/notifications/*` (FCM device tokens & feed)
  - `ai`: `/api/v1/ai/*` (optional, credit-gated AI summarizer, translator, grammar, caption, email writer)
  - `admin`: `/api/v1/admin/*` (admin-only RBAC management endpoints)

## Quick Start (Local Python)

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -e ".[dev]"
copy .env.example .env
pytest
```

## Quick Start (Docker Compose)

```powershell
docker compose up --build
```

Run initial catalog seed inside the running container or locally:

```powershell
python -m scripts.seed
```
