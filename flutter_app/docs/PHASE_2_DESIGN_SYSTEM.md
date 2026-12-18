# TechHub+ Flutter — Phase 2: Project Initialization and Design System

**Status:** Verified (`flutter analyze`: 0 issues; `flutter test`: 19/19 passed)  
**Environment:** Flutter `3.44.0` (stable), Dart `3.12.0` (`windows_x64`), Android SDK `37.0.0`  
**Project Identity:** `techhub_app` | Organization `com.techhub` | Android Application ID `com.techhub.techhub_app`

---

## 1. Color Tokens

Defined centrally in [lib/core/theme/app_colors.dart](../lib/core/theme/app_colors.dart) via `AppColors` and exposed through the `TechHubPalette` `ThemeExtension` (`context.techHubColors`).

### Brand & Semantic Palette
| Token | Hex | Role |
|---|---|---|
| `AppColors.primary` | `#243B80` | Light mode primary brand color |
| `AppColors.primaryLight` | `#4263EB` | Primary highlight & dark mode primary |
| `AppColors.primaryDark` | `#172554` | Deep brand container / emphasis |
| `AppColors.secondary` | `#14B8A6` | Secondary teal accent |
| `AppColors.accent` | `#F59E0B` | Amber highlight / tertiary accent |
| `AppColors.success` | `#16A34A` | Success state |
| `AppColors.warning` | `#F59E0B` | Warning state |
| `AppColors.error` | `#DC2626` | Error state (light mode; `#F87171` in dark `ColorScheme.error`) |

### Surface, Border & Text Tokens
| Token | Light Mode | Dark Mode |
|---|---|---|
| Scaffold Background | `#F5F7FC` (`lightBackground`) | `#101522` (`darkBackground`) |
| Card / Surface | `#FFFFFF` (`lightSurface`) | `#1A2233` (`darkSurface`) |
| Surface Variant | `#EEF2FA` (`lightSurfaceVariant`) | `#232D42` (`darkSurfaceVariant`) |
| Primary Text | `#0F172A` (`lightTextPrimary`) | `#F8FAFC` (`darkTextPrimary`) |
| Secondary Text | `#475569` (`lightTextSecondary`) | `#CBD5E1` (`darkTextSecondary`) |
| Border / Outline | `#DCE3F0` (`lightBorder`) | `#2D3952` (`darkBorder`) |

---

## 2. Typography

Defined in [lib/core/theme/app_typography.dart](../lib/core/theme/app_typography.dart) (`AppTypography.buildTextTheme`):

- **English / Default (`en`):** `GoogleFonts.interTextTheme` (`Inter`)
- **Bengali (`bn`):** `GoogleFonts.notoSansBengaliTextTheme` (`Noto Sans Bengali`)
- **Hindi (`hi`):** `GoogleFonts.notoSansDevanagariTextTheme` (`Noto Sans Devanagari`)

> **Offline Font Limitation (`google_fonts`):** Currently typography uses `google_fonts` runtime font fetching rather than bundled `.ttf` assets. When offline before fonts are cached (or in tests with `GoogleFonts.config.allowRuntimeFetching = false`), `google_fonts` falls back to platform system fonts (such as Roboto / Noto system fallbacks on Android). Before production release, bundling Inter, Noto Sans Bengali, and Noto Sans Devanagari font files under `assets/fonts/` (and declaring them in `pubspec.yaml`) is recommended for deterministic offline rendering of headings, body text, buttons, numerals, and mixed English/Hindi/Bengali strings.

| Role | Flutter TextStyle | Size | Weight | Line Height | Letter Spacing |
|---|---|---|---|---|---|
| Display | `displaySmall` | `32` | `w700` | `1.20` | `-0.5` |
| Heading 1 | `headlineSmall` | `24` | `w700` | `1.25` | `-0.25` |
| Heading 2 | `titleLarge` | `20` | `w600` | `1.30` | — |
| Section Title | `titleMedium` | `16` | `w600` | `1.35` | — |
| Body Primary | `bodyLarge` | `16` | `w400` | `1.50` | — |
| Body Secondary | `bodyMedium` | `14` | `w400` | `1.45` | — |
| Caption | `bodySmall` | `12` | `w500` | `1.35` | — |
| Overline / Small Label | `labelSmall` | `11` | `w600` | `1.30` | `0.2` |
| Button | `labelLarge` | `15` | `w600` | `1.20` | `0.1` |

---

