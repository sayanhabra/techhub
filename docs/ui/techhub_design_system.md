# TechHub+ Design System

> **Phase UI.2 — Design System Foundation**
> Applies to `D:\TechHub\flutter_app`. Extends the existing `lib/core/theme/`, `lib/core/constants/`, and `lib/core/widgets/` architecture without creating a parallel design system.

---

## 1. Architecture Overview

| Layer | Directory / Barrel | Purpose |
| --- | --- | --- |
| Colors & Palette Extension | `lib/core/theme/app_colors.dart` | `AppColors`, `TechHubPalette` (`ThemeExtension`), `context.techHubColors` |
| Module Accents | `lib/core/theme/app_module_colors.dart` | `AppModule`, `AppModuleAccent`, `AppModuleColors` |
| Gradients | `lib/core/theme/app_gradients.dart` | `AppGradients` for hero banners and feature surfaces |
| Shadows | `lib/core/theme/app_shadows.dart` | `AppShadows` (theme-aware elevation helpers) |
| Typography | `lib/core/theme/app_typography.dart` | `AppTypography` (locale-aware `Inter` / `Noto Sans Bengali` / `Noto Sans Devanagari`) |
| Material 3 Themes | `lib/core/theme/app_theme.dart` | `AppTheme.light(Locale)` and `AppTheme.dark(Locale)` |
| Spacing | `lib/core/constants/app_spacing.dart` | `AppSpacing` grid & layout tokens |
| Radii | `lib/core/constants/app_radii.dart` | `AppRadii` corner radius tokens |
| Motion | `lib/core/constants/app_durations.dart` | `AppDurations` durations, curves, reduced-motion helper |
| Shared Widgets | `lib/core/widgets/widgets.dart` | Reusable UI primitives including Phase UI.2 components |

---

## 2. Color Tokens (`AppColors` & `TechHubPalette`)

### Brand Colors
| Token | Hex | Usage |
| --- | --- | --- |
| `AppColors.primary` | `#243B80` | Primary brand color (light `colorScheme.primary`) |
| `AppColors.primaryLight` | `#4263EB` | Interactive highlights, dark `colorScheme.primary` |
| `AppColors.primaryDark` | `#172554` | Deep brand tone |
| `AppColors.secondary` | `#14B8A6` | Secondary brand teal |
| `AppColors.accent` | `#F59E0B` | Premium / amber highlight |

### Semantic Colors
| Role | Light Token | Hex | Dark Token | Hex |
| --- | --- | --- | --- | --- |
| Success | `AppColors.success` | `#16A34A` | `AppColors.successDark` | `#4ADE80` |
| Warning | `AppColors.warningLight` | `#D97706` | `AppColors.warningDark` | `#FBBF24` |
| Error | `AppColors.error` | `#DC2626` | `AppColors.errorDark` | `#F87171` |
| Info | `AppColors.info` | `#0284C7` | `AppColors.infoDark` | `#38BDF8` |

> `AppColors.warning` (`#F59E0B`) is preserved for backward compatibility.

### Surface, Text, Border & Overlay Tokens
| Role | Light | Dark |
| --- | --- | --- |
| Background | `#F5F7FC` (`lightBackground`) | `#101522` (`darkBackground`) |
| Surface | `#FFFFFF` (`lightSurface`) | `#1A2233` (`darkSurface`) |
| Elevated Surface | `#FFFFFF` (`lightElevatedSurface`) | `#202A3E` (`darkElevatedSurface`) |
| Surface Variant | `#EEF2FA` (`lightSurfaceVariant`) | `#232D42` (`darkSurfaceVariant`) |
| Text Primary | `#0F172A` (`lightTextPrimary`) | `#F8FAFC` (`darkTextPrimary`) |
| Text Secondary | `#475569` (`lightTextSecondary`) | `#CBD5E1` (`darkTextSecondary`) |
| Text Muted | `#64748B` (`lightTextMuted`) | `#94A3B8` (`darkTextMuted`) |
| Border | `#DCE3F0` (`lightBorder`) | `#2D3952` (`darkBorder`) |
| Border Strong | `#B8C4DB` (`lightBorderStrong`) | `#425270` (`darkBorderStrong`) |
| Disabled | `#94A3B8` (`lightDisabled`) | `#64748B` (`darkDisabled`) |
| Overlay | `#140F172A` (`lightOverlay`) | `#3D000000` (`darkOverlay`) |

