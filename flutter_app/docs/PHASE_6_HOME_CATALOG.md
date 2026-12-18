# TechHub+ Flutter — Phase 6: Home & Catalog API Integration

**Status:** Verified (`build_runner`: clean; `dart format .`: clean; `flutter analyze`: 0 issues; `flutter test`: 74/74 passed; Live backend integration: `NOT TESTED` — local FastAPI server not running)

---

## 1. Backend API Endpoints & Contract Verification

Verified directly against `d:\TechHub\backend\app\modules\catalog\` (`router.py`, `service.py`, `schemas.py`, `models.py`) and `d:\TechHub\backend\API_CONTRACT.md`:

| Endpoint | Method | Auth | Query Params | Response Model |
|---|---|---|---|---|
| `/api/v1/catalog/bootstrap` | `GET` | Public | — | `BootstrapResponse` (`categories`, `tools`, `feature_flags`, `theme_palette`) |
| `/api/v1/catalog/categories` | `GET` | Public | — | `list[CategoryOut]` (`sort_order ASC, name ASC`) |
| `/api/v1/catalog/tools` | `GET` | Public | `category?`, `execution_mode?`, `featured` (`false`) | `list[ToolOut]` (`sort_order ASC, name ASC`) |
| `/api/v1/catalog/flags` | `GET` | Public | — | `list[FeatureFlagOut]` |

### Documented Backend Contract Constraints & Gaps (Not Fabricated)
1. **No Server-Side Text Search (`q` / `search`):** `GET /api/v1/catalog/tools` only accepts `category`, `execution_mode`, and `featured`. Text search in Explore is explicitly performed client-side over tools fetched for the active category (`clientSearchNotice` in UI).
2. **No Server Pagination or Custom Sorting:** `GET /api/v1/catalog/tools` returns an unpaginated `list[ToolOut]` sorted by `sort_order ASC, name ASC`. No fake `limit`/`offset` parameters are sent.
3. **No Dedicated `/catalog/tools/{slug}` Endpoint:** `ToolDetailScreen` resolves tools by matching `slug` from the live catalog tools endpoint (`CatalogRepository.fetchToolBySlug`).
4. **No Popularity Metrics or `created_at` in `ToolOut`:** `ToolOut` exposes `is_featured` and `sort_order` without usage counters or creation timestamps. Featured tools render from `is_featured == true`, highlighted tools follow backend `sort_order`, and a fake "Recently Added" catalog section was omitted.
5. **Category Tool Counts:** `CategoryOut` has no `tool_count` field, so category counts on Home and Explore are computed accurately from returned `BootstrapResponse.tools` matching each `category_id`.

---

## 2. Catalog Architecture (`lib/features/catalog/`)

- **Data Layer (`data/`):**
  - `catalog_models.dart` (+ `.freezed.dart`, `.g.dart`): `CatalogCategoryDto`, `CatalogToolDto`, `FeatureFlagDto`, `CatalogBootstrapDto` (plus Phase 4 `GuideStepDto`, `RecoveryGuideDto`).
  - `catalog_api.dart` (+ `.g.dart`): Retrofit client exposing `getBootstrap`, `getCategories`, `getTools`, `getFeatureFlags`, and `getGuideBySlug` with `CancelToken` support.
  - `catalog_repository.dart`: Implements `CatalogRepositoryContract` via `guardApiCall`, mapping DTOs into typed domain entities and surfacing sanitized `ApiException` values.
- **Domain Layer (`domain/`):**
  - `catalog_category.dart` (`CatalogCategory`), `catalog_tool.dart` (`CatalogTool`, `ToolExecutionMode`: `offline` | `online` | `hybrid`), `catalog_bootstrap.dart` (`CatalogBootstrap`), and `catalog_repository.dart` (`CatalogRepositoryContract`).
- **Presentation Layer (`presentation/`):**
  - `controllers/catalog_bootstrap_controller.dart`: `@Riverpod(keepAlive: true, retry: _noRetry)` `AsyncNotifier<CatalogBootstrap>` supporting pull-to-refresh (`refresh()`) and error `retry()` without hidden 30-second Riverpod retry hangs.
  - `controllers/explore_catalog_controller.dart`: `@Riverpod(keepAlive: true)` `Notifier<ExploreCatalogState>` handling 400ms debounced search, `clearSearchQuery()`, backend category filtering, `CancelToken` cancellation, sequence-guarded out-of-order response protection, duplicate same-category suppression, and pull-to-refresh.
  - `controllers/tool_detail_controller.dart`: `@Riverpod(retry: _noRetry)` family provider loading `/tools/:slug` with disposal cancellation.
  - `utils/catalog_visual_mapper.dart`: Maps backend `icon_name`, `accent_hex`, and `execution_mode` into Material icons, colors, and localized badges.
  - `screens/tool_detail_screen.dart`: Displays tool metadata (`name`, `shortDescription`, category, execution mode, `featured`/`pro` pills, `minAppVersion`, `configJson`) plus loading, error + retry, and not-found states.

---

## 3. Screen Integrations & Demo Removal

- **`HomeScreen` (`lib/features/home/presentation/home_screen.dart`):**
  - Personalized greeting (`Welcome back, <firstName>` for signed-in users, `Welcome back` for guests), profile/notification actions, search entry (`-> /explore?focus=1`), and isolated `_HomeCatalogSections` consumer so catalog updates avoid rebuilding the header.
  - Renders Featured Tools (`isFeatured`), Popular Tools (`sortOrder`), Categories Grid (tapping jumps to `/explore?category=<slug>`), honest Recently Used empty state, loading/error/empty catalog states, and `RefreshIndicator`.
- **`ExploreScreen` (`lib/features/explore/presentation/explore_screen.dart`):**
  - Live category `ChoiceChip`s (`All` + backend categories), category grid when unfiltered, debounced search bar, live backend tool list, empty search + `Clear Filters`, error + `Retry`, and `RefreshIndicator`.
- **`FavoritesScreen` (`lib/features/favorites/presentation/favorites_screen.dart`):**
  - Removed all Phase 3 `DemoCatalogData` and `demo_favorites_controller.dart` fixtures; renders an honest empty placeholder explaining that `/api/v1/sync/favorites` integration arrives in Phase 8.
- **Removed Demo Fixtures:** Deleted `demo_catalog_data.dart`, `demo_favorites_controller.dart`, and `tool_detail_placeholder_screen.dart`.

---

## 4. Guest vs Authenticated Behavior

- Catalog endpoints (`/catalog/bootstrap`, `/catalog/categories`, `/catalog/tools`) are public; `AuthInterceptor` attaches no token for guests and attaches Bearer tokens cleanly for signed-in members.
- Catalog HTTP/network errors (`500`/`503`/timeout) surface safe `ApiException` retry UI and never log out an authenticated user.

---

## 5. Localization Updates (`en`, `bn`, `hi`)

Added 14 synchronized Phase 6 keys (`welcomeUserGreeting` with `{name}`, `featuredTools`, `hybridMode`, `loadMore`, `noResultsTitle`, `noToolsAvailableTitle`, `noToolsAvailableSubtitle`, `catalogLoadErrorTitle`, `toolDetailsTitle`, `minAppVersionLabel`, `executionModeLabel`, `featuredTagLabel`, `clientSearchNotice`, `favoritesSyncDeferredNotice`) to `app_en.arb`, `app_bn.arb`, and `app_hi.arb` with 100% parity verified in `localization_test.dart`.

---

## 6. Verification & Test Results

- `dart run build_runner build --delete-conflicting-outputs`: **PASS**
- `dart format .`: **PASS** (`106 files`)
- `flutter analyze`: **PASS** (`No issues found!`)
- `flutter test -r expanded`: **PASS** (**74/74 tests passed**) across:
  - `test/features/catalog/catalog_repository_and_controllers_test.dart`: bootstrap parsing, category counts, error + retry, auth isolation on catalog 500 error, 400ms search debounce, category query + deduplication, out-of-order response cancellation/ignoring, `toolDetailProvider` data/null/error.
  - `test/features/catalog/catalog_screens_test.dart`: Home loading/data/greeting/error/retry/empty states, Explore category chip + debounced search + empty results, ToolDetail loading/data/metadata/not-found/error/retry, Bengali/Hindi localization & dark theme rendering.
  - All Phase 2, 3, 4, and 5 test suites updated without demo fixtures and passing.
- **Live Backend Integration Status:** **NOT TESTED** — local FastAPI + PostgreSQL server was not running on `http://127.0.0.1:8000` during verification.

---

## 7. Known Limitations & Remaining Backend Gaps

- Backend does not yet support server-side text search (`q`), pagination (`limit`/`offset`), `GET /catalog/tools/{slug}`, tool popularity counters, or `created_at` timestamps on `ToolOut`.
- Utility execution (`/tools/:slug` interactive engines for PDF, Image, QR, Smart Tools) and synced Favorites (`/api/v1/sync/favorites`) remain scoped for Phases 7–8.
- Bundled local `.ttf` fonts are still pending pre-release asset packaging.