## 3. Spacing, Radii & Animation Tokens

- **Spacing (`lib/core/constants/app_spacing.dart`):** `xxs = 4`, `xs = 8`, `sm = 12`, `md = 16`, `lg = 20`, `xl = 24`, `xxl = 32`, `xxxl = 40`, plus `screenHorizontal = 16`, `cardPadding = 16`, `sectionGap = 24`, `minTouchTarget = 48`.
- **Radii (`lib/core/constants/app_radii.dart`):** `xs = 6`, `sm = 10`, `md = 12`, `lg = 16`, `xl = 20`, `xxl = 24`, `pill = 999`; semantic presets `button` (`12`), `input` (`12`), `card` (`16`), `sheet` (top `24`), `chip` (`999`).
- **Durations (`lib/core/constants/app_durations.dart`):** `fast = 150ms`, `normal = 220ms`, `medium = 300ms`, `slow = 450ms`. `AppDurations.resolve(context, duration)` returns `Duration.zero` whenever `MediaQuery.disableAnimationsOf(context)` is `true`.

---

## 4. Theme Architecture

- **ThemeData Builder (`lib/core/theme/app_theme.dart`):**
  - `AppTheme.light(Locale locale)` and `AppTheme.dark(Locale locale)` build Material 3 `ThemeData` instances with `ColorScheme`, `AppTypography`, `TechHubPalette` extension, and unified themes for `AppBarTheme`, `CardThemeData`, `FilledButtonThemeData`, `OutlinedButtonThemeData`, `TextButtonThemeData`, `InputDecorationTheme`, `NavigationBarThemeData`, `ChipThemeData`, `DividerThemeData`, and `SnackBarThemeData`.
- **Persistence & State (`lib/core/theme/theme_controller.dart`, `lib/core/providers/shared_preferences_provider.dart`):**
  - `sharedPreferencesProvider` (`@Riverpod(keepAlive: true)`) is initialized in `main()` and overridden at `ProviderScope`.
  - `ThemeController` (`@Riverpod(keepAlive: true)`) defaults to `ThemeMode.system`, restores saved `'light'` / `'dark'` / `'system'` values under key `techhub_theme_mode`, and persists changes asynchronously via `SharedPreferences`.
  - `TechHubApp` (`lib/app.dart`) watches `themeControllerProvider` and `localeControllerProvider` and applies reduced-motion-aware `themeAnimationDuration`.

---

## 5. Localization

- **Configuration (`l10n.yaml`):**
  - `arb-dir: lib/l10n`
  - `template-arb-file: app_en.arb`
  - `output-localization-file: app_localizations.dart`
  - `output-dir: lib/l10n/generated`
  - `nullable-getter: false`
- **ARB Files:** `lib/l10n/app_en.arb`, `lib/l10n/app_bn.arb`, and `lib/l10n/app_hi.arb` provide synchronized strings (34 translation keys each) for app identity, navigation tabs, settings, theme modes, states, and design system preview controls. Technical terms such as `TechHub+` and `PDF` are preserved where appropriate in Hindi and Bengali translations.
- **Generated Output:** `lib/l10n/generated/app_localizations.dart`, `app_localizations_en.dart`, `app_localizations_bn.dart`, `app_localizations_hi.dart`.
- **State (`lib/core/localization/locale_controller.dart`):** `LocaleController` supports `en`, `bn`, and `hi`, persists the selected language code under key `techhub_locale_code`, defaults to `Locale('en')` when unset or invalid, and ignores unsupported locales.

---

## 6. Shared Widgets

Exported via [lib/core/widgets/widgets.dart](../lib/core/widgets/widgets.dart):

1. **`TechHubPrimaryButton`** (`techhub_primary_button.dart`) — Filled CTA button (`48dp` min height), optional icon, loading indicator (`isLoading` disables taps), optional `isExpanded`, and subtle pointer press scale (`0.98` via `AppDurations.resolve`).
2. **`TechHubSecondaryButton`** (`techhub_secondary_button.dart`) — Outlined action button (`48dp` min height), optional icon, optional `isExpanded`, and press scale feedback.
3. **`TechHubCard`** (`techhub_card.dart`) — Bordered rounded surface (`AppRadii.card`) with `AnimatedContainer` theme transition, optional `onTap` `InkWell`, customizable padding/colors, and optional `Semantics(container: true, label: ...)`.
4. **`TechHubTextField`** (`techhub_text_field.dart`) — Labelled `TextFormField` inheriting the global `InputDecorationTheme` with hint, helper, error, prefix/suffix icons, and validation hooks.
5. **`TechHubSectionHeader`** (`techhub_section_header.dart`) — Section title with optional subtitle and trailing `TextButton` action.
6. **`TechHubEmptyState`** (`techhub_empty_state.dart`) — Centered empty/error message block with circular icon badge, title, subtitle, and optional `TechHubSecondaryButton` retry action.
7. **`TechHubLoadingIndicator`** (`techhub_loading_indicator.dart`) — Accessible `CircularProgressIndicator` with `Semantics` label and optional visible caption.

