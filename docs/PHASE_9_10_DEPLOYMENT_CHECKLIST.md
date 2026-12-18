# TechHub+ Phase 9 & Phase 10 Deployment & Render Recovery Checklist

**Target Backend Service:** `techhub-api-dev` (`https://techhub-api-dev.onrender.com`)  
**Target Database:** Neon PostgreSQL (`DATABASE_URL` pooled runtime, `MIGRATION_DATABASE_URL` direct unpooled migrations)  
**Target Branch:** `sayanhabra/techhub` (`main`)

---

## 1. Root Cause Summary for Current Render `502` (`x-render-routing: no-deploy`)

1. **Live HTTP Probe Observation:** `/health/live`, `/health/ready`, and `/api/v1/guides` return Render's `HTTP 502` with `server: cloudflare` and `x-render-routing: no-deploy`. That means Render's proxy currently has **no running deployment** attached to the service.
2. **Code Verification:** Commit `df18148` includes `db_url.py` asyncpg normalization, whereas `4a7a589` did not. The new Phase 9 & 10 commits also add:
   - Non-secret startup diagnostics in `app/main.py` (`env`, `port`, `db` profile, `pool`, `limiter`, `proxy`).
   - Safe exception class logging in `/health/ready` (`type(exc).__name__`).
   - Fixed `alembic/env.py` `fileConfig(..., disable_existing_loggers=False)`.
   - Fixed `Dockerfile` `CMD` to bind `${PORT:-8000}` dynamically and avoid running `alembic upgrade head` on every web process start.

---

## 2. Pre-Deploy Neon Steps (Non-Destructive)

1. Verify `MIGRATION_DATABASE_URL` (direct unpooled host without `-pooler`) and `DATABASE_URL` (`-pooler` host) in Render & local `.env` are active/unpaused in Neon Console.
2. Run new non-destructive migrations against Neon direct URL BEFORE or during a release step (not on every app boot):
   ```powershell
   cd d:\TechHub\backend
   .\.venv\Scripts\alembic.exe upgrade head
   .\.venv\Scripts\alembic.exe current
   ```
   Expected head: `0004_guides_multilingual_and_progress`.
3. Seed the 8 multilingual guides idempotently (`en`, `bn`, `hi`):
   ```powershell
   .\.venv\Scripts\python.exe scripts/seed.py
   ```

---

## 3. Render Dashboard Configuration Checklist

- **Runtime:** Python 3 (`Root Directory`: `backend`)
- **Build Command:** `pip install -r requirements.txt`
- **Start Command:** `uvicorn app.main:app --host 0.0.0.0 --port $PORT`
- **Health Check Path:** `/health/live` (do NOT point Render's liveness probe at `/health/ready` if Neon is configured with aggressive scale-to-zero auto-suspend)
- **Production Secrets Check (`ENVIRONMENT=production`):**
  - `JWT_SECRET_KEY`: high-entropy >= 32 chars, >= 12 unique chars, no `dev-only`/`change-me` markers.
  - `DEBUG=false`
  - `CORS_ORIGINS`: explicit origins (no `"*"`).
  - `DATABASE_URL`: Neon `-pooler` PostgreSQL URL.
  - `MIGRATION_DATABASE_URL`: Neon direct URL.
  - `S3_ACCESS_KEY_ID` / `S3_SECRET_ACCESS_KEY` / `S3_ENDPOINT_URL`: no `minioadmin`, no `localhost`/`127.0.0.1`.
- **Inspect Render Tabs Before/After Deploy:** Check **Events** and **Logs** in Render Dashboard for any crash/OOM/validation message, trigger a manual deploy of `main`, then verify:
  - `GET https://techhub-api-dev.onrender.com/health/live` -> `200`
  - `GET https://techhub-api-dev.onrender.com/health/ready` -> `200`
  - `GET https://techhub-api-dev.onrender.com/api/v1/guides?lang=bn` -> `200` with 8 guides.

---

## 4. Flutter Release Build Check

1. Bundle local `Inter`, `Noto Sans Bengali`, and `Noto Sans Devanagari` `.ttf` fonts before Google Play Store release builds.
2. Build pointing at live HTTPS API:
   ```powershell
   cd d:\TechHub\flutter_app
   flutter build apk --release --dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://techhub-api-dev.onrender.com/api/v1
   ```
