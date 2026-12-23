# TechHub+ Icon & Brand System

Everything is generated from one geometric grammar: 24 px grid, 1.75 px stroke, round caps/joins, soft duotone fill for "selected" state.

## 1. Brand concepts
| | Concept | Idea | Small-size result |
|---|---|---|---|
| A | **Premium Geometric** | Isometric tool-cube (three facets) + amber plus + teal "connected" nodes | Strong silhouette, works at 16 px |
| B | Modern Gradient | Blue-to-teal squircle, white T, amber plus | Clear, but generic gradient-app look |
| C | Minimal Digital Toolkit | Four tool tiles linked around a hub | Reads as a generic app grid below 32 px |

**Recommendation: Concept A.** It is an abstract container (not a hardware toolbox) = "a box of tools", the plus is the "+" in the name, and the nodes say "connected". The three flat facets stay recognisable at 16 px, it has no letterforms (works across languages), and the silhouette converts cleanly to a monochrome notification / themed-icon mark. It is also the most ownable shape of the three. Finals: `assets/branding/logo/`. Overview: `docs/contact_sheets/logo_concepts.png`.

## 2. Folder map (matches the requested structure)
```
assets/
  branding/concepts|logo|favicon     app_icon/android/res/...  playstore_icon_512.png
  icons/<group>/NAME.svg  NAME_filled.svg  NAME_disabled.svg   (currentColor, tint at runtime)
  icons/<group>/png/{light,dark}/{24,32,48}/NAME[_filled|_disabled].png
  illustrations/categories/<group>/NAME.svg   + png/NAME_{128,192,256}.png
  illustrations/premium/  illustrations/features/ (512)
  splash/   icon_manifest.json   icon_manifest.csv
lib/techhub_icons/app_icons.dart  techhub_icon.dart
docs/QC_REPORT.md  docs/contact_sheets/*.png
```
Groups: navigation, pdf, image, qr, calculators, productivity, ai, recovery, media, offers, actions, account (104 icons x outline/filled/disabled).

## 3. Flutter integration
pubspec.yaml (SVG folders only; the `png/` subfolders are intentionally not bundled):
```yaml
dependencies:
  flutter_svg: ^2.0.10
flutter:
  assets:
    - assets/branding/logo/
    - assets/icons/navigation/
    - assets/icons/pdf/
    - assets/icons/image/
    - assets/icons/qr/
    - assets/icons/calculators/
    - assets/icons/productivity/
    - assets/icons/ai/
    - assets/icons/recovery/
    - assets/icons/media/
    - assets/icons/offers/
    - assets/icons/actions/
    - assets/icons/account/
    - assets/illustrations/categories/pdf/
    - assets/illustrations/categories/image/
    - assets/illustrations/categories/qr/
    - assets/illustrations/categories/calculators/
    - assets/illustrations/categories/productivity/
    - assets/illustrations/categories/ai/
    - assets/illustrations/categories/recovery/
    - assets/illustrations/categories/media/
    - assets/illustrations/categories/offers/
    - assets/illustrations/premium/
    - assets/illustrations/features/
```
Copy `lib/techhub_icons/` into your project, then:
```dart
NavigationDestination(
  icon: const TechHubIcon(AppIcons.home),
  selectedIcon: TechHubIcon(AppIcons.homeFilled, color: Theme.of(context).colorScheme.primary),
  label: 'Home',
);
TechHubIcon(AppIcons.pdfMerge, size: 24, color: cs.onSurface);
TechHubIcon(AppIcons.lockDisabled);           // pre-faded 38 % variant
TechHubIllustration(AppIllustrations.pdfTools, size: 64);   // never tint illustrations
```
Suggested icon colours: light `#243B80` (selected `#4263EB`), dark `#D6DEFF` (selected `#8DA2FF`).

## 4. Android
- Copy `assets/app_icon/android/res/*` into `android/app/src/main/res/` (legacy, round, adaptive fg/bg, themed monochrome, notification `ic_stat_techhub`).
- AndroidManifest: `android:icon="@mipmap/ic_launcher"` `android:roundIcon="@mipmap/ic_launcher_round"`; for FCM add
  `<meta-data android:name="com.google.firebase.messaging.default_notification_icon" android:resource="@drawable/ic_stat_techhub"/>` and colour `@color/techhub_notification_accent`.
- Alternative: `assets/app_icon/flutter_launcher_icons.yaml`. Splash: `assets/splash/flutter_native_splash.yaml`. Play Store icon: `playstore_icon_512.png`.
- Adaptive foreground keeps the mark inside the 66 dp safe circle (verified, see QC report).

## 5. Notes
- `google_signin` is a neutral placeholder; use Google's official sign-in button/asset (branding guidelines) in production. `media/downloads` reuses `navigation/downloads` (alias in manifest, no duplicate).
- The wordmark is converted to outlines (DejaVu Sans Bold) so it renders identically everywhere. For a final brand font, re-outline the text in a design tool.
- Icons are original geometry; no third-party brand logos or emoji are used.
