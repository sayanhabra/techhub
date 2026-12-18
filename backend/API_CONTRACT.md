# TechHub+ Backend – API Contract (Flutter Integration Reference)

**Base URL (Local Dev):** `http://127.0.0.1:8000` (Android Emulator: `http://10.0.2.2:8000`)  
**API Prefix:** `/api/v1` (except `/health/live` and `/health/ready` at root)  
**Total OpenAPI Operations:** `52` across `47` paths  
**Interactive Docs (non-production only):** `/docs` (Swagger UI), `/redoc`, `/openapi.json`

---

## Common Conventions

### Authentication Header
```http
Authorization: Bearer <access_token>
```
- **Access token TTL:** `30` minutes (`expires_in: 1800`).
- **Refresh token TTL:** `30` days (`POST /api/v1/auth/refresh` rotates the refresh token; reusing an already-rotated token revokes all active sessions for that user).

### Optional-Auth OpenAPI Discrepancy
Two routes use `get_optional_current_user` (`HTTPBearer(auto_error=False)`), so OpenAPI renders them with a lock icon (`security: true` for `/notifications/devices`), even though **anonymous access is allowed**:
1. `POST /api/v1/notifications/devices` — works anonymously for guest tokens or with Bearer token to bind to a user (anonymous calls get `403` if attempting to modify an existing user-owned `fcm_token`).
2. `POST /api/v1/media/items/{item_id}/download` — works anonymously for non-premium items (`is_premium=false`), and requires a Bearer token + `is_premium=true` (or `admin` role) when `is_premium=true` (`401` if anonymous, `403` if non-premium).

### Standard Error Envelope
All `4xx`/`5xx` errors (`AppError`, `HTTPException`, `RequestValidationError`, and `500` unexpected errors) return:
```json
{
  "error": {
    "code": "UNAUTHORIZED",
    "message": "Invalid email or password",
    "details": null,
    "request_id": "7e3e0f800ad84fe9ac0a68dfdb23d832"
  }
}
```
Common codes: `BAD_REQUEST` (`400`), `UNAUTHORIZED` (`401`), `FORBIDDEN` (`403`), `NOT_FOUND` (`404` / `HTTP_404`), `CONFLICT` (`409`), `VALIDATION_ERROR` (`422`), `QUOTA_EXCEEDED` (`429`), `RATE_LIMIT_EXCEEDED` (`429`), `EXTERNAL_SERVICE_ERROR` (`502`), `INTERNAL_SERVER_ERROR` (`500`).

### Rate-Limit Headers
Rate-limited routes return `X-RateLimit-Limit`, `X-RateLimit-Remaining`, and `X-RateLimit-Reset` (plus `Retry-After` on `429`).

### Pagination Wrapper (`PaginatedResponse[T]`)
```json
{
  "items": [],
  "total": 0,
  "limit": 20,
  "offset": 0
}
```

---

## 1. Health (`/` root)

| Method | Path | Auth | Success | Description |
|---|---|---|---|---|
| `GET` | `/health/live` | Public | `200` | Process liveness (`status`, `service`, `version`, `environment`) |
| `GET` | `/health/ready` | Public | `200` / `503` | DB readiness (`{"status":"ready","database":"connected"}` or `503` `degraded`) |

---

## 2. Authentication (`/api/v1/auth`)

| Method | Path | Auth | Rate Limit | Status Codes |
|---|---|---|---|---|
| `POST` | `/api/v1/auth/register` | Public | Auth limit (`10/min`) | `201`, `409`, `422`, `429` |
| `POST` | `/api/v1/auth/login` | Public | Auth limit (`10/min`) | `200`, `401`, `422`, `429` |
| `POST` | `/api/v1/auth/refresh` | Public | Auth limit (`10/min`) | `200`, `401`, `422`, `429` |
| `POST` | `/api/v1/auth/logout` | Bearer | — | `200`, `401`, `422` |
| `DELETE` | `/api/v1/auth/account` | Bearer | — | `200`, `401` |

**Register Request (`RegisterRequest`):**
```json
{
  "email": "user@example.com",
  "password": "StrongPassword123!",
  "full_name": "Arjun Mehta",
  "device_name": "Pixel 8"
}
```
**Token Response (`TokenPairResponse` — returned by `/register`, `/login`, `/refresh`):**
```json
{
  "access_token": "<jwt>",
  "refresh_token": "<opaque-token>",
  "token_type": "bearer",
  "expires_in": 1800,
  "user": {
    "id": "uuid",
    "email": "user@example.com",
    "full_name": "Arjun Mehta",
    "role": "user",
    "is_active": true,
    "is_premium": false,
    "last_login_at": "2026-12-18T10:00:00Z",
    "created_at": "2026-12-18T10:00:00Z"
  }
}
```
- **Login (`LoginRequest`):** `{ "email", "password", "device_name?" }`
- **Refresh (`RefreshRequest`):** `{ "refresh_token", "device_name?" }`
- **Logout (`LogoutRequest`):** `{ "refresh_token" }` -> `{ "message": "Logged out successfully" }`
- **Delete Account:** `DELETE /api/v1/auth/account` -> `{ "message": "Account and synced data deleted" }` (cascades all user data).

