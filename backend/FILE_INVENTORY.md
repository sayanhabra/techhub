# TechHub+ Backend – File Inventory

## Monorepo Root (`d:\TechHub\`)

| Path | Responsibility |
|---|---|
| [README.md](file:///d:/TechHub/README.md) | Monorepo overview (`backend/` + `flutter_app/`). |
| [.gitignore](file:///d:/TechHub/.gitignore) | Root OS/IDE/log/archive (`*.zip`) ignores. |
| [.github/workflows/backend-ci.yml](file:///d:/TechHub/.github/workflows/backend-ci.yml) | Path-filtered GitHub Actions CI (`ruff`, `pytest`, `docker build`). |
| `flutter_app/` | Flutter mobile client placeholder ([flutter_app/README.md](file:///d:/TechHub/flutter_app/README.md)). |

---

## Backend Root & Configuration (`d:\TechHub\backend\`)

| Path | Responsibility |
|---|---|
| [pyproject.toml](file:///d:/TechHub/backend/pyproject.toml) | PEP 517 build system (`setuptools.build_meta`), runtime/dev deps, Pytest & Ruff config. |
| [requirements.txt](file:///d:/TechHub/backend/requirements.txt) | Production Python requirements used by `Dockerfile`. |
| [.env.example](file:///d:/TechHub/backend/.env.example) | Development environment template. |
| [.env.prod.example](file:///d:/TechHub/backend/.env.prod.example) | Production environment template (never commit `.env` or `.env.prod`). |
| [.gitignore](file:///d:/TechHub/backend/.gitignore) | Excludes `.venv/`, `.env`, `*.db`, `__pycache__/`, `.pytest_cache/`, `.ruff_cache/`, `*.egg-info/`. |
| [.dockerignore](file:///d:/TechHub/backend/.dockerignore) | Excludes `.venv/`, `.env*`, caches, `tests/`, and Docker files from image context. |
| [Dockerfile](file:///d:/TechHub/backend/Dockerfile) | Non-root `python:3.13-slim` runtime image with `HEALTHCHECK` and `exec uvicorn`. |
| [docker-compose.yml](file:///d:/TechHub/backend/docker-compose.yml) | Local dev stack (`postgres:16-alpine`, `minio`, `api`). |
| [docker-compose.prod.yml](file:///d:/TechHub/backend/docker-compose.prod.yml) | Production compose template (`postgres:17-alpine`, internal network, `127.0.0.1:8000` bind). |
| [alembic.ini](file:///d:/TechHub/backend/alembic.ini) | Alembic configuration (`script_location = alembic`, `path_separator = os`). |
| [README.md](file:///d:/TechHub/backend/README.md) | Developer quick start, Docker setup, troubleshooting, and prod prerequisites. |
| [PROJECT_STATUS.md](file:///d:/TechHub/backend/PROJECT_STATUS.md) | Phase 1–10 status & production readiness summary. |
| [IMPLEMENTATION_PROGRESS.md](file:///d:/TechHub/backend/IMPLEMENTATION_PROGRESS.md) | Module-by-module implementation & test evidence matrix. |
| [SECURITY_CHECKLIST.md](file:///d:/TechHub/backend/SECURITY_CHECKLIST.md) | Verified security controls & remaining launch prerequisites. |
| [API_CONTRACT.md](file:///d:/TechHub/backend/API_CONTRACT.md) | Flutter-facing API endpoint contract & payload reference. |
| [DATABASE_SCHEMA.md](file:///d:/TechHub/backend/DATABASE_SCHEMA.md) | ORM models, PostgreSQL types, FKs, indexes, and migration notes. |
| [FILE_INVENTORY.md](file:///d:/TechHub/backend/FILE_INVENTORY.md) | Complete repository file inventory (this file). |

---

## Application Core & Shared (`d:\TechHub\backend\app\`)

| Path | Responsibility |
|---|---|
| `app/main.py` | `create_app()` FastAPI factory, lifespan, middleware stack, exception handlers, v1 router wiring. |
| `app/core/config.py` | `Settings` (`pydantic-settings`), `get_settings()`, `get_request_settings()`, prod secret validator. |
| `app/core/database.py` | Async SQLAlchemy engine (`PostgreSQL`/`SQLite`), `async_session_factory`, `get_db()`. |
| `app/core/exceptions.py` | `AppError` hierarchy & global FastAPI/Starlette JSON error handlers. |
| `app/core/logging.py` | `request_id_ctx` ContextVar, text & JSON log formatters. |
| `app/core/middleware.py` | `RequestContextMiddleware` (`X-Request-ID`, timing logs, rate-limit headers) & `SecurityHeadersMiddleware`. |
| `app/core/rate_limit.py` | `InMemorySlidingWindowLimiter`, trusted-proxy-aware `extract_client_ip`, `rate_limit()` dependency. |
| `app/core/security.py` | `bcrypt` password hashing, HS256 JWT (`iss`/`aud`) issue/verify, refresh token helpers, RBAC dependencies. |
| `app/core/storage.py` | `ObjectStorageService` (`boto3` S3v4 presigned URLs), `validate_object_key`, `validate_safe_filename`. |
| `app/shared/models.py` | `Base`, `UUIDPrimaryKeyMixin`, `TimestampMixin`, `JSONBType`. |
| `app/shared/model_registry.py` | Imports all 18 ORM models for Alembic & test metadata discovery. |
| `app/shared/schemas.py` | `APIModel`, `MessageResponse`, `PaginatedResponse[T]`, `TimestampSchema`. |

---

## Domain Modules (`d:\TechHub\backend\app\modules\`)

- `health/router.py`: `/health/live`, `/health/ready`
- `auth/{models,schemas,service,router}.py`: User accounts, refresh token rotation/revocation, delete account
- `users/{models,schemas,service,router}.py`: Profile & synced app preferences
- `catalog/{models,schemas,service,router}.py`: Dynamic categories, tools, feature flags, bootstrap palette
- `sync/{models,schemas,service,router}.py`: Favorites, privacy-safe tool history metadata, offline-first notes batch sync
- `guides/{models,schemas,service,router}.py`: Recovery Assistant guides & disclaimers
- `media/{models,schemas,service,router}.py`: Entertainment categories/items & premium-gated S3 downloads
- `offers/{models,schemas,service,router}.py`: Active recharge/coupon/affiliate offers & click counter
- `notifications/{models,schemas,service,router}.py`: Device tokens, personal/broadcast feed, per-user `NotificationRead` receipts
- `ai/{models,providers,schemas,service,router}.py`: Credit balances, `AIUsageLog`, `StubAIProvider`, `OpenAICompatibleProvider`, atomic credit reservation
- `admin/{schemas,router}.py`: Admin RBAC management endpoints

---

## Migrations, Scripts & Tests

- `alembic/env.py`, `alembic/script.py.mako`
- `alembic/versions/0001_initial_schema.py`, `alembic/versions/0002_notification_reads.py`
- `scripts/seed.py`: Idempotent catalog, tool, flag, guide, and optional admin seeder
- `tests/conftest.py`, `tests/__init__.py`
- `tests/test_health.py`, `tests/test_auth_users.py`, `tests/test_catalog.py`, `tests/test_sync.py`, `tests/test_differentiation.py`, `tests/test_ai.py`, `tests/test_admin.py`, `tests/test_security.py`