### `TechHubPalette` Extension
Access theme-aware semantic tokens anywhere via `context.techHubColors`:
- Existing required fields (preserved): `primaryLight`, `primaryDark`, `accent`, `success`, `warning`, `surfaceVariant`, `border`, `textSecondary`.
- Added optional fields (with `TechHubPalette.light` defaults for backward compatibility): `info`, `textMuted`, `elevatedSurface`, `borderStrong`, `disabled`, `overlay`.
- Implements `copyWith` and `lerp` for smooth theme transitions.

---

## 3. Module Accents (`AppModuleColors`)

Use `AppModuleColors.of(AppModule.<name>)` to retrieve an `AppModuleAccent` (`primary`, `secondary`, `gradient`, `foregroundOnGradient`), plus theme-aware helpers:
- `softBackground(brightness)` — 12% alpha (light) / 22% alpha (dark)
- `iconBackground(brightness)` — 14% alpha (light) / 24% alpha (dark)
- `border(brightness)` — 22% alpha (light) / 36% alpha (dark)

| `AppModule` | Primary | Secondary | Gradient |
| --- | --- | --- | --- |
| `utilities` | `#243B80` | `#4263EB` | `AppGradients.brandPrimary` |
| `documentLab` | `#1D4ED8` | `#4338CA` | `AppGradients.documentLab` |
| `writingLab` | `#7C3AED` | `#DB2777` | `AppGradients.writingLab` |
| `visionStudio` | `#0F766E` | `#2563EB` | `AppGradients.visionStudio` |
| `productivityLab` | `#6D28D9` | `#4F46E5` | `AppGradients.productivityLab` |
| `dailyVibe` | `#EA580C` | `#F43F5E` | `AppGradients.dailyVibe` |

---

## 4. Gradients (`AppGradients`) & Shadows (`AppShadows`)

### Gradients
All gradients run `Alignment.topLeft` → `Alignment.bottomRight`:
- `AppGradients.brandPrimary`: `#243B80` → `#4263EB`
- `AppGradients.documentLab`: `#1D4ED8` → `#4338CA`
- `AppGradients.writingLab`: `#7C3AED` → `#DB2777`
- `AppGradients.visionStudio`: `#0F766E` → `#2563EB`
- `AppGradients.productivityLab`: `#6D28D9` → `#4F46E5`
- `AppGradients.dailyVibe`: `#EA580C` → `#F43F5E`

### Shadows (Light vs Dark)
Dark mode intentionally minimizes drop shadows in favor of layered surfaces (`darkBackground` → `darkSurface` → `darkElevatedSurface`) and hairline borders (`darkBorder`).

| Helper | Light Mode | Dark Mode |
| --- | --- | --- |
| `AppShadows.none` | `[]` | `[]` |
| `AppShadows.card(brightness)` | 5% `#0F172A`, blur 12, offset `(0, 4)` | `none` |
| `AppShadows.cardHover(brightness)` | 8% `#0F172A`, blur 18, offset `(0, 6)` | `none` |
| `AppShadows.floating(brightness)` | 10% `#0F172A`, blur 16, offset `(0, 6)` | 20% `#000000`, blur 12, offset `(0, 4)` |
| `AppShadows.dialog(brightness)` | 12% `#0F172A`, blur 24, offset `(0, 12)` | 30% `#000000`, blur 24, offset `(0, 12)` |
| `AppShadows.heroGlow(accent, brightness)` | 22% `accent`, blur 20, offset `(0, 10)` | 16% `accent`, blur 20, offset `(0, 10)` |

