# Phase 9 — Offline-First Cloud Synchronization

**Project:** TechHub+ (`d:\TechHub\flutter_app\`) & FastAPI Backend (`d:\TechHub\backend\`)  
**Phase Status:** Verified via Automated Suite (Static Analysis: 0 issues; Automated Tests: 122/122 PASS with `MockHttpClientAdapter`; Live End-to-End FastAPI Runtime Sync & Android Background Execution: NOT TESTED)

---

## 1. Mandatory Backend Audit & Capability Matrix

Inspected `d:\TechHub\backend\API_CONTRACT.md`, `PROJECT_STATUS.md`, `app/modules/sync/{models,schemas,router,service}.py`, and `tests/test_sync.py`:

| Entity | Backend Endpoints | Idempotency & Tombstone Support | Identified Backend Limitations |
|---|---|---|---|
| **Favorites** | `GET /api/v1/sync/favorites?target_type=tool`, `PUT /api/v1/sync/favorites`, `DELETE /api/v1/sync/favorites/{target_type}/{target_id}` | Upsert is idempotent on `(user_id, target_type, target_id)`. `DELETE` returns `404` if missing (client treats `404` as idempotent success). | No `updated_at` timestamp, no `since` delta cursor, and no `is_deleted` tombstones on `UserFavorite`. Full list reconciliation is required. |
| **Digital Notes** | `GET /api/v1/sync/notes?include_deleted=true\|false`, `POST /api/v1/sync/notes/batch`, `DELETE /api/v1/sync/notes/{note_id}` | Batch upsert is idempotent on `(user_id, client_id)` (`1..100` items) and supports tombstones via `is_deleted: true`. | `upsert_notes_batch` overwrites fields unconditionally without server-side `version`/ETag or `expected_updated_at` optimistic concurrency checks, and `GET /sync/notes` lacks a `since` cursor filter. |
| **Tool History** | `GET /api/v1/sync/history`, `POST /api/v1/sync/history`, `DELETE /api/v1/sync/history` | Append-only metadata log (`ToolHistory`); bulk clear supported via `DELETE`. | `POST /api/v1/sync/history` creates a new UUID row per request with no server-enforced unique `client_op_id` constraint. Client attaches `metadata_json.client_op_id` for diagnostics. |

**Backend Modification Decision:** Zero FastAPI/Alembic modifications were required because `/api/v1/sync/*` already provides idempotent favorites upsert, client-UUID batch notes upsert with soft deletes, and metadata-only history logging. For notes concurrency, a future backend enhancement adding an integer `version` column and `409 Conflict` response to `POST /sync/notes/batch` would close the rare `GET`-to-`POST` race window across concurrent devices.

---

## 2. Offline-First Sync Architecture (`lib/features/sync/`)

- **Domain:**
  - `sync_operation.dart`: `SyncEntityType` (`favorite`, `note`, `history`), `SyncOperationType` (`upsert`, `delete`, `clear`), `SyncOperationStatus`, `SyncOperationRecord`, and `SyncUuid.v4()` (RFC 4122 v4 via `Random.secure()`).
  - `sync_status.dart`: `SyncOverallStatus` (`localOnly`, `authRequired`, `pending`, `synchronizing`, `synced`, `failed`), `RecordSyncState`, `SyncQueueSummary`, and `SyncState`.
  - `sync_repository.dart`: `SyncQueueRepository` interface.
- **Data:**
  - `sync_models.dart` & `sync_api.dart`: Freezed/JSON-serializable DTOs (with `@JsonSerializable(explicitToJson: true)` on `NoteBatchSyncRequestDto`) and Retrofit client reusing the centralized `dioProvider` (`authInterceptor` + token refresh).
  - `sync_queue_repository.dart`: `DriftSyncQueueRepository` backed by `SyncOperations` & `SyncMetadata` SQLite tables.
  - `conflict_resolver.dart`: `SyncRetryPolicy` & `NoteConflictResolver`.
  - `connectivity_monitor.dart`: `ConnectivityPlusMonitor` (`connectivity_plus: ^7.3.2`) + `StaticConnectivityMonitor` for tests.
  - `sync_engine.dart`: Single-flight `SyncEngine` coordinating Pull-before-Push synchronization.
- **Presentation:**
  - `sync_controller.dart`: `SyncController` (`@Riverpod(keepAlive: true)`), `activeOwnerUserIdProvider`, `syncQueueRepositoryProvider`, `syncEngineProvider`, and `connectivityMonitorProvider`.
  - `sync_status_widget.dart`: Localized `SyncStatusCard` (full & compact variants) integrated into `ProfileScreen`, `FavoritesScreen`, and `DigitalNotesWorkspace`.

---

## 3. Database Schema v2 & Migration (`AppDatabase`)

Upgraded `AppDatabase` (`lib/core/storage/app_database.dart`) from `schemaVersion = 1` to **`schemaVersion = 2`** using `TableMigration` inside `onUpgrade`:
- Added `ownerUserId` (default `'guest'`) and `syncStatus` (`'localOnly'`) to `FavoriteTools`, `RecentTools`, `ToolExecutionLogs`, and `LocalNotes`.
- Changed `FavoriteTools`, `RecentTools`, and `LocalNotes` primary keys cleanly via `TableMigration` to include `ownerUserId` (`{ownerUserId, slug}` / `{ownerUserId, id}`).
- Added note sync & conflict columns to `LocalNotes`: `isDeleted`, `serverId`, `serverUpdatedAt`, `conflictServerTitle`, `conflictServerContent`, `conflictServerPinned`, `conflictServerUpdatedAt`.
- Created `SyncOperations` (indexed by `(ownerUserId, status, nextRetryAt)` and `(ownerUserId, entityType, entityId)`) and `SyncMetadata` (`ownerUserId` PK, `lastSyncedAt`, `lastErrorCode`).
- Tested v1 -> v2 migration directly on a seeded Phase 8 SQLite file (`app_database_and_migration_test.dart`).

---

## 4. Retry Policy, Conflict Resolution & Privacy

- **Queue Collapsing & Retry Policy:**
  - Pending mutations for the same `(ownerUserId, entityType, entityId)` collapse so rapid favorite toggles or repeated note edits produce a single pending operation.
  - Retryable errors (`5xx`, `429`, timeouts) increment `retryCount` up to `maxRetries = 5` and schedule `nextRetryAt` with exponential backoff (`2s * 2^attempt`, capped at `300s`) and `+/- 20%` jitter.
  - HTTP `401` pauses sync immediately (`SyncOverallStatus.authRequired`) **without** incrementing `retryCount` or deleting queued changes.
  - HTTP `400`/`403`/`404` on notes/history or `422` mark operations `failedPermanent`, recoverable manually via `Retry Sync`.
- **Conflict Resolution:**
  - **Favorites:** Pending local mutations are preserved before reconciling server list; `DELETE` `404` is treated as idempotent completion; synced rows reflect server state.
  - **Digital Notes (Pull-before-Push):** Pulls `GET /sync/notes?include_deleted=true` first and compares `remote.updatedAt` (server timestamp) against `local.serverUpdatedAt`. If `remote.updatedAt` advanced while `local` also has pending local changes and differs in content/pin/tombstone state, `SyncEngine` marks `syncStatus = conflict` and preserves both versions so the user chooses **"Keep Mine"** or **"Use Server"** inside `DigitalNotesWorkspace`.
  - **Tool History:** Only privacy-sanitized summaries (`SafeHistorySanitizer`) are queued; Wi-Fi passwords, UPI VPAs/amounts, file paths, and note contents are never transmitted in history payloads.

---

## 5. Account Isolation & Foreground Lifecycle

- Every table row and sync operation carries `ownerUserId` (`'guest'` when unauthenticated, `user.id` when authenticated).
- `DriftSyncQueueRepository.enqueueOperation` rejects `'guest'` or empty `ownerUserId` (`ArgumentError`), ensuring guest local usage never auto-uploads to any account.
- Repository queries filter strictly by `activeOwnerUserIdProvider`. Switching accounts updates watched streams immediately, and mid-flight account transitions abort `SyncEngine` (`SyncCycleStatus.abortedAccountChanged`).
- **Connectivity & Lifecycle:** Foreground sync triggers on authentication, connectivity transition (`offline -> online`), queue enqueue while online, `AppLifecycleState.resumed`, and manual `Sync Now` / `Retry Sync`. Unverified OS-guaranteed background WorkManager sync is intentionally omitted per Phase 9 requirements.

---

## 6. Dependencies Added (`pubspec.yaml`)

- `connectivity_plus: ^7.3.2`

---

## 7. Verification Results

- `dart run build_runner build --delete-conflicting-outputs`: **PASS**
- `dart format .`: **PASS**
- `flutter analyze`: **PASS** (`No issues found!`)
- `flutter test -r expanded`: **PASS** (**122/122 tests passed**, 0 failed — includes all Phase 2–8 tests plus 12 new Phase 9 sync tests in `test/features/sync/sync_queue_and_conflict_test.dart`, `test/features/sync/sync_engine_integration_test.dart`, and `test/features/sync/sync_ui_test.dart`, plus SQLite v1 -> v2 migration test in `test/core/storage/app_database_and_migration_test.dart`).
- **Backend Modifications:** None (`d:\TechHub\backend\` unchanged; existing `tests/test_sync.py` not modified).
- **Live FastAPI Sync & Android Background Execution:** **NOT TESTED** interactively against a running FastAPI server or Android background scheduler in this session.
