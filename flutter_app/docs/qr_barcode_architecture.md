# TechHub+ QR & Barcode Suite — Architecture & Foundation (Phase 12.1)

## 1. Existing Repository Inspection

### Reusable Assets Preserved (Not Rewritten)
- `UpiQrExecutor` (`upi-qr-generator`) & `UpiQrWorkspace` — NPCI `upi://pay` payload builder and validator.
- `WifiQrExecutor` (`wifi-qr-generator`) & `WifiQrWorkspace` — ZXing `WIFI:` payload builder, escaping, and zero-credential logging.
- `QrCodeResultCard`, `QrRenderConfig`, and `QrStyleOptionsPanel` in `lib/features/tools/presentation/widgets/tool_common_widgets.dart`.
- `ImageExportService` (`imageExportServiceProvider`) — gallery saving (`gal`) and sharing (`share_plus`).
- `HistoryController` (`historyControllerProvider`) — Drift metadata-only tool execution logs.
- `sharedPreferencesProvider` — local JSON persistence for scan history without requiring a Drift schema migration.
- `CatalogVisualMapper` — already maps all 6 slugs under category `qr-barcode`:
  `qr-generator`, `qr-scanner`, `upi-qr-generator`, `wifi-qr-generator`, `barcode-generator`, `barcode-scanner`.

### Dependency Status (Zero New Packages Added)
- **`qr_flutter: ^4.1.0`** — direct dependency, ready for offline QR PNG rendering.
- **`barcode: 2.2.9`** — currently **transitive** via `pdf` in `pubspec.lock`. Pure-Dart validation runs without importing it; promote `barcode: ^2.2.9` to `pubspec.yaml` in the barcode generator phase to enable direct SVG/PNG barcode rendering.
- **`mobile_scanner`** (or camera decoder plugin) — **NOT installed**. Scanner service defaults honestly to `UnavailableQrBarcodeScannerService`.
- **`permission_handler`** — **NOT installed**. Needed when adding camera scanning permissions in a future phase.

---

## 2. Feature Structure

```text
lib/features/qr_barcode/
├── data/
│   ├── datasources/
│   │   └── qr_scan_history_datasource.dart
│   ├── repositories/
│   │   └── qr_barcode_repository_impl.dart
│   └── services/
│       ├── barcode_generator_service.dart
│       ├── barcode_validator_service.dart
│       ├── qr_barcode_scanner_service.dart
│       ├── qr_content_encoder_service.dart
│       ├── qr_export_service.dart
│       ├── qr_generator_service.dart
│       └── qr_payload_classifier.dart
├── domain/
│   ├── entities/
│   │   ├── barcode_content_entity.dart
│   │   ├── qr_content_entity.dart
│   │   ├── qr_customization_entity.dart
│   │   └── scan_result_entity.dart
│   ├── enums/
│   │   ├── barcode_format.dart
│   │   ├── qr_barcode_error_code.dart
│   │   ├── qr_content_type.dart
│   │   └── qr_customization_enums.dart
│   └── repositories/
│       └── qr_barcode_repository.dart
├── presentation/
│   └── providers/
│       └── qr_barcode_providers.dart
└── utils/
    └── qr_barcode_validators.dart
```

---

## 3. Supported QR Types & Encoders
`QrContentType` + `QrContentEncoderService`:
- Plain text
- Website URL (auto-normalizes missing `https://`)
- Wi-Fi (**reuses `WifiQrExecutor`**; never stores raw password in metadata)
- Contact / vCard 3.0
- Phone number (`tel:`)
- Email (`mailto:` with optional subject/body)
- SMS (`SMSTO:`)
- Geographic location (`geo:lat,lng`)
- Calendar event (iCalendar `VEVENT` UTC)
- UPI payment (**reuses `UpiQrExecutor`**)
- Business information (vCard 3.0)
- Social media profile (normalized URL + social host classifier)

---

## 4. Supported Barcode Symbologies (Validation Ready)
`BarcodeFormatType` + `BarcodeValidatorService` (pure Dart, zero transitive imports):
- **Code 128** (ASCII 0–127, 1–80 chars)
- **Code 39** (A–Z, 0–9, space, `- . $ / + %`, 1–43 chars)
- **EAN-13** (12 or 13 digits, GS1 Mod-10 check digit verified on 13 digits)
- **EAN-8** (7 or 8 digits, GS1 Mod-10 check digit verified on 8 digits)
- **UPC-A** (11 or 12 digits, GS1 Mod-10 check digit verified on 12 digits)
- **UPC-E** (6, 7, or 8 digits; 8-digit leading digit `0`/`1`)
- **ITF** (Interleaved 2 of 5, even digit count)
- **Codabar** (digits, `- $ : / . +`, optional `A–D` start/stop)