---

## 5. Spacing, Radii & Motion Tokens

### `AppSpacing`
- Scale: `xxs = 4`, `xs = 8`, `sm = 12`, `md = 16`, `lg = 20`, `xl = 24`, `xxl = 32`, `xxxl = 40`, `xxxxl = 48`.
- Layout helpers: `screenHorizontal = 16`, `cardPadding = 16`, `sectionGap = 24`, `minTouchTarget = 48`.

### `AppRadii`
- Raw values: `xs = 6`, `sm = 10`, `md = 12`, `lg = 16`, `xl = 20`, `xxl = 24`, `pill = 999`.
- `BorderRadius` presets: `button` (`md`), `input` (`md`), `card` (`lg`), `largeCard` (`xl`), `hero` (`xxl`), `sheet` (top `xxl`), `chip` (`pill`).

### `AppDurations`
- Durations: `instant = 100ms`, `fast = 150ms`, `normal = 220ms`, `medium = 300ms`, `slow = 450ms`.
- Curves: `easeOut = Curves.easeOutCubic`, `easeInOut = Curves.easeInOutCubic`.
- Reduced motion: always resolve animation durations with `AppDurations.resolve(context, duration)`, which returns `Duration.zero` when `MediaQuery.disableAnimationsOf(context)` is `true`.

---

## 6. Typography & Font Status

`AppTypography.buildTextTheme` selects the font family by locale:
- `en` (default): **Inter**
- `bn`: **Noto Sans Bengali**
- `hi`: **Noto Sans Devanagari**

| Style | Size | Weight | Height | Letter Spacing |
| --- | --- | --- | --- | --- |
| `displaySmall` | 32 | w700 | 1.2 | -0.5 |
| `headlineSmall` | 24 | w700 | 1.25 | -0.25 |
| `titleLarge` | 20 | w600 | 1.3 | — |
| `titleMedium` | 16 | w600 | 1.35 | — |
| `bodyLarge` | 16 | w400 | 1.5 | — |
| `bodyMedium` | 14 | w400 | 1.45 | — |
| `bodySmall` | 12 | w500 | 1.35 | — |
| `labelSmall` | 11 | w600 | 1.3 | 0.2 |
| `labelLarge` | 15 | w600 | 1.2 | 0.1 |

> **Current Font Status:** Fonts are currently loaded at runtime via the `google_fonts` package. `assets/fonts/` is empty — bundled offline `.ttf`/`.otf` fonts are **not** included yet. Keep this separate from Indic PDF font shaping concerns.

---

## 7. Material 3 Theme (`AppTheme`)

Both `AppTheme.light(locale)` and `AppTheme.dark(locale)` configure:
- `ColorScheme`, `scaffoldBackgroundColor`, `textTheme`, and `TechHubPalette` extension.
- Existing themes: `appBarTheme`, `cardTheme`, `filledButtonTheme`, `outlinedButtonTheme`, `textButtonTheme`, `inputDecorationTheme`, `navigationBarTheme`, `chipTheme`, `dividerTheme`, `snackBarTheme`.
- Added in Phase UI.2:
  - `elevatedButtonTheme` (48dp min height, `AppRadii.button`, zero elevation)
  - `bottomSheetTheme` (`palette.elevatedSurface`, `AppRadii.sheet`, `showDragHandle: true`, transparent `surfaceTintColor`)
  - `dialogTheme` (`palette.elevatedSurface`, `AppRadii.largeCard`, transparent `surfaceTintColor`)
  - `progressIndicatorTheme` (`colorScheme.primary`, `palette.surfaceVariant` track)
  - `iconTheme` (`primaryText`)

---

## 8. Shared Components (`lib/core/widgets/widgets.dart`)

