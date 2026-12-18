# TechHub+ Flutter — Phase 3: Core App Shell and Navigation

**Status:** Verified (`flutter analyze`: 0 issues; `flutter test`: 28/28 passed)  
**Dependency Added:** `go_router` (`18.2.1` resolved in `pubspec.lock`)

---

## 1. Startup & Bootstrap Flow

Defined in [lib/main.dart](../lib/main.dart), [lib/app.dart](../lib/app.dart), [lib/core/bootstrap/app_bootstrap.dart](../lib/core/bootstrap/app_bootstrap.dart), and [lib/features/splash/splash_screen.dart](../lib/features/splash/splash_screen.dart):

1. `main()` calls `WidgetsFlutterBinding.ensureInitialized()` and mounts `TechHubBootstrapApp`.
2. `TechHubBootstrapApp` runs `SharedPreferences.getInstance()` (or an injected `loader` in tests) without artificial `Future.delayed` sleeps.
3. While initializing, `SplashScreen` displays the TechHub+ badge and localized loading text (`Preparing your toolkit...`).
4. If initialization throws, `BootstrapErrorScreen` offers a non-crashing `Retry` flow.
5. Once `SharedPreferences` resolves, the root `ProviderScope` overrides `sharedPreferencesProvider` and mounts `TechHubApp`, restoring `ThemeController` and `LocaleController` synchronously on the first frame.

---

## 2. Route & Navigation Architecture

Centralized in [lib/core/routing/app_routes.dart](../lib/core/routing/app_routes.dart) and [lib/core/routing/app_router.dart](../lib/core/routing/app_router.dart):

- `appRouterProvider` keeps a single `GoRouter` instance alive across `ThemeMode` and `Locale` rebuilds.
- `/` redirects to `/home`.
- `StatefulShellRoute.indexedStack` preserves navigation and widget state across the 4 primary branches rendered inside [TechHubBottomNavShell](../lib/core/widgets/techhub_bottom_nav_shell.dart):

| Branch | Path | Name | Screen |
|---|---|---|---|
| `0` | `/home` | `home` | `HomeScreen` |
| `1` | `/explore` (`?category=&focus=`) | `explore` | `ExploreScreen` |
| `2` | `/favorites` | `favorites` | `FavoritesScreen` |
| `3` | `/profile` | `profile` | `ProfileScreen` |

### Sub-routes, Deep Links & Unknown Routes (Root Navigator)
| Path | Name | Screen |
|---|---|---|
| `/profile/settings` | `appSettings` | `AppSettingsScreen` |
| `/profile/privacy` | `privacyPolicy` | `LegalInfoScreen(privacy)` |
| `/profile/terms` | `termsAndConditions` | `LegalInfoScreen(terms)` |
| `/profile/about` | `aboutTechHub` | `AboutScreen` |
| `/tools/:slug` | `toolDetail` | `ToolDetailPlaceholderScreen` |
| `/design-system` | `designSystem` | `DesignSystemPreviewScreen` |
| Unknown (`errorBuilder`) | — | `NotFoundScreen` (with `Back to Home`) |

### Responsive Navigation Shell
- Viewport width `< 720dp`: Material 3 bottom `NavigationBar`.
- Viewport width `>= 720dp`: Side `NavigationRail` + `VerticalDivider`.

---

## 3. Screens & Presentation Data

- **`HomeScreen`** (`lib/features/home/presentation/home_screen.dart`): Brand header, notification feedback SnackBar (honestly states feature arrives in a future release), profile shortcut, greeting, read-only search bar linking to `/explore?focus=1`, featured banner, popular tools (`Hero` icon transitions + favorite toggle), 2/3-column responsive category grid, honest `Recently Used` empty state, and `TechHub+ Pro (Coming Soon)` dialog placeholder.
- **`ExploreScreen`** (`lib/features/explore/presentation/explore_screen.dart`): Preview catalog notice, live search input with clear button, horizontal category `ChoiceChip` filter + category grid, filtered results & empty search state (`Clear Filters`), popular tools, and recently added tools.
- **`FavoritesScreen`** (`lib/features/favorites/presentation/favorites_screen.dart`): Starts empty (`TechHubEmptyState` + `Browse Tools` CTA), displays an explicit preview-mode notice banner, and supports in-memory add/remove via `demoFavoritesProvider` (`lib/features/favorites/presentation/demo_favorites_controller.dart`).
- **`ProfileScreen` & Subpages** (`lib/features/profile/presentation/profile_screen.dart`, `profile_subpages.dart`): Guest header placeholder, Account & Sync placeholder dialog (no fake login), persisted Light/Dark/System theme selector, persisted `English` / `বাংলা` / `हिन्दी` selector, and navigation tiles for App Settings, Design System Preview, Privacy Policy, Terms & Conditions, and About TechHub+.
- **`DemoCatalogData`** (`lib/features/catalog/presentation/demo_catalog_data.dart`): Static Phase 3 presentation fixtures strictly separated from backend API repositories and local tool engines scheduled for Phases 6–7.

---

## 4. Phase 3 Reusable Components

Added under `lib/core/widgets/` and exported from [widgets.dart](../lib/core/widgets/widgets.dart):

- `TechHubBottomNavShell` (`techhub_bottom_nav_shell.dart`)
- `TechHubSearchBar` (`techhub_search_bar.dart`)
- `TechHubFeaturedBanner` (`techhub_featured_banner.dart`)
- `TechHubCategoryCard` (`techhub_category_card.dart`)
- `TechHubToolCard` (`techhub_tool_card.dart`)

---

## 5. Verification & Test Results

- **`flutter gen-l10n`**: Exit `0` (all Phase 2 + Phase 3 keys localized across `en`, `bn`, and `hi`).
- **`flutter analyze`**: `No issues found! (ran in 13.8s)` (Exit `0`).
- **`flutter test -r expanded`**: **28/28 tests passed** (`00:34 +28: All tests passed!`, Exit `0`):
  - `test/widget_test.dart`: `TechHubBootstrapApp` splash -> ready transition and initialization error retry recovery.
  - `test/app_shell_navigation_test.dart`: 4-tab `NavigationBar`, `NavigationRail` on `900x800` tablet, `320x568` small-phone zero-overflow check, Home sections & notification feedback, Explore live search / empty search / `StatefulShellRoute` tab-state preservation, Favorites empty state + add/remove toggle, Profile persisted theme/language switching & subpage back navigation, `/tools/merge-pdf` deep link, and unknown-route `NotFoundScreen` recovery.
  - `test/localization_test.dart`, `test/theme_controller_test.dart`, `test/shared_widgets_test.dart`: All Phase 2 + Hindi localization checks updated to router shell and passing.

*(Note: Because host `C:` drive had ~`0.07 GB` free space during test execution, `flutter test` ran with `TEMP`/`TMP` pointed to a temporary `.dart_tool/tmp` directory on `D:` that was cleaned up immediately afterward.)*