---

## 3. Users & Preferences (`/api/v1/users`)

| Method | Path | Auth | Request Body | Response (`200`) |
|---|---|---|---|---|
| `GET` | `/api/v1/users/me` | Bearer | — | `UserPublic` |
| `PATCH` | `/api/v1/users/me` | Bearer | `{"full_name": "..."}` | `UserPublic` |
| `GET` | `/api/v1/users/me/preferences` | Bearer | — | `UserPreferenceOut` |
| `PATCH` | `/api/v1/users/me/preferences` | Bearer | Partial `UpdatePreferencesRequest` | `UserPreferenceOut` |

**`UserPreferenceOut` / `UpdatePreferencesRequest` fields:**
`theme_mode` (`"system" | "light" | "dark"`), `language_code` (`2..12` chars), `default_pdf_quality` (`"low" | "balanced" | "high"`), `default_image_quality` (`10..100`), `notifications_enabled` (`bool`), `analytics_opt_in` (`bool`).

---

## 4. Dynamic Catalog (`/api/v1/catalog`)

| Method | Path | Auth | Query Params | Response (`200`) |
|---|---|---|---|---|
| `GET` | `/api/v1/catalog/bootstrap` | Public | — | `BootstrapResponse` (`categories`, `tools`, `feature_flags` map, `theme_palette` map) |
| `GET` | `/api/v1/catalog/categories` | Public | — | `list[CategoryOut]` |
| `GET` | `/api/v1/catalog/tools` | Public | `category?`, `execution_mode?`, `featured?` (`false`) | `list[ToolOut]` |
| `GET` | `/api/v1/catalog/flags` | Public | — | `list[FeatureFlagOut]` |

---

## 5. User Sync (`/api/v1/sync`) — All Bearer Authenticated

| Method | Path | Params / Body | Response |
|---|---|---|---|
| `GET` | `/api/v1/sync/favorites` | Query: `target_type?` | `200`: `list[FavoriteOut]` |
| `PUT` | `/api/v1/sync/favorites` | `{"target_type":"tool\|media\|guide\|offer","target_id":"...","label":"..."}` | `200`: `FavoriteOut` |
| `DELETE` | `/api/v1/sync/favorites/{target_type}/{target_id}` | Path: `target_type` (`tool\|media\|guide\|offer`), `target_id` | `200`: `MessageResponse` (`404` if missing) |
| `GET` | `/api/v1/sync/history` | Query: `limit` (`1..100`, default `30`), `offset` (`>=0`) | `200`: `PaginatedResponse[ToolHistoryOut]` |
| `POST` | `/api/v1/sync/history` | `{"tool_slug","action_label","file_count":1,"bytes_processed":0,"bytes_saved":0,"duration_ms":0,"metadata_json":{}}` | `201`: `ToolHistoryOut` |
| `DELETE` | `/api/v1/sync/history` | — | `200`: `MessageResponse` |
| `GET` | `/api/v1/sync/notes` | Query: `include_deleted` (`false`) | `200`: `list[NoteOut]` |
| `POST` | `/api/v1/sync/notes/batch` | `{"notes":[{"client_id","title":"","content":"","color_hex":"#FFFFFF","is_pinned":false,"is_archived":false,"is_deleted":false}]}` (`1..100` items) | `200`: `list[NoteOut]` |
| `DELETE` | `/api/v1/sync/notes/{note_id}` | Path: `note_id` (`UUID`) | `200`: `MessageResponse` (soft delete; `404` if not owned) |

---

## 6. Recovery Guides (`/api/v1/guides`)

| Method | Path | Auth | Params | Response |
|---|---|---|---|---|
| `GET` | `/api/v1/guides` | Public | Query: `platform?` (`whatsapp\|instagram\|snapchat\|android`) | `200`: `list[RecoveryGuideOut]` |
| `GET` | `/api/v1/guides/{slug}` | Public | Path: `slug` | `200`: `RecoveryGuideOut` (`404` if unpublished/missing) |

---

## 7. Entertainment Media (`/api/v1/media`)

| Method | Path | Auth | Params | Response |
|---|---|---|---|---|
| `GET` | `/api/v1/media/categories` | Public | Query: `media_type?` | `200`: `list[MediaCategoryOut]` |
| `GET` | `/api/v1/media/items` | Public | Query: `media_type?`, `category?`, `limit` (`20`), `offset` (`0`) | `200`: `PaginatedResponse[MediaItemOut]` |
| `POST` | `/api/v1/media/items/{item_id}/download` | Optional Bearer (Required + `is_premium` if item `is_premium=true`) | Path: `item_id` (`UUID`); Rate limit `30/min` | `200`: `MediaDownloadResponse`, `401`, `403`, `404`, `429` |

