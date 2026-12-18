# Phase 7 — Local Tools Engine & Offline Utilities

**Project:** TechHub+ (`d:\TechHub\flutter_app\`)  
**Phase Status:** Verified (Automated Tests: 98/98 PASS; Static Analysis: 0 issues; Manual Device Testing: NOT TESTED)

---

## 1. Backend Catalog Audit & Tool Capability Matrix

All catalog slugs, names, and `execution_mode` values below were verified against `d:\TechHub\backend\scripts\seed.py` (`SEED_TOOLS`, 11 seeded tools across 8 `SEED_CATEGORIES`):

| Slug | Catalog Name | Category | `execution_mode` | `is_featured` | Phase 7 Capability | Status |
|---|---|---|---|---|---|---|
| `gst-calculator` | GST Calculator | `everyday-tools` | `offline` | `true` | `ToolCapabilityKind.local` | **Implemented (`GstCalculatorExecutor`)** |
| `upi-qr-generator` | UPI QR Generator | `qr-barcode` | `offline` | `true` | `ToolCapabilityKind.local` | **Implemented (`UpiQrExecutor`)** |
| `wifi-qr-generator` | Wi-Fi QR Generator | `qr-barcode` | `offline` | `false` | `ToolCapabilityKind.local` | **Implemented (`WifiQrExecutor`)** |
| `digital-notes` | Digital Notes | `everyday-tools` | `hybrid` | `false` | `ToolCapabilityKind.hybrid` | **Implemented (`DigitalNotesExecutor`, local-only in Phase 7)** |
| `image-compress` | Image Compressor | `image-tools` | `offline` | `true` | `ToolCapabilityKind.local` | **Implemented (`ImageCompressExecutor`)** |
| `image-to-pdf` | Image to PDF | `pdf-tools` | `offline` | `true` | `ToolCapabilityKind.unsupported` | Deferred (PDF suite out of Phase 7 scope) |
| `pdf-merge` | PDF Merge | `pdf-tools` | `offline` | `false` | `ToolCapabilityKind.unsupported` | Deferred |
| `pdf-split` | PDF Split | `pdf-tools` | `offline` | `false` | `ToolCapabilityKind.unsupported` | Deferred |
| `pdf-compress` | PDF Compress | `pdf-tools` | `offline` | `false` | `ToolCapabilityKind.unsupported` | Deferred |
| `passport-photo` | Passport Photo Resizer | `image-tools` | `offline` | `false` | `ToolCapabilityKind.unsupported` | Deferred (Image crop/print suite) |
| `ai-summarizer` | AI Summarizer | `ai-utilities` | `online` | `false` | `ToolCapabilityKind.backend` | Deferred (Backend AI API + credit billing) |

### Why These Five Tools Were Selected
1. **`gst-calculator`** — Core daily utility for Indian small business owners and everyday shoppers; pure deterministic math with zero network dependency.
2. **`upi-qr-generator`** — High-utility everyday Indian payment QR builder generating standard `upi://pay?...` URIs locally.
3. **`wifi-qr-generator`** — High-frequency offline utility with clear field escaping rules (`ZXing` `WIFI:T:...;S:...;P:...;;`) and PNG QR export.
4. **`digital-notes`** — Directly implements the local storage foundation for the `hybrid` catalog item using `SharedPreferences` (`SharedPrefsNotesStore`), explicitly notifying users that cloud sync is deferred to a future update.
5. **`image-compress`** — Single, self-contained, privacy-first file utility demonstrating background `Isolate.run` processing, extension/size/magic-header validation, non-destructive temp output, and cleanup without building a full image editing suite.

---

## 2. Local Tool Engine Architecture

Created under `lib/features/tools/`:

### Domain (`lib/features/tools/domain/`)
- `tool_capability.dart`: `ToolCapabilityKind` (`local`, `backend`, `hybrid`, `unsupported`) and typed `ToolValidationCode` enum.
- `tool_input.dart`: Sealed `ToolInput` hierarchy (`GstCalculatorInput`, `UpiQrInput`, `WifiQrInput`, `DigitalNotesInput`, `ImageCompressInput`).
- `tool_execution_result.dart`: Sealed `ToolOutput` hierarchy and `ToolExecutionResult<TOutput>` (`ToolExecutionSuccess`, `ToolExecutionFailure`).
- `tool_executor.dart`: `BaseToolExecutor` and generic `ToolExecutor<TInput, TOutput>` interface (`slug`, `capabilityKind`, `validate`, `execute`).

### Data (`lib/features/tools/data/`)
- `tool_registry.dart`: `ToolRegistry` mapping exact backend catalog slugs to local executors.
  - `capabilityFor(CatalogTool)` rejects any tool whose `executionMode == ToolExecutionMode.online` as `ToolCapabilityKind.backend`.
  - `resolveForTool(CatalogTool)` returns an executor **only** for `ToolCapabilityKind.local` or `ToolCapabilityKind.hybrid`.
  - `resolveBySlug(String)` safely returns `null` for unknown or deferred slugs.
- `executors/gst_calculator_executor.dart`: `GstCalculatorExecutor` (exclusive + inclusive GST, 0–100% rate guard, CGST/SGST 50/50 split rounded to 2 decimals).
- `executors/upi_qr_executor.dart`: `UpiQrExecutor` (NPCI VPA regex validation, optional amount `<= 1,000,000`, note `<= 80` chars, URI encoding via `Uri(scheme: 'upi', host: 'pay', queryParameters: ...)`).
- `executors/wifi_qr_executor.dart`: `WifiQrExecutor` (1–32 UTF-8 byte SSID check, WPA 8–63 chars / WEP 5–26 chars / Open `nopass`, hidden flag `H:true;`, escapes `\ ; , : "`).
- `executors/digital_notes_executor.dart` & `local_notes_store.dart`: `DigitalNotesExecutor` backed by `SharedPrefsNotesStore` (save/edit/list/delete, `maxTitleLength = 120`, `maxContentLength = 20000`).
- `executors/image_compress_executor.dart`: `ImageCompressExecutor` (background `Isolate.run` decode/resize/encode via `package:image`).
- `local_history_store.dart`: `LocalExecutionRecord` & `LocalHistoryController` (`@Riverpod(keepAlive: true)`) storing up to recent device-local execution summaries in `SharedPreferences`, exposed in `HomeScreen` (`Recently Used` section with `Clear` button).

### Presentation (`lib/features/tools/presentation/`)
- `controllers/tools_providers.dart`: Keep-alive providers for executors, `LocalNotesStore`, and `ToolRegistry`.
- `controllers/tool_execution_controllers.dart`: `@riverpod` / `@freezed` `ToolRunState<T>` notifiers for all five tools (`GstCalculatorController`, `UpiQrController`, `WifiQrController`, `DigitalNotesController`, `ImageCompressController`).
  - `ImageCompressController` tracks `_lastOutputPath` outside `ref.onDispose` and deletes temporary compressed outputs on overwrite, `reset()`, and provider disposal.
- `widgets/tool_common_widgets.dart`: Shared `ToolValidationMessageMapper`, `copyToolResult`, `ToolInlineError`, `ToolActionButtons` (responsive `LayoutBuilder` stacking below `360px` width), `ToolMetricRow`, `ToolResultCard`, `QrCodeResultCard` (renders `QrImageView` + copies payload + exports/shares temp PNG).
- `widgets/gst_calculator_workspace.dart`, `upi_qr_workspace.dart`, `wifi_qr_workspace.dart`, `digital_notes_workspace.dart`, `image_compress_workspace.dart` (with overridable `imageFilePickerProvider`), and `tool_workspace_dispatcher.dart`.

---

## 3. Routing & Offline Guarantees

- **Route:** Existing `/tools/:slug` (`ToolDetailScreen`) resolves `toolDetailProvider(slug)` by checking already-loaded `catalogBootstrapControllerProvider` in-memory cache **first** before calling `fetchToolBySlug`, allowing cached offline/hybrid tools to open cleanly without internet access.
- **Guest Access:** All five implemented local utilities work for `Guest` users with no login requirement or access tokens.
- **Unsupported / Backend Tools:** Deferred tools (`pdf-merge`, etc.) and online tools (`ai-summarizer`) return `null` from `ToolWorkspaceDispatcher.buildWorkspace` and display catalog metadata + the honest `previewNoticeTitle` coming-soon state with no fake execute button.
- **Zero Network Execution:** Verified via automated offline widget tests where `MockHttpClientAdapter` throws `DioException.connectionError` on any HTTP request after initial catalog bootstrap (`offlineHttpAttempts == 0`).

---

## 4. Added Dependencies (`pubspec.yaml`)

| Package | Constraint | Purpose |
|---|---|---|
| `qr_flutter` | `^4.1.0` | Offline QR matrix rendering (`QrImageView`, `QrPainter`) for UPI & Wi-Fi QR |
| `image` | `^4.13.1` | Pure-Dart offline image decode, resize, JPEG/PNG re-encoding inside `Isolate.run` |
| `file_picker` | `^13.6.3` | Local image selection via `FilePicker.pickFiles` |
| `share_plus` | `^13.3.1` | OS share sheet (`SharePlus.instance.share`) for results, QR PNGs, and compressed images |
| `path_provider` | `^2.1.6` | App temporary directory (`getTemporaryDirectory`) for safe temporary outputs |

---

## 5. File & Storage Safety (`ImageCompressExecutor`)

- **Allowed Extensions:** `jpg`, `jpeg`, `png`, `webp`.
- **Size Limit:** `25 MB` (`maxFileSizeBytes = 25 * 1024 * 1024`).
- **Binary Validation:** Verifies JPEG (`FF D8 FF`), PNG (`89 50 4E 47 0D 0A 1A 0A`), or WebP (`RIFF....WEBP`) magic bytes before decoding.
- **Non-Destructive Temp Output:** Never modifies or overwrites the user's selected original file. Writes compressed bytes with sanitized filenames to `<temp>/techhub_compressed/`.
- **Temp Cleanup:** Deletes prior temp files when re-compressing, tapping Reset, or disposing `ImageCompressController`.

---

## 6. Localization Coverage

Added 64 matched keys across:
- `lib/l10n/app_en.arb`
- `lib/l10n/app_bn.arb`
- `lib/l10n/app_hi.arb`
- Regenerated `lib/l10n/generated/app_localizations*.dart` (`flutter gen-l10n`).

Verified English, Bengali (`bn`), Hindi (`hi`), and Light/Dark themes in `local_tools_screens_test.dart`. Also fixed `TechHubPrimaryButton` and `TechHubSecondaryButton` horizontal label truncation (`Flexible` + `TextOverflow.ellipsis`) after catching an 85px right overflow during `Generate QR Code` layout testing.

---

## 7. Automated Verification & Manual Device Testing

| Check | Command | Result |
|---|---|---|
| Code generation | `dart run build_runner build --delete-conflicting-outputs` | **PASS** (107/214 inputs processed, `.g.dart`/`.freezed.dart` up to date) |
| Formatting | `dart format .` | **PASS** (133 files formatted, 0 changed on re-check) |
| Static analysis | `flutter analyze` | **PASS** (`No issues found!`) |
| Full test suite | `flutter test -r expanded` | **PASS** (**98/98 tests passed**: all Phase 2–6 tests (74) + 18 Phase 7 unit tests in `test/features/tools/tool_executors_and_registry_test.dart` + 6 Phase 7 offline widget tests in `test/features/tools/local_tools_screens_test.dart`) |
| Manual Device Testing | `flutter devices` detected `M2006C3LI` (Android 10) | **NOT TESTED** interactively in this automated phase |

---

## 8. Known Limitations & Phase 8 Handoff

1. **No Cold Disk Catalog Cache:** `ToolDetailScreen` opens offline if the catalog bootstrap was loaded during the current session; cold start with zero network still requires Phase 8 offline catalog persistence if desired.
2. **Device-Only Notes & History:** `DigitalNotesExecutor` (`SharedPreferences`) and `LocalHistoryController` remain device-local only; cloud synchronization (`/api/v1/sync/*`) is deferred to Phase 8.
3. **PDF & AI Tools Deferred:** `image-to-pdf`, `pdf-merge`, `pdf-split`, `pdf-compress`, `passport-photo`, and `ai-summarizer` remain intentionally inactive until dedicated PDF/AI phases.
4. **Google Fonts:** Runtime font fetching remains disabled in widget tests; bundled font `.ttf` assets are still tracked for release readiness.
