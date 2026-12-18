# Phase 10 — Guides & Recovery Content

**Project:** TechHub+ (`d:\TechHub\flutter_app\`) & FastAPI Backend (`d:\TechHub\backend\`)  
**Phase Status:** Verified via Automated Suite (`flutter analyze`: 0 issues; `flutter test -r expanded -j 1`: 137/137 PASS with `MockHttpClientAdapter`; Live FastAPI/PostgreSQL Runtime & Physical/Emulator Android Execution: NOT TESTED)

---

## 1. Mandatory Backend Audit & API Contract Findings

Inspected `d:\TechHub\backend\app\modules\guides\{models.py,schemas.py,router.py,service.py}`, `d:\TechHub\backend\scripts\seed.py`, and `d:\TechHub\backend\API_CONTRACT.md` before implementation.

### Implemented Backend Endpoints

| Endpoint | Auth | Query / Path Params | Server Behavior & Response |
|---|---|---|---|
| `GET /api/v1/guides` | Public | Optional `?platform=whatsapp\|instagram\|snapchat\|android` | Returns `list[RecoveryGuideOut]` filtered by `is_published=True` and ordered by `sort_order ASC, title ASC`. |
| `GET /api/v1/guides/{slug}` | Public | Path `{slug}` (`string`) | Returns `RecoveryGuideOut` or HTTP `404` when missing or unpublished. |

### `RecoveryGuideOut` & `GuideStep` Schema

- `RecoveryGuideOut`: `id` (UUID), `slug` (`str`, unique), `platform` (`whatsapp | instagram | snapchat | android`), `title`, `summary`, `disclaimer`, `steps_json` (`list[GuideStep]`), `android_min_sdk` (`int`, default `26`), `sort_order` (`int`), `updated_at` (`datetime`).
- `GuideStep`: `step_number` (`int`), `title` (`str`), `instruction` (`str`), `android_settings_action` (`str | null`).
- **Content Format:** Structured JSON plain-text steps (no HTML/JavaScript, no binary images or attachments). Seed script `seed.py` seeds 1 guide (`whatsapp-google-drive-restore`).

### Backend Limitations & Unsupported Features (Documented Honestly)

| Feature | Status | Flutter Handling |
|---|---|---|
| Server-side search (`?q=`) | NOT IMPLEMENTED | Client-side debounced filtering (350 ms) over fetched/cached `title`, `summary`, `platform`, and step text; superseded requests are cancelled via `CancelToken`. |
| Server pagination (`limit`/`offset`) | NOT IMPLEMENTED | Fetches full published guide list for the active platform scope. |
| Server-translated guide text (`Accept-Language`) | NOT IMPLEMENTED | UI chrome, filters, badges, progress, and errors are localized in `en`, `bn`, and `hi`; when `locale != 'en'`, `GuideDetailScreen` displays `guideServerContentNote` clarifying that body text remains in the server's published language. |
| Explicit integer `version` / ETag | NOT IMPLEMENTED | Uses `updated_at`, primary key `slug`, and full-scope / platform-scope server-list reconciliation to remove deleted or unpublished guides. |
| Images, attachments, related guide links | NOT IMPLEMENTED | No `related_slugs` or binary blobs exist in `RecoveryGuideOut`; omitted rather than fabricated. |
| Cloud-synced guide bookmarks / progress | NOT IMPLEMENTED | FastAPI `/api/v1/sync` supports tool favorites (`target_type=tool`), notes, and history—not recovery guides. Bookmarks and step progress remain private per-account local Drift storage (`ownerUserId`). |

**Backend Modification Decision:** Zero FastAPI/Alembic modifications were required or made.

---

## 2. Flutter Guides Architecture (`lib/features/guides/`)

- **Domain:**
  - `domain/entities/guide_entity.dart`: `GuidePlatform`, `GuideStepEntity`, `GuideEntity`, `GuidesFetchResult`, `GuideDetailFetchResult`.
  - `domain/repositories/guides_repository.dart`: `GuidesRepository` contract.
- **Data:**
  - `data/datasources/guides_api.dart`: Retrofit `GuidesApi` registered as `guidesApiProvider` in `lib/core/network/network_providers.dart`, reusing the centralized `dioProvider` with `@CancelRequest() CancelToken`.
  - `data/datasources/guides_local_data_source.dart`: Drift v3 `GuidesLocalDataSource` providing duplicate-safe guide upserts, deleted-guide reconciliation, offline query fallback, and account-isolated bookmarks and step completion states (`guest` vs authenticated user IDs via `activeOwnerUserIdProvider`).
  - `data/repositories/guides_repository_impl.dart`: `GuidesRepositoryImpl` implementing network-first loading with automatic Drift offline fallback and HTTP `404` stale-cache eviction.
- **Presentation:**
  - `presentation/controllers/guides_controller.dart`: `GuidesController` (`@riverpod` Freezed state) with 350 ms search debounce, `CancelToken` cancellation on superseded filter/refresh requests, `bookmarkedGuideSlugsProvider`, `guideCompletedStepsProvider`, and `guideDetailProvider`.
  - `presentation/screens/guides_screen.dart`: `GuidesScreen` with responsive phone `ListView` and tablet `GridView` (`>= 720px`, `mainAxisExtent: 224`), horizontal platform `FilterChip` bar, `Saved` bookmark filter, offline cache banner, loading, empty, error/retry, and pull-to-refresh.
  - `presentation/screens/guide_detail_screen.dart`: `GuideDetailScreen` rendering safe plain-text steps, disclaimer card, Android SDK requirement badge, bookmark toggle, native plain-text sharing via `share_plus`, copyable `android_settings_action` chip (`Clipboard.setData`), interactive step completion progress, HTTP `404` not-found screen, and Dark/Light + 3-language UI.
  - `presentation/widgets/guide_card.dart` & `guide_visuals.dart`: Platform iconography, color mapping, Hero icon transition, bookmark button, and offline-copy indicator.

---

## 3. Offline Reading & Drift Database Schema v3 (`AppDatabase`)

Upgraded `AppDatabase` (`lib/core/storage/app_database.dart`) from `schemaVersion = 2` to **`schemaVersion = 3`**:

- Added `CachedGuides` (PK `slug`, index `idx_cached_guides_platform_sort` on `platform, sortOrder, title`) storing serialized structured plain-text steps (`stepsJson`), `serverUpdatedAt`, and `cachedAt` without storing binary blobs.
- Added `GuideBookmarks` (composite PK `{ownerUserId, slug}`, index `idx_guide_bookmarks_owner_created` on `ownerUserId, createdAt`).
- Added `GuideReadingStates` (composite PK `{ownerUserId, slug}`) storing completed step numbers JSON (`completedStepsJson`).
- Added `if (from < 3)` migration creating all three tables and indexes while preserving existing Phase 8/9 favorites, recents, execution logs, notes, and sync queue rows.

---

## 4. Routing & Navigation Entry Points

Updated `lib/core/routing/app_routes.dart` and `lib/core/routing/app_router.dart`:
- `/guides` -> `GuidesScreen()`
- `/guides/category/:platform` -> `GuidesScreen(initialPlatform: GuidePlatform.fromApi(platform))` (registered before `/guides/:slug` so `category` resolves before the slug pattern)
- `/guides/:slug` -> `GuideDetailScreen(slug: slug)`

Added localized navigation entry points in `lib/features/home/presentation/home_screen.dart` (Recovery Guides card below Recently Used) and `lib/features/profile/presentation/profile_screen.dart` (Recovery Guides tile).

---

## 5. Localization (English, Bengali, Hindi)

Added 27 Phase 10 UI keys (`guidesTitle` through `openGuidesAction`) across `lib/l10n/app_en.arb`, `lib/l10n/app_bn.arb`, and `lib/l10n/app_hi.arb`, regenerated via `flutter gen-l10n`.  
Existing `test/localization_test.dart` verifies 100% key parity across `en`, `bn`, and `hi`, while `test/features/guides/guides_screens_test.dart` verifies Bengali and Hindi `GuideDetailScreen` rendering in dark theme including `guideServerContentNote`.

---

## 6. Verification Matrix & Status

| Check | Status | Notes |
|---|---|---|
| Backend contract audit (`app/modules/guides/*`, `seed.py`) | PASS | Verified `RecoveryGuideOut` & `GuideStep` contract directly from backend source; 0 backend edits needed |
| `dart run build_runner build` | PASS | Drift v3, Retrofit `GuidesApi`, Riverpod providers, Freezed models generated |
| `dart format .` | PASS | 192 files formatted |
| `flutter analyze` | PASS | `No issues found!` |
| Drift v3 schema & v2 -> v3 migration tests | PASS | 6/6 tests in `test/core/storage/app_database_and_migration_test.dart` |
| Guides unit, DTO, offline cache & SQLite reopen tests | PASS | 6/6 tests in `test/features/guides/guides_repository_and_cache_test.dart` |
| Guides screens, reader, search, cancel, tablet & i18n widget tests | PASS | 8/8 tests in `test/features/guides/guides_screens_test.dart` |
| Full `flutter test -r expanded` suite | PASS | Sequential `flutter test -r expanded -j 1` passed `137/137` (parallel `flutter test -r expanded` hit 1 pre-existing Phase 6 20 ms timing flake in `catalog_repository_and_controllers_test.dart`, which passed `6/6` in isolation) |
| Live FastAPI + PostgreSQL integration runtime | NOT TESTED | All HTTP tests used `MockHttpClientAdapter`; no live server round-trip run in Phase 10 |
| Android emulator / physical device interactive testing | NOT TESTED | Widget/tablet overflow & clipboard behavior tested via `flutter test` only; no interactive Android run |

---

## 7. Known Gaps & Release Risks Before Production

1. **Multi-language Guide Content:** Backend `RecoveryGuide` currently stores single-language content (`en`); localized `bn`/`hi` guides require backend multi-language fields or `?lang=` support in a future backend increment.
2. **Share & Clipboard Platform Plugin Verification:** `GuideDetailScreen` integrates `share_plus` and `Clipboard.setData`; Android share sheet invocation remains **NOT TESTED** on a physical/emulator Android device.
3. **Timing Flake Note on Pre-existing Catalog Unit Test:** Under heavy multi-isolate parallel `flutter test`, the pre-existing Phase 6 `ExploreCatalogController` real-time `Future.delayed` debounce test (`test/features/catalog/catalog_repository_and_controllers_test.dart`) can occasionally race if CPU is saturated (passed `6/6` when run cleanly).
4. **Live Backend & Font Bundling:** Bundling `Inter`, `Noto Sans Bengali`, and `Noto Sans Devanagari` font assets plus live FastAPI verification (phases 4–10 against Docker/PostgreSQL) remain required pre-release checkpoints.
