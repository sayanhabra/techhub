# Phase 9 — Cloud Sync Audit (`d:\TechHub`)

**Audit Date:** 2026-12-19  
**Scope:** FastAPI Backend (`d:\TechHub\backend`) + Flutter App (`d:\TechHub\flutter_app`)  
**Baseline Automated Checks:** Backend `pytest -q`: `23 passed`; `ruff check .`: clean; Flutter `flutter test -j 1 --no-pub`: `146 passed` (mocked HTTP only).  
**Production Endpoint Status (`https://techhub-api-dev.onrender.com`):** **BROKEN / UNREACHABLE** (`HTTP 502`, `x-render-routing: no-deploy`).

---

## 1. Executive Audit Summary

Phase 9 already has a solid architectural core in both Drift (`schemaVersion = 3`) and FastAPI (`/api/v1/sync/*`, `/api/v1/users/me/preferences`), **but it is not yet 100% complete** across server idempotency, incremental sync cursors, partial-failure resilience, user-preferences cloud sync, scheduled backoff retry, history pull on new devices, and account-deletion local cleanup.

| Area | Status | Evidence & Findings |
|---|---|---|
| Drift `SyncOperations` & `SyncMetadata` | **PARTIALLY COMPLETE** | Durable SQLite tables exist in `app_database.dart` (`operationId`, `ownerUserId`, `entityType`, `entityId`, `operationType`, `payloadJson`, `createdAt`, `retryCount`, `nextRetryAt`, `lastErrorCode`, `status`). Missing `lastAttemptAt` column, `lastSyncCursor` column in `SyncMetadata`, and atomic inside-transaction enqueueing in repositories. |
| Queue operation types (`CREATE`, `UPDATE`, `DELETE`) | **PARTIALLY COMPLETE** | Uses `upsert`, `delete`, `clear` instead of explicit `create`, `update`, `delete` distinction in queue semantics/auditing. |
| Favorites sync (Flutter + Backend) | **PARTIALLY COMPLETE** | Backend supports `GET`/`PUT`/`DELETE /sync/favorites`; `FavoriteOut` omits `updated_at` and lacks `?since=` cursor. Flutter `SyncEngine._pushPendingFavorites` aborts the whole sync loop on the first `DioException` (`rethrow;`), blocking subsequent items/entities. |
| Digital Notes sync & conflict resolution | **PARTIALLY COMPLETE** | Backend batch upsert (`POST /sync/notes/batch`) + soft-delete tombstones work (`client_id` idempotent). Backend lacks optimistic concurrency guard (`expected_updated_at` / version check) and `?since=` cursor. Flutter `NoteConflictResolver` & conflict UI in `DigitalNotesWorkspace` exist (`Keep Mine` / `Use Server`), but `DriftNotesRepository` calls `_enqueueNoteOp` outside the DB transaction. |
| Tool Execution History sync | **PARTIALLY COMPLETE** | Backend `POST /sync/history` lacks unique `(user_id, client_op_id)` idempotency enforcement (network retry after server commit creates duplicates). Flutter pushes `POST /sync/history` and `DELETE /sync/history`, **never pulls** remote history (`GET /sync/history`) on new device/login, and `_pushPendingHistory` aborts loop on first error. |
| User Preferences sync | **PARTIALLY COMPLETE** | Backend `GET / PATCH /api/v1/users/me/preferences` is **COMPLETE** (`theme_mode`, `language_code`, `default_pdf_quality`, `default_image_quality`, `notifications_enabled`, `analytics_opt_in`). Flutter integration is **NOT IMPLEMENTED** (`ThemeController` & `LocaleController` are `SharedPreferences`-only; no `preferences` sync queue or remote pull/push). |
| Sync Engine (full/incremental/backoff/recovery) | **PARTIALLY COMPLETE** | Single-flight mutex, Pull-before-Push, exponential backoff + `+/-20%` jitter, `401` pause (`authRequired`), and `AppLifecycleListener` / `ConnectivityPlusMonitor` exist. Missing: per-item isolation during batch/list loops (partial failures abort later entities), in-app scheduled timer for `nextRetryAt`, incremental `since` cursor tracking, and remote history pull. |
| Sync UI & Localization (`en`/`bn`/`hi`) | **COMPLETE** (with room for conflict/status depth) | `SyncStatusCard` renders `localOnly`, `authRequired`, `pending`, `synchronizing`, `synced`, `failed` + offline banner + `Sync Now` / `Retry Sync` in `ProfileScreen`, `FavoritesScreen`, `DigitalNotesWorkspace` across `en`, `bn`, `hi`. Missing: synced settings indicator / detailed conflict count surfacing where helpful. |
| Account Safety (Isolation, Logout, Delete) | **PARTIALLY COMPLETE** | Per-account `ownerUserId` partitioning & guest rejection work; mid-flight owner change aborts `SyncEngine`. **GAP:** `AuthController.deleteAccount()` clears tokens only and leaves the deleted user's local Drift rows (`favorites`, `recents`, `logs`, `notes`, `syncOperations`, `syncMetadata`, `guideBookmarks`, `guideReadingStates`) on disk. |
| Live FastAPI + Neon E2E Verification | **NOT TESTED** | All Flutter sync tests use `MockHttpClientAdapter`; Render deployment currently returns HTTP 502 (`x-render-routing: no-deploy`). |

