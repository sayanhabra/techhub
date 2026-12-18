# TechHub+ — Phase 9 & Phase 10 Implementation Plan

**Created:** 2026-12-19  
**Execution Model:** Staged, backwards-compatible, zero destructive Neon/local DB operations.

---

## Stage 2 — Backend Phase 9: Complete Cloud Sync

1. **Models & Migration (`0003_phase9_10_sync_and_guides.py`):**
   - `ToolHistory`: add nullable `client_op_id: String(64)` + `UniqueConstraint("user_id", "client_op_id", name="uq_tool_history_user_client_op")` so repeated retries never create duplicate server history entries.
   - `Note`: add `version: Integer` (`default=1`) for deterministic optimistic concurrency tracking.
2. **Schemas & Services (`app/modules/sync/*`):**
   - `FavoriteOut`: include `updated_at: datetime`.
   - `GET /api/v1/sync/favorites`: support optional `?since=datetime` delta filter.
   - `GET /api/v1/sync/notes`: support optional `?since=datetime` delta filter; `POST /api/v1/sync/notes/batch` supports optional `expected_updated_at` / `expected_version` conflict detection (returning structured `conflicts` in an additive `POST /api/v1/sync/notes/sync` endpoint OR preserving `list[NoteOut]` on `/sync/notes/batch` while tracking `version` & `?since=`).
   - `ToolHistoryCreate`: add optional `client_op_id: str | None` (plus fallback to `metadata_json.get("client_op_id")`) with idempotent return if already committed for `(user_id, client_op_id)`.
   - `GET /api/v1/sync/history`: support optional `?since=datetime`.
   - Keep `GET / PATCH /api/v1/users/me/preferences` verified and include `updated_at` in `UserPreferenceOut` (additive field).
3. **Tests (`backend/tests/test_sync.py`):**
   - Test `client_op_id` deduplication, `?since=` incremental queries on favorites/notes/history, `FavoriteOut.updated_at`, `Note.version` increment, preferences `updated_at`, and cross-user isolation (401/404/isolated rows).

---

## Stage 3 — Flutter Phase 9: Complete Cloud Sync

1. **Drift Schema v4 (`AppDatabase`):**
   - `SyncOperations`: add `lastAttemptAt` (`dateTime().nullable()`) and `SyncEntityType.preference`.
   - Support explicit `SyncOperationType` values (`create`, `update`, `delete`, `clear`, plus backwards-compatible `upsert` decoding for existing v2/v3 rows).
   - `SyncMetadata`: add `lastSyncCursor` (`text().nullable()`) for incremental `?since=` pulls.
   - `onUpgrade (from < 4)` safely migrates v1/v2/v3 -> v4 without data loss.
2. **Atomic Local Writes + Queue:**
   - Move `_syncQueue.enqueueOperation(...)` **inside** the same `_db.transaction(...)` as local `FavoriteTools`, `LocalNotes`, and `ToolExecutionLogs` mutations (using an atomic helper method in `DriftSyncQueueRepository` when invoked inside an active transaction or transaction-safe enqueue).
3. **Preferences Sync (`SyncPreferencesBridge` + `UsersApi`):**
   - Integrate `/api/v1/users/me/preferences` for `theme_mode` and `language_code` (plus image/PDF quality defaults if desired):
     - Enqueue `SyncEntityType.preference` mutations when authenticated users change Theme or Language.
     - Pull/push preferences cleanly during `SyncEngine` cycle and apply remote changes safely to `ThemeController` / `LocaleController` when newer.
4. **SyncEngine & SyncController Hardening:**
   - Pull remote `GET /sync/history` (merging safely with local `ToolExecutionLogs` & `RecentTools` without duplicating synced items) so re-login / new devices restore execution history!
   - Incremental `?since=` cursor usage when `lastSyncCursor` is present (with automatic full pull on initial sync or reset).
   - Isolate per-operation failures inside `_pushPendingFavorites` and `_pushPendingHistory` (only abort/pause cycle on `401` auth expiry or offline/connection loss; record item error + backoff and continue unrelated items/entities!).
   - Schedule active backoff retry `Timer` in `SyncController` for the earliest pending `nextRetryAt` so transient errors recover automatically while foregrounded.
   - Account deletion cleanup: purge the deleted user's local Drift tables (`FavoriteTools`, `RecentTools`, `ToolExecutionLogs`, `LocalNotes`, `SyncOperations`, `SyncMetadata`, `GuideBookmarks`, `GuideReadingStates`) on `AuthController.deleteAccount()`.
5. **Tests:**
   - Expand `app_database_and_migration_test.dart`, `sync_queue_and_conflict_test.dart`, `sync_engine_integration_test.dart`, `sync_ui_test.dart` (covering preferences sync, `lastAttemptAt`, incremental `?since=` cursors, partial failure non-blocking, remote history pull, scheduled backoff retry, and account deletion purge).

---