---

## 5. Honest Unavailable Services (No Fake Results)
- `UnavailableQrBarcodeScannerService` returns `isAvailable: false` and throws `QrBarcodeException(code: scannerUnavailable)` until a real camera/decoder plugin is installed.
- `PendingBarcodeGeneratorService` reports `isRendererAvailable: false` until `barcode: ^2.2.9` is promoted from transitive to direct in `pubspec.yaml`.

---

## 6. QR Rendering, Export & Scan History
- **QR rendering:** `DefaultQrGeneratorService` uses `QrPainter` (`qr_flutter`) supporting foreground/background colors, transparent background, pattern style (`square`/`circle`), eye shape (`square`/`circle`), error correction (`L`/`M`/`Q`/`H`, auto-raised to `H` when logo is present), margin, output dimensions (`128–2048 px`), and optional center logo compositing.
- **Export & sharing:** `QrExportService` stages temp PNGs under `<temp>/techhub_qr_temp/`, delegates saving/sharing to existing `ImageExportService` (`gal` + `share_plus`), and cleans up temp files unconditionally.
- **Scan history:** `SharedPrefsQrScanHistoryDatasource` persists up to 200 `ScanResultEntity` entries with favorite toggle, delete, and clear via `qrScanHistoryControllerProvider`.

---

## 7. Phase 12.2 — Unified Advanced QR Generator (`qr-generator`)
- Registered `QrGeneratorExecutor` (`slug: 'qr-generator'`) in `ToolRegistry` and mapped in `ToolWorkspaceDispatcher` → `QrGeneratorScreen`.
- Existing `upi-qr-generator` and `wifi-qr-generator` remain completely untouched and continue operating on their dedicated workspaces.
- **8 selectable content types:** Plain Text, Website URL, Phone Number (`tel:`), Email (`mailto:`), SMS (`SMSTO:`), Geographic Location (`geo:`), Social Media Profile (URL), Calendar Event (iCalendar `VEVENT` UTC with date/time pickers).
- **Real-time preview & capacity validation:** Live `QrImageView` preview with UTF-8 byte counter enforced against `QrContentEncoderService.maxPayloadBytes = 2000`.
- **Localization:** Full English (`en`), Bengali (`bn`), and Hindi (`hi`) strings via `QrGeneratorStrings` + existing `AppLocalizations` action/export keys.
- **Export & history:** Copy encoded payload, Save PNG to gallery, and Share PNG via `QrBarcodeRepository` → `QrExportService` → existing `ImageExportService`. History logs completed runs via `HistoryController`.

---

## 8. Phase 12.3 — Business & Utility QR Types (Unified Generator)
- Expanded the existing unified `QrGeneratorScreen` (`qr-generator`) to support all **12** `QrContentType` values without creating duplicate generator screens.
- Added reusable dynamic form widgets in `lib/features/qr_barcode/presentation/widgets/qr_business_utility_forms.dart`:
  - `QrNoticeBanner` (info, privacy, and warning notices)
  - `QrWifiForm` (SSID, WPA/WPA2, WEP, Open, obscured password toggle, hidden network switch, WEP security warning, non-persistence notice; reuses `WifiQrExecutor`)
  - `QrVCardForm` (first name, last name, organization, job title, phone, email, website, address; emits standards-compatible vCard 3.0 with `N:` and `FN:`)
  - `QrUpiPaymentForm` (UPI ID, payee name, optional amount, read-only `INR` currency indicator, optional note, explicit non-confirmation and non-persistence disclaimer; reuses `UpiQrExecutor`, no payment gateway)
  - `QrBusinessForm` (business name, contact number, email, website, address, description; emits vCard 3.0)
  - `QrSocialProfileForm` (optional platform label chips + arbitrary profile URL with zero hardcoded URL templates)
  - `QrCalendarEventForm` (title, start/end date-time pickers with range validation, location, description; emits RFC 5545 `VCALENDAR`/`VEVENT`)
- **Privacy guarantee:** `QrGeneratorController` skips automatic history recording for `wifi` and `upiPayment`, clears controllers on type switch and reset, and `QrContentEncoderService` strips metadata for both sensitive types.
- **Error handling upgrade:** Added `QrBarcodeErrorCode.payloadTooLarge` for capacity overflow (> 2,000 UTF-8 bytes) and mapped `WifiQrExecutor` / `UpiQrExecutor` validation codes to field-specific user messages.