---

## 2. Detailed Backend Audit (`d:\TechHub\backend\app\modules\sync` & `users`)

- **Models (`app/modules/sync/models.py`):**
  - `UserFavorite`: has `TimestampMixin` (`created_at`, `updated_at`), `UniqueConstraint("user_id", "target_type", "target_id")`.
  - `ToolHistory`: lacks `client_op_id` column and unique constraint `(user_id, client_op_id)`.
  - `Note`: has `UniqueConstraint("user_id", "client_id")`, `is_deleted`, `TimestampMixin`, no integer `version` / concurrency token.
- **Router / Service (`app/modules/sync/router.py`, `service.py`):**
  - `GET /sync/favorites`: returns `list[FavoriteOut]` (missing `updated_at` and `?since=` filter).
  - `GET /sync/notes`: returns `list[NoteOut]` with `?include_deleted=` (missing `?since=` filter).
  - `POST /sync/notes/batch`: overwrites unconditionally unless explicit optimistic conflict detection (`expected_updated_at`) is added.
  - `GET /sync/history`: paginated (`limit`, `offset`), missing `?since=` filter.
  - `POST /sync/history`: inserts a new row unconditionally even if `client_op_id` was already processed.
- **Preferences (`app/modules/users/router.py`):**
  - `GET /api/v1/users/me/preferences`, `PATCH /api/v1/users/me/preferences` fully implemented and tested in `tests/test_auth_users.py`.

---

## 3. Detailed Flutter Audit (`d:\TechHub\flutter_app\lib\features\sync` & repositories)

- **Atomic Write + Queue Gap:**
  - `DriftFavoritesRepository.addFavorite` / `removeFavorite`, `DriftNotesRepository.saveNote` / `togglePin` / `deleteNote` / `resolveConflictKeepLocal`, and `DriftHistoryRepository.recordSuccess` / `clearExecutionLogs` / `clearAll` execute the local DB change inside `_db.transaction(...)` and then call `_syncQueue!.enqueueOperation(...)` **after** the transaction commits.
  - Because `DriftSyncQueueRepository.enqueueOperation` opens a second `_db.transaction(...)`, a crash between the two transactions drops the sync op while retaining the local write.
- **Partial Failure Propagation Bug (`SyncEngine`):**
  - `_pushPendingFavorites` catches `DioException`, calls `_handleBatchFailure([op], ...)`, and executes `rethrow;` — aborting remaining favorites and `_pushPendingHistory`!
  - `_pushPendingHistory` does the same (`rethrow;`), preventing unrelated remaining history operations from attempting or marking cycle state accurately when only 1 item has a permanent 4xx error.
- **Scheduled Retry Timer Gap:**
  - `SyncRetryPolicy.computeBackoff` sets `nextRetryAt` in `SyncOperations`, but `SyncController` never schedules a `Timer` for `nextRetryAt` while the app remains foregrounded.
- **Account Deletion Local Cleanup Gap:**
  - `AuthController.deleteAccount()` clears secure storage tokens via `AuthRepositoryImpl.deleteAccount()` without purging the deleted account's Drift rows (`ownerUserId == deletedUserId`).

---

## 4. Audit Checklist Classification

| Requirement | Status |
|---|---|
| Durable Drift sync queue (`SyncOperations`) | PARTIALLY COMPLETE (missing `lastAttemptAt`, explicit `create`/`update`/`delete` mapping, and atomic tx enqueue) |
| Queue survives app restart | COMPLETE |
| Duplicate op prevention / collapsing | COMPLETE |
| Never store tokens or log secrets | COMPLETE |
| Favorites sync | PARTIALLY COMPLETE (partial failure rethrow bug; missing `updated_at`/`since`) |
| Digital Notes sync | PARTIALLY COMPLETE (missing backend `since` & optimistic concurrency option; non-atomic enqueue) |
| Tool History sync | PARTIALLY COMPLETE (missing backend `client_op_id` idempotency, missing pull sync on new device, partial failure rethrow bug) |
| User Preferences sync | NOT IMPLEMENTED (Flutter client missing despite backend endpoints existing) |
| Initial full + incremental (`since` cursor) sync | PARTIALLY COMPLETE (`SyncMetadata` lacks cursor; backend lacks `?since=`) |
| Exponential backoff with jitter | PARTIALLY COMPLETE (computed & stored, but no active retry timer in `SyncController`) |
| Conflict resolution | PARTIALLY COMPLETE (`NoteConflictResolver` works; backend `expected_updated_at` check missing) |
| Connectivity & Auth trigger | COMPLETE |
| Background retry (where supported on Android) | NOT IMPLEMENTED / LIMITED (foreground lifecycle + connectivity only) |
| Sync UI (`en`/`bn`/`hi`) | COMPLETE |
| Account isolation & logout safety | COMPLETE |
| Account deletion local data purge | NOT IMPLEMENTED |
| Live backend E2E sync verification | NOT TESTED |