### Existing Components (Preserved)
`TechHubCard`, `TechHubCategoryCard`, `TechHubEmptyState`, `TechHubFeaturedBanner`, `TechHubLoadingIndicator`, `TechHubPrimaryButton`, `TechHubSearchBar`, `TechHubSecondaryButton`, `TechHubSectionHeader`, `TechHubTextField`, `TechHubToolCard`.

### New Phase UI.2 Components

#### `TechHubBadge`
Compact, theme-aware status/category/premium badge with `TechHubBadgeVariant` (`neutral`, `success`, `warning`, `error`, `info`, `premium`, `module`).
```dart
const TechHubBadge(
  label: 'AI',
  variant: TechHubBadgeVariant.module,
  module: AppModule.documentLab,
)
```

#### `TechHubModuleCard`
Flexible-height (`mainAxisSize: MainAxisSize.min`) module card with semantic `button: true` wrapper, 48dp minimum touch target, `AppModuleColors` icon container, optional `svgIcon` (`TechHubIcon`) or `icon` (`IconData`), and optional trailing `badge`.
```dart
TechHubModuleCard(
  title: 'AI Document Lab',
  subtitle: 'Summarize, chat & extract',
  module: AppModule.documentLab,
  icon: Icons.description_rounded,
  badge: const TechHubBadge(label: 'Beta', variant: TechHubBadgeVariant.info),
  onTap: () => context.push('/document-lab'),
)
```

#### `TechHubHeroCard`
Gradient hero surface backed by `AppGradients` and `AppShadows.heroGlow`, with optional `leading`, `badge`, `subtitle`, and `action`.
```dart
TechHubHeroCard(
  title: 'AI Vision Studio',
  subtitle: 'Analyze, extract text and enhance images.',
  gradient: AppGradients.visionStudio,
  badge: const TechHubBadge(label: 'New', variant: TechHubBadgeVariant.neutral),
  action: FilledButton(
    onPressed: () {},
    child: const Text('Get Started'),
  ),
)
```

#### `TechHubSkeleton`
Zero-dependency pulsing placeholder using `TechHubPalette.surfaceVariant` and `AppDurations.resolve(context, AppDurations.slow)` so reduced-motion users see a static placeholder instead of continuous animation.
```dart
const TechHubSkeleton(
  height: 18,
  width: 180,
  borderRadius: AppRadii.card,
)
```

---

## 9. Accessibility & Localization Guidelines

- **Touch targets:** Interactive controls use `AppSpacing.minTouchTarget` (48dp) as minimum height.
- **Reduced motion:** Use `AppDurations.resolve(context, ...)` for every custom animation.
- **Overflow safety:** Prefer flexible heights (`mainAxisSize: MainAxisSize.min`, `Flexible`, `maxLines` + `TextOverflow.ellipsis`) rather than tight fixed heights — especially critical for Bengali (`bn`) and Hindi (`hi`) text metrics and larger system text scales.
- **Contrast note:** Semantic and dark-mode colors were tuned for visual hierarchy, **but runtime WCAG AA contrast ratios have not yet been audited with an automated checker or on physical devices.** Verify contrast during Phase UI.3+ screen implementations.
- **Localization:** Never hardcode user-visible strings inside shared components; pass localized strings from ARB-backed `AppLocalizations` in feature screens.

---

## 10. Migration Strategy (Phase UI.3+)

1. Adopt `context.techHubColors` instead of raw hex values or `Theme.of(context).brightness == Brightness.dark` ternaries for semantic colors, muted text, borders, and elevated surfaces.
2. Replace duplicated module gradients/accents in feature dashboards with `AppModuleColors.of(...)` and `AppGradients.*`.
3. Replace ad-hoc `BoxShadow` lists with `AppShadows.*(brightness)`.
4. Adopt `TechHubBadge`, `TechHubModuleCard`, `TechHubHeroCard`, and `TechHubSkeleton` incrementally as each screen is redesigned in Phase UI.3+.
5. Keep existing `TechHubCard`, `TechHubCategoryCard`, and button APIs intact until all callers are migrated.