---

## 9. Phase 12.4 — QR Customization & Design Studio
- Extended the unified `QrGeneratorScreen` with `QrPreviewCanvas` (`RepaintBoundary` live preview with checkerboard alpha backdrop, proportional quiet zone, eye colors, and live center logo overlay) and collapsible `QrCustomizationPanel` scoped via Riverpod `.select`.
- **Supported real options (`qr_flutter: ^4.1.0` + `image: ^4.13.1`):**
  - Foreground color, background color, 7 free high-contrast presets, built-in offline color picker (swatches, hex input, RGB sliders), transparent background for PNG export.
  - Real WCAG 2.1 contrast ratio calculation with low (`< 3.0`), moderate (`< 4.5`), and light-on-dark warnings.
  - Module patterns: Square, Circle.
  - Eye shapes: Square, Circle, plus separate eye color toggle & picker.
  - Center logo via existing `imageFileServiceProvider` (`file_picker`), remove logo, safe logo size slider (`12%–26%`), background padding toggle, automatic error correction upgrade to `H (30%)` when a logo is attached.
  - Output dimensions (`256–2048 px`), margin/quiet zone (`0–96 px`), error correction (`L`, `M`, `Q`, `H`), PNG export (alpha preserved), JPEG export (solid background compositing + `Isolate.run` encoding via `package:image`).
  - Session persistence across content-type changes and form resets; `Reset Design` resets styling without clearing user data.
  - Full English (`en`), Bengali (`bn`), and Hindi (`hi`) localization.
- **Explicitly unsupported & omitted from UI:**
  - Rounded-square module pattern & distinct dot pattern (`QrDataModuleShape` only exposes `square` and `circle`).
  - Rounded finder eyes (`QrEyeShape` only exposes `square` and `circle`).
  - SVG export (`qr_flutter` paints to a Flutter `Canvas` and has no native vector SVG serializer).

---

## 10. Phase 12.5 — QR Scanner & Smart Result Actions (`qr-scanner`)
- Registered `QrScannerExecutor` (`slug: 'qr-scanner'`) in `ToolRegistry` and mapped in `ToolWorkspaceDispatcher` → `QrScannerScreen`.
- **Dependency upgrade:** Promoted `url_launcher: ^6.3.3` (already locked transitively in `pubspec.lock`) to a direct dependency in `pubspec.yaml`, and added Android `<queries>` intents in `AndroidManifest.xml` for `https`, `http`, `tel`, `mailto`, `smsto`, `geo`, and `upi`.
- **Camera & gallery honesty:** Neither `mobile_scanner` (nor another decoder plugin) nor `permission_handler` is installed yet, and `CAMERA` permission was intentionally NOT added prematurely. `UnavailableQrBarcodeScannerService` reports `isAvailable: false`, so the screen displays a clear unavailable state with zero fake camera preview or placeholder scans. Hardware controls (flashlight, camera switch, open settings) stay disabled when unsupported by the active service.
- **Lifecycle & duplicate handling:** `QrScannerController` enforces a 3-second duplicate cooldown, pause/resume, `WidgetsBindingObserver` lifecycle awareness, offline gallery file validation (20 MB limit), multiple-result selection support, and skips automatic history writes for Wi-Fi passwords (ready for Phase 12.7).
- **Smart payload parsing & explicit actions:** `QrSmartPayloadParser` classifies URL, Social, Plain Text, Phone, Email, SMS, Wi-Fi (masked password), vCard/Business, UPI, Geo Location, Calendar Event (`VEVENT`/`VCALENDAR`), and 1D Barcode. `QrSmartActionService` executes Copy, Share, Open URL, Dial, Email, SMS, Map (with `https://maps.google.com/?q=` fallback), and UPI (with mandatory confirmation dialog warning that scanning does not confirm payment). Zero external links or payment apps launch automatically.
- **Localization:** Full English (`en`), Bengali (`bn`), and Hindi (`hi`) strings in `QrScannerStrings`.

---

