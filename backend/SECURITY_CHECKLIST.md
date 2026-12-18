# TechHub+ Backend – Security Checklist

*(Verified against source code as of Phase 10. No secrets or `.env` values are included.)*

| Control Area | Implementation Status | Verified Details |
|---|---|---|
| **JWT Security** | **Implemented & Verified** | HS256 signed tokens ([security.py](file:///d:/TechHub/backend/app/core/security.py)); `exp`, `iat`, `sub`, `iss` (`techhub-api`), `aud` (`techhub-app`), and `jti` required on decode; 30-min default access token lifetime. |
| **Password Hashing** | **Implemented & Verified** | `bcrypt` with `rounds=12` (`hash_password` / `verify_password`). Plaintext passwords are never stored or logged. *(Future enhancement: progressive migration to Argon2id on login.)* |
| **Refresh Tokens** | **Implemented & Verified** | 48-byte `secrets.token_urlsafe(48)` hashed with SHA-256 in `refresh_tokens`; single-use rotation on `/auth/refresh`; reuse of any revoked token revokes all active sessions for that user. |
| **Authentication & Account Deletion** | **Implemented & Verified** | Inactive/deleted users are rejected (`401`); `DELETE /api/v1/auth/account` cascades deletion of user rows and synced data. |
| **Authorization & IDOR** | **Implemented & Verified** | Admin routes enforce `require_admin` (`role == "admin"` -> `403` otherwise); `sync` and `notifications` scope queries to `current_user.id`; `media` enforces `is_premium` (`401`/`403`); anonymous callers cannot overwrite user-owned `DeviceToken` (`403`); broadcast `NotificationRead` isolates read state per user. |
| **Rate Limiting** | **Implemented (In-Memory) / Partial (Distributed)** | Sliding-window `InMemorySlidingWindowLimiter` ([rate_limit.py](file:///d:/TechHub/backend/app/core/rate_limit.py)) applied to `/auth/register`, `/auth/login`, `/auth/refresh`, `/offers/{id}/click`, `/media/items/{id}/download`, and `/ai/*`. Returns `429 RATE_LIMIT_EXCEEDED`, `Retry-After`, and `X-RateLimit-*` headers. Ignores `X-Forwarded-For` unless `TRUST_PROXY_HEADERS=true` and peer IP is in `TRUSTED_PROXY_IPS`. **Redis distributed backend is NOT implemented.** |
| **Object Storage Security** | **Implemented & Verified** | `validate_object_key` ([storage.py](file:///d:/TechHub/backend/app/core/storage.py)) blocks `..`, leading `/`, backslashes, and enforces allowlisted prefixes (`ringtones/`, `notifications/`, `alarms/`, `wallpapers/`, `thumbnails/`) + valid extensions; `validate_safe_filename` blocks path/CRLF/quote injection; MIME allowlist (`ALLOWED_MEDIA_MIME_TYPES`) & 25 MB limit (`MAX_MEDIA_FILE_SIZE_BYTES`) enforced on schemas. |
| **AI Input/Cost Security** | **Implemented & Verified** | Atomic SQL credit reservation (`UPDATE ... WHERE (free_daily_remaining + paid_credits) >= credit_cost`) prevents concurrent overspend and refunds on upstream failure; `target_language`, `source_language`, and `recipient_role` enforce `^[A-Za-z0-9 _()-]+$`; output bounded to `ai_max_input_chars`. |
| **CORS & Security Headers** | **Implemented & Verified** | Explicit `CORS_ORIGINS` list; `SecurityHeadersMiddleware` sets `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy`, `Permissions-Policy`, `Cache-Control: no-store` on `/api/v1/auth*`, and `Strict-Transport-Security` on HTTPS/production; `RequestContextMiddleware` runs outermost so preflight `OPTIONS` also receives `X-Request-ID` & security headers. |
| **Production Environment Validation** | **Implemented & Verified** | `Settings.validate_production_secrets` ([config.py](file:///d:/TechHub/backend/app/core/config.py)) rejects default/weak `JWT_SECRET_KEY` (`len(set(key)) < 12` or dev markers), `DEBUG=true`, `*` in `CORS_ORIGINS`, SQLite, dev DB passwords, `minioadmin`, and `localhost` S3 URLs when `ENVIRONMENT=production`. `/docs`, `/redoc`, and `/openapi.json` are disabled in production; `500` responses mask internal exception details. |
| **Docker & Git Hygiene** | **Hardened (Docker Runtime NOT TESTED)** | Non-root `appuser`, `.dockerignore` excludes `.env`/`.venv`/`__pycache__`, `exec uvicorn` forwards `SIGTERM`; root `.gitignore` ignores `*.zip`; `backend/.gitignore` ignores `.env` & caches. `docker-compose.prod.yml` isolates Postgres on internal network and binds API to `127.0.0.1:8000`. |
| **TLS & Reverse Proxy** | **Pending Infrastructure Setup** | App assumes Nginx/Caddy terminates TLS on VPS and forwards to `127.0.0.1:8000` with `TRUST_PROXY_HEADERS=true`. |

---

## Remaining Security Risks Before Public Launch

1. **Single-Process Rate Limiter:** Must either run 1 Uvicorn worker, enforce rate limits at Nginx/Caddy (`limit_req_zone`), or implement Redis-backed rate limiting (`RATE_LIMIT_BACKEND=redis`) before scaling horizontally.
2. **External S3 Bucket Policy:** Ensure the production S3/R2 bucket blocks public listing and keeps premium/private objects behind presigned URLs only (disable public fallback URLs in production).
3. **Docker Runtime Verification:** Build and test containers on a Docker-enabled host before VPS rollout.
4. **Credential Rotation:** Ensure `.env.prod` uses freshly generated secrets never stored in Git or archives.