## Stage 4 — Backend Phase 10: Complete Guides & Recovery Content

1. **Models & Migration (`0003_phase9_10_sync_and_guides.py`):**
   - Extend `RecoveryGuide`: `category_slug`, `category_name`, `difficulty` (`beginner|intermediate|advanced`), `estimated_read_minutes`, `is_featured`, `cover_image_ref`, `default_language` (`en`), `warnings_json`, `prerequisites_json`, `related_slugs_json`, `translations_json` (`{"bn": {...}, "hi": {...}}`).
   - Add `GuideBookmark` (`user_id`, `guide_slug`, `created_at`, unique `(user_id, guide_slug)`) and `GuideProgress` (`user_id`, `guide_slug`, `completed_steps_json`, unique `(user_id, guide_slug)`).
2. **Router & Service (`app/modules/guides/*`):**
   - Keep `GET /api/v1/guides` returning `list[RecoveryGuideOut]` (backwards-compatible!) while adding query parameters: `platform`, `category`, `q`, `featured`, `difficulty`, `lang` (`en|bn|hi`), `sort` (`order|updated|read_time`), `limit`, `offset`.
   - Add `GET /api/v1/guides/categories` (dynamic category counts & localized labels if helpful).
   - Add `GET /api/v1/guides/browse` returning `PaginatedResponse[RecoveryGuideOut]` for paginated clients without breaking `GET /guides`.
   - Enhance `GET /api/v1/guides/{slug}` with optional `?lang=en|bn|hi` returning localized fields + `requested_language`, `actual_language`, `is_fallback_language`.
   - Add authenticated user endpoints:
     - `GET /api/v1/guides/me/bookmarks`, `PUT /api/v1/guides/{slug}/bookmark`, `DELETE /api/v1/guides/{slug}/bookmark`
     - `GET /api/v1/guides/me/progress`, `PUT /api/v1/guides/{slug}/progress`
3. **Seed Catalog (`scripts/seed.py`):**
   - Idempotently seed 8 practical guides covering all 8 required categories (`whatsapp-recovery`, `google-drive-recovery`, `photos-gallery-recovery`, `android-data-recovery`, `account-recovery`, `file-management`, `device-backup`, `privacy-security`) with authentic English, Bengali (`bn`), and Hindi (`hi`) translations, clear prerequisites, anti-scam/no-OTP/no-guarantee warnings, and official recovery steps.
4. **Tests (`backend/tests/test_guides.py`):**
   - Test listing, search, category/platform/featured/difficulty filters, pagination (`/browse`), `?lang=en|bn|hi` localization & fallback flags, unpublished filtering, bookmarks & reading progress authorization (401 guest, user A vs user B isolation), and seed idempotency.

---

## Stage 5 — Flutter Phase 10: Complete Guides Experience

1. **Drift Schema v4 (`CachedGuides`):**
   - Upgrade `CachedGuides` PK to `{slug, actualLanguage}` and add columns for `categorySlug`, `categoryName`, `difficulty`, `estimatedReadMinutes`, `isFeatured`, `coverImageRef`, `warningsJson`, `prerequisitesJson`, `relatedSlugsJson`, `requestedLanguage`, `actualLanguage`, `isFallbackLanguage`.
2. **Data & Domain (`lib/features/guides/*`):**
   - Update `GuidesApi` & DTOs (`GuideCategoryDto`, `RecoveryGuideDto`, `PaginatedGuidesDto`, `GuideBookmarkDto`, `GuideProgressDto`).
   - Update `GuidesRepositoryImpl` to pass active locale (`en`/`bn`/`hi`), support paginated browsing (`/guides/browse`), category listing (`/guides/categories`), offline cache lookup per language with stale eviction, and optional cloud sync for bookmarks & reading progress when authenticated.
3. **Presentation (`GuidesScreen`, `GuideDetailScreen`, `GuideCard`):**
   - Category filter bar (including the 8 seeded categories), Featured guides strip, Difficulty & Read Time chips, Language fallback badge (`actualLanguage` shown honestly only when `isFallbackLanguage == true`), Warnings & Prerequisites cards, Related Guides navigation cards, and Load More pagination.
4. **Tests:**
   - Update & expand `guides_repository_and_cache_test.dart`, `guides_screens_test.dart`, and `app_database_and_migration_test.dart`.

---

## Stage 6 & 7 — Integration, Render 502 Investigation & Deliverables

- Verify Alembic migrations (`alembic upgrade head` against isolated test PostgreSQL/SQLite verification; never reset or downgrade Neon), `compileall`, `ruff check .`, `pytest -v`, `dart format .`, `flutter analyze`, `flutter test -j 1`, and `flutter build apk --debug` (checking C:/D: space).
- Add safe startup/readiness diagnostics for Render (`PORT` visibility / non-secret startup config logging) without weakening `validate_production_secrets()`, and document exact Render settings & live status honestly.
- Complete all required `docs/*.md` deliverables.
