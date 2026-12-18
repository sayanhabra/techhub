# TechHub+ Phase 9 & Phase 10 API Contract

**Total OpenAPI Operations (Verified):** `60` operations across `54` paths  
**Prefix:** `/api/v1` (except `/health/live`, `/health/ready`)

---

## 1. User Preferences Endpoints (`/api/v1/users`) — Bearer Auth

| Method | Path | Request Schema | Response (`200`) |
|---|---|---|---|
| `GET` | `/api/v1/users/me/preferences` | — | `UserPreferenceOut` (`theme_mode`, `language_code`, `default_pdf_quality`, `default_image_quality`, `notifications_enabled`, `analytics_opt_in`, `updated_at`) |
| `PATCH` | `/api/v1/users/me/preferences` | Partial `UpdatePreferencesRequest` | `UserPreferenceOut` |

---

## 2. Cloud Sync Endpoints (`/api/v1/sync`) — Bearer Auth

| Method | Path | Params / Request | Response |
|---|---|---|---|
| `GET` | `/api/v1/sync/favorites` | Query: `target_type?`, `since?` (`ISO8601 datetime`) | `200`: `list[FavoriteOut]` (includes `updated_at`) |
| `PUT` | `/api/v1/sync/favorites` | `{"target_type","target_id","label"}` | `200`: `FavoriteOut` |
| `DELETE` | `/api/v1/sync/favorites/{target_type}/{target_id}` | Path: `target_type`, `target_id` | `200`: `MessageResponse` (`404` if missing) |
| `GET` | `/api/v1/sync/history` | Query: `limit` (`1..100`), `offset` (`>=0`), `since?` | `200`: `PaginatedResponse[ToolHistoryOut]` |
| `POST` | `/api/v1/sync/history` | `ToolHistoryCreate` (`client_op_id?`, `tool_slug`, `action_label`, `file_count`, `bytes_processed`, `bytes_saved`, `duration_ms`, `metadata_json`) | `201`: `ToolHistoryOut` (deduplicated idempotently by `(user_id, client_op_id)`) |
| `DELETE` | `/api/v1/sync/history` | — | `200`: `MessageResponse` |
| `GET` | `/api/v1/sync/notes` | Query: `include_deleted` (`false`), `since?` | `200`: `list[NoteOut]` (includes `version`) |
| `POST` | `/api/v1/sync/notes/batch` | `NoteBatchSyncRequest` (`notes: 1..100` items) | `200`: `list[NoteOut]` |
| `POST` | `/api/v1/sync/notes/sync` | `NoteBatchSyncRequest` (supports `expected_version?`) | `200`: `NoteSyncResponse` (`synced`, `conflicts`, `server_time`) |
| `DELETE` | `/api/v1/sync/notes/{note_id}` | Path: `note_id` (`UUID`) | `200`: `MessageResponse` (soft delete + `version += 1`) |

---

## 3. Recovery Guides Endpoints (`/api/v1/guides`)

| Method | Path | Auth | Params / Body | Response |
|---|---|---|---|---|
| `GET` | `/api/v1/guides` | Public | Query: `platform?`, `category?`, `q?`, `featured?`, `difficulty?`, `lang` (`en`), `sort` (`order\|updated\|read_time`), `limit` (`50`), `offset` (`0`) | `200`: `list[RecoveryGuideOut]` |
| `GET` | `/api/v1/guides/categories` | Public | Query: `lang` (`en`) | `200`: `list[GuideCategoryOut]` (`slug`, `name`, `guide_count`) |
| `GET` | `/api/v1/guides/browse` | Public | Same filters as `GET /guides` | `200`: `PaginatedResponse[RecoveryGuideOut]` |
| `GET` | `/api/v1/guides/{slug}` | Public | Path: `slug`, Query: `lang` (`en`) | `200`: `RecoveryGuideOut` (`404` if missing/unpublished) |
| `GET` | `/api/v1/guides/me/bookmarks` | Bearer | — | `200`: `list[GuideBookmarkOut]` |
| `PUT` | `/api/v1/guides/{slug}/bookmark` | Bearer | Path: `slug` | `200`: `GuideBookmarkOut` (`404` if guide missing) |
| `DELETE` | `/api/v1/guides/{slug}/bookmark` | Bearer | Path: `slug` | `200`: `MessageResponse` (`404` if not bookmarked) |
| `GET` | `/api/v1/guides/me/progress` | Bearer | — | `200`: `list[GuideProgressOut]` |
| `PUT` | `/api/v1/guides/{slug}/progress` | Bearer | `{"completed_steps": [1, 2]}` | `200`: `GuideProgressOut` |