## 11. Phase 12.6 — Barcode Generator & Unified Barcode Scanner
- **Promoted dependency:** Promoted `barcode: ^2.2.9` (already locked transitively via `pdf` in `pubspec.lock`) to a direct dependency in `pubspec.yaml`. Zero new downloads and zero product lookup APIs.
- **Barcode Generator (`barcode-generator` → `BarcodeGeneratorScreen`):**
  - Supports all 8 formats genuinely backed by `package:barcode` `2.2.9`: Code 128, Code 39, EAN-13, EAN-8, UPC-A, UPC-E, ITF, and Codabar.
  - Strict format-specific validation via `BarcodeValidatorService` (never silently alters invalid input or invalid check digits).
  - Auto-computed GS1 check digits (12-digit EAN-13, 7-digit EAN-8, 11-digit UPC-A) are explicitly displayed with the final encoded value.
  - Live SVG preview via `SvgPicture.string` (`flutter_svg`), offline PNG raster rendering via `barcode.make(...)` + `ui.PictureRecorder` (`DefaultBarcodeGeneratorService`).
  - Controls: width (`240–2048 px`), height (`100–1024 px`), bar & background colors with low-contrast warning, show/hide human-readable text, Copy Value, Save PNG, Share PNG, Reset, and metadata-only `HistoryController` logging.
- **Unified Barcode Scanner (`barcode-scanner` → `QrScannerScreen(isBarcodeMode: true)`):**
  - Reuses the exact same scanner screen, controller, and engine as `qr-scanner` — zero duplicate scanner screens or camera sessions.
  - Displays supported 1D barcode format chips and shares the Phase 12.5 honest unavailable state until a real scanner plugin (`mobile_scanner`) is installed.
- **Localization:** English (`en`), Bengali (`bn`), and Hindi (`hi`) via `BarcodeGeneratorStrings`.

---

## 12. Phase 12.7 — Unified History, Favorites & Final Integration (`qr-history`)
- **Storage architecture:** Reuses `sharedPreferencesProvider` with `SharedPrefsQrBarcodeHistoryDatasource` (`techhub_qr_barcode_history_v1`, max 250 lightweight metadata records, zero images/camera files retained, zero Drift schema migrations). Seamlessly merges legacy Phase 12.1 scan-only records (`techhub_qr_scan_history_v1`) and deletes from both stores on removal/clear.
- **App-wide favorites preserved:** Existing Drift-backed `FavoritesController` continues tracking favorite *tools* by slug (`qr-generator`, `qr-scanner`, `barcode-generator`, `barcode-scanner`, `qr-history`). Item-level favorites live inside `QrBarcodeHistoryItem.isFavorite` without conflicting with app-wide tool favorites.
- **Privacy safeguard:** `QrBarcodeHistoryItem.isSensitive` flags `wifi` and `upiPayment`. `QrGeneratorController`, `QrScannerController`, and `QrBarcodeHistoryController` NEVER automatically persist sensitive Wi-Fi passwords or UPI payment details (`userConsented` defaults to `false`).
- **History UI (`QrBarcodeHistoryScreen`):** Standalone route `AppRoutes.qrHistory` (`/qr-history`) and embedded tool slug `qr-history`. Supports search, origin filter (`All`/`Generated`/`Scanned`), symbology filter (`All`/`QR`/`Barcode`), favorites-only filter, newest/oldest sort, delete confirmation, clear-all confirmation, and an in-place detail sheet with live regenerated QR/Barcode preview, copy, share, favorite toggle, delete, and open-generator action.
- **Cross-tool links:** Added History shortcut buttons inside `QrGeneratorScreen`, `QrScannerScreen`, and `BarcodeGeneratorScreen`.
- **Localization:** Full English (`en`), Bengali (`bn`), and Hindi (`hi`) strings in `QrHistoryStrings`.

---

## 13. Known Limitations & Blockers (Ready for Phase 12.8 Testing)
- Live camera scanning and gallery QR/barcode decoding require adding a real decoder plugin (e.g., `mobile_scanner`), `permission_handler`, and `<uses-permission android:name="android.permission.CAMERA" />` in `AndroidManifest.xml`.
- Direct native Contacts insertion (`Add to Contacts`) requires a contacts plugin; Copy and Share are provided for vCard/Business scans.
- Rounded QR module/eye shapes and QR SVG export are not supported by `qr_flutter: ^4.1.0`.
- Customized QR/barcode designs (low contrast, circular QR modules, inverted palettes, center logos) are not guaranteed to scan on every device or older scanner.
- Legacy `upi-qr-generator` and `wifi-qr-generator` workspaces remain intact for backward compatibility alongside `qr-generator`.
- `qr-history` should be added to backend catalog seeding alongside `qr-generator`, `qr-scanner`, `barcode-generator`, and `barcode-scanner` (and optionally mapped in `CatalogVisualMapper`).
- Run `flutter pub get` after restoring network access to refresh `pubspec.lock` direct-dependency flags for promoted `url_launcher: ^6.3.3` and `barcode: ^2.2.9`.
- **No tests, static analysis, or builds were executed during Phase 12.1–12.7.** All verification is deferred to Phase 12.8.