### Design System Preview Screen
- `lib/features/design_preview/design_system_preview_screen.dart` (`DesignSystemPreviewScreen`) previews the brand header, `SegmentedButton` theme switcher (Light/Dark/System), `SegmentedButton` native-script language switcher (`English`, `বাংলা`, `हिन्दी`), palette swatches, typography scale, primary/secondary buttons (with simulated loading state), text field, cards, empty state, and loading indicator.

---

## 7. Dependencies (`pubspec.yaml` & `pubspec.lock`)

### Runtime Dependencies
| Package | `pubspec.yaml` | Resolved (`pubspec.lock`) |
|---|---|---|
| `flutter` | `sdk: flutter` | Flutter `3.44.0` |
| `flutter_localizations` | `sdk: flutter` | SDK (`0.0.0`) |
| `intl` | `any` | `0.20.2` |
| `flutter_riverpod` | `^3.5.0` | `3.5.0` |
| `riverpod_annotation` | `^4.0.8` | `4.0.8` |
| `shared_preferences` | `^2.5.6` | `2.5.6` |
| `google_fonts` | `^8.2.1` | `8.2.1` |
| `cupertino_icons` | `^1.0.8` | `1.0.8` |

### Dev Dependencies
| Package | `pubspec.yaml` | Resolved (`pubspec.lock`) |
|---|---|---|
| `flutter_test` | `sdk: flutter` | SDK |
| `flutter_lints` | `^6.0.0` | `6.0.0` |
| `riverpod_generator` | `^4.0.10` | `4.0.10` |
| `build_runner` | `^2.15.1` | `2.15.1` |

*(No Phase 3+ dependencies such as `go_router`, `dio`, `retrofit`, or `hive` were added in Phase 2.)*

---

## 8. Verification & Test Results

Commands executed after the final code/test edit:

- **`flutter gen-l10n`**: Exited `0`; generated `lib/l10n/generated/app_localizations*.dart` (`en`, `bn`, `hi`).
- **`dart run build_runner build --delete-conflicting-outputs`**: Exited `0`; generated 3 `.g.dart` Riverpod files (`6 outputs` including combining builder outputs).
- **`flutter analyze`**: `No issues found! (ran in 5.2s)` (Exit `0`).
- **`flutter test -r expanded`**: **19/19 tests passed** (`00:11 +19: All tests passed!`, Exit `0`):
  - `test/theme_controller_test.dart`: Default `ThemeMode.system`, restore Light/Dark across cold container restarts, fallback for invalid stored values, `ThemeMode` persistence, `LocaleController` default/persistence/restore for `en`/`bn`/`hi`, invalid-value fallback, and unsupported-locale guard.
  - `test/localization_test.dart`: Generated `en`/`bn`/`hi` locale check, 100% ARB key parity & non-empty Hindi values, `AppTypography` / `AppTheme` selection of `Inter` (`en`), `NotoSansBengali` (`bn`), and `NotoSansDevanagari` (`hi`), and live `en` -> `bn` -> `hi` + dark theme switching in `TechHubApp`.
  - `test/shared_widgets_test.dart`: `TechHubPrimaryButton` (tap + loading state), `TechHubSecondaryButton`, `TechHubCard` (tap + semantics), `TechHubTextField`, `TechHubSectionHeader` + `TechHubEmptyState`, `TechHubLoadingIndicator`, `AppDurations.resolve` reduced-motion behavior, and `DesignSystemPreviewScreen` theme & `English` / `বাংলা` / `हिन्दी` switching.
  - `test/widget_test.dart`: `TechHubApp` bootstrap smoke test.

*(Note: Widget tests set `GoogleFonts.config.allowRuntimeFetching = false` because Flutter tests block live HTTP requests. No emulator/device screenshot capture was run during Phase 2.)*