**Upload / Download Behavior:**
- Admin obtains presigned S3 PUT URL from `POST /api/v1/admin/media/upload-url` (object key must start with `ringtones/`, `notifications/`, `alarms/`, `wallpapers/`, or `thumbnails/` and match allowed MIME types) and registers metadata via `POST /api/v1/admin/media/items`.
- Client downloads receive a presigned S3 GET URL (when S3 credentials are configured) or `S3_PUBLIC_BASE_URL/{object_key}` fallback, with `expires_in_seconds`, `license_type`, and `attribution`.

---

## 8. Offers & Recharge (`/api/v1/offers`)

| Method | Path | Auth | Params | Response |
|---|---|---|---|---|
| `GET` | `/api/v1/offers` | Public | Query: `offer_type?`, `operator?`, `trending` (`false`), `limit` (`20`), `offset` (`0`) | `200`: `PaginatedResponse[OfferOut]` (active & unexpired only) |
| `POST` | `/api/v1/offers/{offer_id}/click` | Public | Path: `offer_id` (`UUID`); Rate limit `30/min` | `200`: `{"offer_id","redirect_url","click_count"}`, `404`, `429` |

---

## 9. Notifications (`/api/v1/notifications`)

| Method | Path | Auth | Params / Body | Response |
|---|---|---|---|---|
| `POST` | `/api/v1/notifications/devices` | Optional Bearer | `{"fcm_token","platform":"android\|ios\|web","app_version":"1.0.0"}` | `200`: `DeviceTokenOut` (`403` if anon targets user-owned token) |
| `GET` | `/api/v1/notifications` | Bearer | Query: `limit` (`1..100`, default `30`) | `200`: `list[NotificationOut]` (personal + broadcast with per-user `is_read`) |
| `POST` | `/api/v1/notifications/{notification_id}/read` | Bearer | Path: `notification_id` (`UUID`) | `200`: `NotificationOut` (`404` if missing/other user's personal notif) |

---

## 10. AI Utilities (`/api/v1/ai`) — Bearer + Rate Limit (`20/min`) + Credit Gated

| Method | Path | Request Schema | Response (`200`) |
|---|---|---|---|
| `GET` | `/api/v1/ai/credits` | — | `AICreditBalanceOut` (`free_daily_remaining`, `last_free_reset_date`, `paid_credits`, `total_available`) |
| `POST` | `/api/v1/ai/summarize` | `{"text" (20..8000), "style":"bullet_points\|short\|executive"}` | `AIUtilityResponse` (`429` on quota/rate limit) |
| `POST` | `/api/v1/ai/translate` | `{"text" (1..8000), "target_language" (^[A-Za-z0-9 _()-]+$), "source_language?"}` | `AIUtilityResponse` |
| `POST` | `/api/v1/ai/grammar` | `{"text" (3..8000), "tone":"neutral\|professional\|friendly"}` | `AIUtilityResponse` |
| `POST` | `/api/v1/ai/caption` | `{"topic" (3..1000), "platform":"instagram\|youtube\|linkedin\|whatsapp", "include_hashtags":true}` | `AIUtilityResponse` |
| `POST` | `/api/v1/ai/email-writer` | `{"purpose" (5..2000), "recipient_role" (^[A-Za-z0-9 _()-]+$), "tone":"formal\|friendly\|concise"}` | `AIUtilityResponse` |

---

## 11. Admin (`/api/v1/admin`) — Strict `role == "admin"` RBAC (`401`/`403`)

| Method | Path | Request Body | Status | Response |
|---|---|---|---|---|
| `GET` | `/api/v1/admin/metrics` | — | `200` | `AdminMetricsOut` |
| `POST` | `/api/v1/admin/categories` | `CategoryCreate` | `201` | `CategoryOut` (`409` on duplicate slug) |
| `POST` | `/api/v1/admin/tools` | `ToolCreate` | `201` | `ToolOut` (`404` cat, `409` slug) |
| `PATCH` | `/api/v1/admin/tools/{tool_id}` | `ToolUpdate` | `200` | `ToolOut` (`404` if missing) |
| `PUT` | `/api/v1/admin/flags` | `FeatureFlagUpsert` | `200` | `FeatureFlagOut` |
| `POST` | `/api/v1/admin/guides` | `RecoveryGuideCreate` | `201` | `RecoveryGuideOut` (`409` on duplicate slug) |
| `POST` | `/api/v1/admin/media/categories` | `MediaCategoryCreate` | `201` | `MediaCategoryOut` (`409` on duplicate slug) |
| `POST` | `/api/v1/admin/media/upload-url` | `MediaUploadUrlRequest` (`object_key`, `content_type`) | `200` | `MediaUploadUrlResponse` (`400` bad key, `422` bad mime) |
| `POST` | `/api/v1/admin/media/items` | `MediaItemCreate` (<=25MB, allowlisted mime & key) | `201` | `MediaItemOut` |
| `POST` | `/api/v1/admin/offers` | `OfferCreate` | `201` | `OfferOut` |
| `POST` | `/api/v1/admin/notifications` | `NotificationCreate` | `201` | `NotificationOut` |
| `POST` | `/api/v1/admin/users/{user_id}/ai-credits` | `{"credits": 1..10000}` | `200` | `AICreditBalanceOut` (`404` if user missing) |
