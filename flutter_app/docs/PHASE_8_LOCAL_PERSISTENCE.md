# Phase 8 — Local Database, Favorites & Tool History

**Project:** TechHub+ (`d:\TechHub\flutter_app\`)  
**Phase Status:** Verified (Automated Tests: 110/110 PASS; Static Analysis: 0 issues; Android Emulator Restart Test: NOT TESTED interactively — SQLite file reopen verified in automated tests)

---

## 1. Initial Architecture Audit Summary

Before implementing Phase 8, existing local storage was audited:
- **Theme & Locale (`ThemeController`, `LocaleController`):** Kept in `SharedPreferences` as lightweight key-value UI preferences.
- **Auth Tokens (`SecureTokenStorage`):** Kept strictly in `FlutterSecureStorage`; never moved to SQLite or `SharedPreferences`.
- **Legacy Digital Notes (`SharedPrefsNotesStore`):** Stored as a single JSON array under `techhub_local_digital_notes_v1` in `SharedPreferences` with no indexes, search, or pinning.
- **Legacy Tool History (`LocalHistoryController`):** Stored as a single JSON array under `techhub_local_tool_history_v1` in `SharedPreferences` with no execution counts, category snapshots, or separate execution audit logs.
- **Favorites (`FavoritesScreen`):** Previously a static placeholder empty state with no local persistence and no favorite toggles on Home, Explore, or Tool Detail.

---

## 2. Database Selection: Drift (SQLite) vs Hive CE

**Selected Primary Local Database:** **Drift (`drift` 2.36.0 + `drift_flutter` 0.3.1 + `drift_dev` 2.36.0)**

| Criterion | Drift (SQLite) | Hive CE |
|---|---|---|
| Structured relational queries | Native SQL `WHERE`, `ORDER BY`, `LIMIT`, joins | Manual in-memory box iteration & Dart sorting |
| Indexing & sorting | Explicit SQL indexes (`isPinned DESC, updatedAt DESC`, `lastUsedAt DESC`) | No native multi-column composite indexes |
| Atomic upsert & counters | SQL transactions (`executionCount + 1`, `InsertMode.insertOrReplace`) | Read-modify-write in Dart |
| Schema migrations | First-class integer `schemaVersion` + `MigrationStrategy(onUpgrade)` | Manual `TypeAdapter` field numbering |
| Testability | `DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true)` & file-backed `NativeDatabase` | Temp directory setup per test |
| Future sync alignment | Column-for-column parity with FastAPI/PostgreSQL models | Unstructured binary maps |

`SharedPreferences` remains strictly for lightweight settings (`ThemeMode`, `Locale`, and legacy migration completion flag). `FlutterSecureStorage` remains exclusively responsible for JWT access/refresh tokens.

---

## 3. Database Schema & Safe Migration (`lib/core/storage/`)

**Database Class:** `AppDatabase` (`lib/core/storage/app_database.dart`, `schemaVersion = 1`)  
**Connection Management:** `appDatabaseProvider` (`lib/core/storage/database_providers.dart`) opens `driftDatabase(name: 'techhub_local')` in runtime environments and defaults to `AppDatabase.inMemory()` under `flutter test` (unless overridden with a file-backed database).

### Tables & Indexes
1. **`favorite_tools` (`FavoriteTools`):**
   - `slug` (`TEXT PRIMARY KEY`), `toolName`, `categorySlug` (nullable), `categoryName` (nullable), `shortDescription`, `iconName`, `executionMode`, `isPremium`, `createdAt`.
   - Index: `idx_favorites_created_at` on `(createdAt)`.
2. **`recent_tools` (`RecentTools`):**
   - `slug` (`TEXT PRIMARY KEY`), `toolName`, `categorySlug` (nullable), `categoryName` (nullable), `lastSummary`, `lastUsedAt`, `executionCount`.
   - Index: `idx_recent_tools_last_used_at` on `(lastUsedAt)`.
3. **`tool_execution_logs` (`ToolExecutionLogs`):**
   - `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`), `slug`, `toolName`, `status` (`success` | `failure`), `safeSummary`, `durationMs` (nullable), `executedAt`.
   - Indexes: `idx_exec_logs_executed_at` on `(executedAt)`, `idx_exec_logs_slug` on `(slug)`.
4. **`local_notes` (`LocalNotes`):**
   - `id` (`TEXT PRIMARY KEY`), `title`, `content`, `isPinned`, `createdAt`, `updatedAt`.
   - Index: `idx_local_notes_pin_updated` on `(isPinned, updatedAt)`.

### Migration & Recovery Strategy
- **Schema Strategy:** `MigrationStrategy` enables `PRAGMA foreign_keys = ON` in `beforeOpen`, creates all tables & indexes in `onCreate`, and provides `onUpgrade` hooks for future schema versions.
- **Legacy Data Migration (`LegacyDataMigrator`):**
  - Automatically and idempotently migrates existing Phase 7 `SharedPreferences` notes (`techhub_local_digital_notes_v1`) and recent tools (`techhub_local_tool_history_v1`) inside a single Drift transaction using `InsertMode.insertOrIgnore`.
  - Sets `techhub_drift_legacy_migrated_v1 = true` **only after** transaction commit succeeds.
  - Preserves legacy `SharedPreferences` keys non-destructively so no user data is lost on partial failure; malformed JSON falls back safely without crashing startup.
- **Metadata Export (`exportSafeMetadataSnapshot()`):** Exports schema version, favorite tool metadata, recent tool counts, and log count as JSON without auth tokens, passwords, or private note bodies.

---

## 4. Favorites, History & Notes Architecture

### Favorites (`lib/features/favorites/`)
- `FavoriteTool` entity stores an offline metadata snapshot so favorites remain readable offline and when removed from a future catalog update.
- `DriftFavoritesRepository` guarantees primary-key deduplication on `slug`, atomic `toggleFavorite`, and newest-first ordering (`createdAt DESC`).
- Wired across **Home**, **Explore**, **Tool Detail (`AppBar`)**, and **Favorites Screen** via `favoritesListProvider`, `favoriteSlugsProvider`, and `FavoritesController`.
- **Unavailable Catalog Tools:** When a live catalog is loaded and a favorited slug is absent or inactive (and has no local executor), `FavoritesScreen` displays `Unavailable in catalog` (`favoriteUnavailableBadge`) and an explanatory hint while keeping saved metadata and removal functional.

### Recently Used & Safe Execution History (`lib/features/history/`)
- `DriftHistoryRepository` separates `recent_tools` (up to `20` entries, deduplicated by `slug`, incremented `executionCount` on success) from `tool_execution_logs` (up to `100` entries, recording both `success` and `failure` runs).
- **Failures Excluded from Usage:** `recordFailure` logs to `tool_execution_logs` only and never creates or updates `recent_tools`.
- **Home Recently Used:** Displays up to 5 recent tools from `recentToolsListProvider` with category name, safe summary, `N× used` counter when `> 1`, Clear action, and navigation to `ExecutionHistoryScreen` (`/profile/history`).

### Digital Notes (`lib/features/notes/` & `DigitalNotesWorkspace`)
- `DriftNotesRepository` backs `DigitalNotesExecutor` via `tools_providers.dart`, while keeping `LocalNotesStore` fallback support for isolated unit tests.
- Features added: **SQLite search (`title` + `content`), Pin/Unpin (`isPinned DESC, updatedAt DESC`), edit preservation of `createdAt` & pin state, updated timestamp display, distinct empty vs no-search-results states, and delete confirmation `AlertDialog`.**

---

## 5. Privacy & Security Exclusions (`SafeHistorySanitizer`)

`SafeHistorySanitizer` (`lib/features/history/data/safe_history_sanitizer.dart`) strips sensitive values before writing to SQLite:
- **`upi-qr-generator`:** Stores only `'UPI QR generated'` (never payee VPA, payee name, amount, or transaction note).
- **`wifi-qr-generator`:** Stores only `'Wi-Fi QR generated (<protocol>)'` (never SSID or Wi-Fi password).
- **`digital-notes`:** Stores only `'Local note updated'` (never note title or note body).
- **`image-compress`:** Stores only byte size reduction summary (never file path or binary contents).
- **Validation/Execution Failures:** Stores only `'Validation error (<code.name>)'` (never raw user input).

---

## 6. Dependencies Added (`pubspec.yaml`)

- `drift: ^2.36.0`
- `drift_flutter: ^0.3.1`
- `drift_dev: ^2.36.0` (dev dependency)

---

## 7. Files Created & Modified

### Created
- `lib/core/storage/app_database.dart` (+ `.g.dart`)
- `lib/core/storage/legacy_data_migrator.dart`
- `lib/core/storage/database_providers.dart` (+ `.g.dart`)
- `lib/features/favorites/domain/favorite_tool.dart`
- `lib/features/favorites/domain/favorites_repository.dart`
- `lib/features/favorites/data/drift_favorites_repository.dart`
- `lib/features/favorites/presentation/controllers/favorites_controller.dart` (+ `.g.dart`)
- `lib/features/history/domain/recent_tool_entry.dart`
- `lib/features/history/domain/tool_execution_log.dart`
- `lib/features/history/domain/history_repository.dart`
- `lib/features/history/data/safe_history_sanitizer.dart`
- `lib/features/history/data/drift_history_repository.dart`
- `lib/features/history/presentation/controllers/history_controller.dart` (+ `.g.dart`)
- `lib/features/history/presentation/screens/execution_history_screen.dart`
- `lib/features/notes/domain/note_item.dart`
- `lib/features/notes/domain/notes_repository.dart`
- `lib/features/notes/data/drift_notes_repository.dart`
- `lib/features/notes/presentation/controllers/notes_providers.dart` (+ `.g.dart`)
- `test/core/storage/app_database_and_migration_test.dart`
- `test/features/persistence/repositories_test.dart`
- `test/features/persistence/persistence_screens_test.dart`
- `docs/PHASE_8_LOCAL_PERSISTENCE.md`

### Modified
- `pubspec.yaml` & `pubspec.lock`
- `lib/core/routing/app_routes.dart` & `lib/core/routing/app_router.dart`
- `lib/core/widgets/techhub_tool_card.dart`
- `lib/features/favorites/presentation/favorites_screen.dart`
- `lib/features/home/presentation/home_screen.dart`
- `lib/features/explore/presentation/explore_screen.dart`
- `lib/features/catalog/presentation/screens/tool_detail_screen.dart`
- `lib/features/profile/presentation/profile_screen.dart`
- `lib/features/tools/domain/tool_input.dart` & `lib/features/tools/domain/tool_execution_result.dart`
- `lib/features/tools/data/local_notes_store.dart`
- `lib/features/tools/data/executors/digital_notes_executor.dart`
- `lib/features/tools/presentation/controllers/tools_providers.dart`
- `lib/features/tools/presentation/controllers/tool_execution_controllers.dart`
- `lib/features/tools/presentation/widgets/digital_notes_workspace.dart`
- `lib/l10n/app_en.arb`, `lib/l10n/app_bn.arb`, `lib/l10n/app_hi.arb` (+ generated localizations)
- `test/features/tools/local_tools_screens_test.dart`

---

## 8. Verification Results

- `dart run build_runner build --delete-conflicting-outputs`: **PASS**
- `dart format .`: **PASS**
- `flutter analyze`: **PASS** (`No issues found!`)
- `flutter test -r expanded`: **PASS** (**110/110 tests passed**: all 98 Phase 2–7 tests + 12 Phase 8 database, migration, repository, and UI integration tests)
- **File-Backed Restart Persistence:** **PASS** in automated tests (`app_database_and_migration_test.dart` and `repositories_test.dart` close & reopen SQLite `NativeDatabase(dbFile)`).
- **Android Emulator / Hardware Restart Test:** **NOT TESTED** interactively in this session (`Pixel_4_API_36` and `flutter_emulator` listed by `flutter emulators`, plus `M2006C3LI` physical device detected via USB, without interactive emulator boot/restart).

---

## 9. Known Limitations
1. Cloud sync for favorites, history, and notes remains intentionally deferred per Phase 8 scope restrictions.
2. Live Android emulator cold-restart verification has not been executed interactively on device/emulator yet.
3. Bundled font `.ttf` files for offline `GoogleFonts` fallback remain an existing release-readiness task.
