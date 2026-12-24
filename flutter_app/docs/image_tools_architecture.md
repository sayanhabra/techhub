# TechHub+ Image Tools Suite — Architecture & Shared Foundation (Phase 11.1)

## 1. Overview

Phase 11.1 establishes the reusable, offline-first Clean Architecture foundation under `lib/features/image_tools/` for all upcoming TechHub+ image tools (Phase 11.2–11.9). No individual image tool workspaces are implemented in this phase; the existing `image-compress` tool remains unchanged under `lib/features/tools/`.

```mermaid
flowchart TD
    UI["Phase 11.2+ Image Tool Workspaces"] --> SEL["ImageSelectionController"]
    UI --> META_P["ImageMetadataController / imageFileMetadataProvider"]
    UI --> PROC_P["ImageProcessingController"]
    UI --> EXP_P["ImageToolsExportController"]
    SEL --> REPO["ImageToolsRepository / ImageToolsRepositoryImpl"]
    META_P --> REPO
    PROC_P --> REPO
    REPO --> FILE["ImageFileService"]
    REPO --> VAL["ImageValidationService"]
    REPO --> META["ImageMetadataService (Isolate.run)"]
    REPO --> PROC["ImageProcessingService (Sequential Lifecycle)"]
    FILE --> DS["ImageLocalDatasource (file_picker + path_provider)"]
    EXP_P --> EXP_ADAPT["ImageExportAdapterService"]
    EXP_ADAPT --> EXISTING_EXP["Existing ImageExportService (gal + share_plus)"]
    PROC_P -. "future history integration" .-> HIST["ImageHistoryAdapter -> HistoryController"]
```

---

## 2. Feature Structure

```text
lib/features/image_tools/
  data/
    datasources/
      image_local_datasource.dart
    repositories/
      image_tools_repository_impl.dart
    services/
      image_export_adapter_service.dart
      image_file_service.dart
      image_history_adapter.dart
      image_metadata_service.dart
      image_processing_service.dart
      image_validation_service.dart
  domain/
    enums/
      image_error_code.dart
      image_format.dart
      image_orientation.dart
      image_processing_status.dart
    models/
      image_dimensions_model.dart
      image_file_model.dart
      image_metadata_model.dart
      image_operation_history_entry.dart
      image_processing_config.dart
      image_processing_progress.dart
      image_processing_result.dart
      image_validation_config.dart
      image_validation_result.dart
    repositories/
      image_tools_repository.dart
  presentation/
    providers/
      image_tools_providers.dart
    utils/
      image_dimension_utils.dart
      image_file_size_formatter.dart
      image_filename_utils.dart
      image_format_detector.dart
      image_orientation_utils.dart
      image_quality_presets.dart
    widgets/
      image_dimension_fields.dart
      image_empty_state.dart
      image_error_state.dart
      image_format_selector.dart
      image_metadata_card.dart
      image_picker_card.dart
      image_preview_card.dart
      image_processing_progress_card.dart
      image_quality_selector.dart
      image_result_card.dart
      image_selection_list.dart
      image_tools_widgets.dart
```

---

## 3. Dependencies Reused (Zero New Packages Added)

All required packages were already installed in `flutter_app/pubspec.yaml` and verified in `pubspec.lock`:

| Package | Locked Version | Role |
|---|---|---|
| `image` | `4.13.1` | Pure-Dart offline image decoding, encoding, orientation baking, and metadata/EXIF inspection in background isolates. |
| `file_picker` | `13.6.3` | Scoped-storage-compatible single and multi-image selection on Android and iOS. |
| `path_provider` | `2.1.6` | App-managed temporary and document directory resolution. |
| `share_plus` | `13.3.1` | Single- and multi-file OS share sheet export. |
| `cross_file` | `0.3.5+5` (transitive) | `XFile` wrapper used with `share_plus`. |
| `gal` | `3.0.2` | Android MediaStore / iOS Photos saving (reused via existing `ImageExportService`). |
| `flutter_riverpod` | `3.5.0` | Dependency injection (`Provider`) and reactive state management (`NotifierProvider`). |

`flutter_image_compress` and standalone `exif` are **not** installed and were not added because `package:image` `4.13.1` plus a lightweight pure-Dart JPEG APP1 parser handle offline processing and EXIF orientation without adding redundant native plugins.

---

## 4. Supported Formats & Capability Matrix

Format capabilities are represented explicitly by `ImageFormat`:

| Format | Extensions | MIME Type | Input Decode | Output Encode | Metadata (EXIF) | Animation | Transparency |
|---|---|---|---|---|---|---|---|
| JPEG | `.jpg`, `.jpeg`, `.jpe` | `image/jpeg` | Yes | Yes | Yes | No | No |
| PNG | `.png` | `image/png` | Yes | Yes | No | No | Yes |
| WebP | `.webp` | `image/webp` | Yes | Yes | Yes | Detected (rejected for static ops) | Yes |
| GIF | `.gif` | `image/gif` | Yes | Yes | No | Yes (detected; never silently flattened) | Yes |
| BMP | `.bmp`, `.dib` | `image/bmp` | Yes | Yes | No | No | No |
| HEIC/HEIF | `.heic`, `.heif` | `image/heic` | **No** | **No** | No | No | No |

- **Extension independence:** Format detection always inspects actual magic-byte headers (`ImageFormatDetector.detectFromBytes`). Extensions are used only to detect mismatches and emit warnings.
- **Animated images:** Static pipelines default to `allowAnimated: false` in `ImageValidationConfig`, explicitly rejecting multi-frame GIFs and animated WebPs with `ImageErrorCode.unsupportedAnimatedImage` rather than silently flattening frames.
- **HEIC/HEIF honesty:** `ftyp` container brands (`heic`, `heix`, `hevc`, `hevx`, `mif1`, `msf1`, `avif`, `avis`) are recognized so users receive a clear `unsupportedDecode`/`unsupportedEncode` message instead of a generic corruption error.

---

## 5. Shared Services

- **`ImageLocalDatasource` / `DefaultImageLocalDatasource`**: Encapsulates `FilePicker.pickFile` / `FilePicker.pickFiles` and `path_provider` root lookups.
- **`ImageValidationService` / `DefaultImageValidationService`**: Validates file existence, duplicate paths, non-empty size, configurable max byte size (default **30 MB**), magic-byte signature, extension mismatch warnings, format decode/encode capability, animated image rejection for static tools, corrupt file detection via isolate decode probe, and pixel limits (default **12,000 × 12,000 px**, **50 MP**).
- **`ImageFileService` / `DefaultImageFileService`**: Handles single/multi selection with path deduplication, scoped temporary and output directory creation, collision-safe unique output filenames, extension normalization, file existence/size checks, safe non-overwriting copying, and guarded deletion restricted to app-managed directories so user originals can never be overwritten or deleted.
- **`ImageMetadataService` / `DefaultImageMetadataService`**: Extracts real metadata (dimensions, file size, aspect ratio, MIME type, alpha/transparency, JPEG EXIF orientation via pure-Dart APP1 parser + `decoded.exif.imageIfd.orientation`, frame count, animation flag, and file timestamps) inside `Isolate.run` using top-level isolate-safe functions only. Also exports `normalizeImageOrientationInIsolate(...)`.
- **`ImageProcessingService` / `DefaultImageProcessingService`**: Manages unique operation IDs, sequential batch execution, live `Stream<ImageProcessingProgress>`, partial success reporting, and honest cooperative cancellation (transitions through `cancelling`, waits for the in-flight item to finish, discards that item's managed output file, and never reports a cancelled item as successful).
- **`ImageExportAdapterService`**: Reuses the existing `ImageExportService` (`imageExportServiceProvider`) for single/batch gallery saving and single-file sharing, validates file existence, and adds validated multi-file sharing via `share_plus`.
- **`ImageHistoryAdapter`**: Adapts `ImageOperationHistoryEntry` metadata onto the existing `HistoryController` (`historyControllerProvider`) using concise, non-sensitive summaries.

---

## 6. Shared Models

All models live under `lib/features/image_tools/domain/models/` and are `@immutable`:

- `ImageFileModel`: `filePath`, `fileName`, `fileSizeBytes`, `extension`, `format`, optional `metadata`.
- `ImageMetadataModel`: `width`, `height`, `fileSizeBytes`, `aspectRatio`, `mimeType`, `supportsTransparency`, `hasTransparency`, `exifOrientation`, `frameCount`, `isAnimated`, `createdAt`, `modifiedAt`.
- `ImageDimensionsModel`: `width`, `height`, `aspectRatio`, `orientation`.
- `ImageValidationConfig` & `ImageValidationResult`: Configurable limits and typed validation reports.
- `ImageProcessingConfig`: `inputPath`, `outputFormat`, `quality`, `targetWidth`, `targetHeight`, `maintainAspectRatio`, `outputDirectory`, `options`.
- `ImageProcessingProgress`: `operationId`, `currentFileIndex`, `currentFileName`, `totalFiles`, `status`, `percentage`, `isCancelling`, `isCancelled`, `message`.
- `ImageProcessingResult` & `ImageBatchProcessingResult`: Single-item and aggregated batch outcomes supporting full success, partial success, failure, and cancellation.
- `ImageOperationHistoryEntry`: `toolId`, `originalFileName`, `outputFileName`, `outputPath`, `originalSizeBytes`, `outputSizeBytes`, `timestamp`, `status`, `durationMs`.

---

## 7. Riverpod Providers

Defined in `lib/features/image_tools/presentation/providers/image_tools_providers.dart` using modular `Provider` and `NotifierProvider` instances (matching `pdf_tools`):

- **DI / Infrastructure:** `imageLocalDatasourceProvider`, `imageValidationServiceProvider`, `imageFileServiceProvider`, `imageMetadataServiceProvider`, `imageProcessingServiceProvider`, `imageToolsRepositoryProvider`, `imageExportAdapterServiceProvider`, `imageHistoryAdapterProvider`.
- **Selection:** `imageSelectionControllerProvider`, `selectedImagesProvider`.
- **Metadata:** `imageMetadataControllerProvider`, `imageFileMetadataProvider` (`FutureProvider.family`).
- **Processing Lifecycle:** `imageProcessingControllerProvider`, `imageProcessingStatusProvider`, `imageProcessingProgressProvider`, `imageProcessingResultsProvider`.
- **Export / Share:** `imageToolsExportControllerProvider` (distinct name from legacy `imageExportControllerProvider`).

---

## 8. Processing Lifecycle

`ImageProcessingStatus` covers:
`idle` → `selecting` → `validating` → `ready` → `processing` → (`cancelling`) → `completed` | `partiallyCompleted` | `failed`.

- Cancellation is **cooperative**: pure-Dart isolate decoding/encoding cannot be preempted mid-instruction safely from outside. Calling `cancelActiveOperation()` emits `cancelling`, lets the current file complete, deletes any output created for that cancelled file, stops the remaining queue, and finishes with `isCancelled: true` (preserving any earlier completed batch items as `partiallyCompleted`).

---

## 9. Storage Locations

- **Temporary working files:** `<getTemporaryDirectory()>/techhub_image_temp/[subdir]/`
- **Processed outputs:** `<getApplicationDocumentsDirectory()>/techhub_image_outputs/[subdir]/`
- **Gallery export:** Delegated to existing `ImageExportService` (`gal` / Android MediaStore).
- **Deletion guard:** `ImageFileService.deleteManagedFile` refuses to delete any path outside the app-managed temp or output folders.

---

## 10. Memory & Performance Considerations

- Sequential batch execution processes **one image at a time** so multiple decoded bitmaps are not held simultaneously.
- Signature validation reads only a **64-byte header** via `RandomAccessFile` before attempting full decoding.
- Expensive decoding, validation probes, metadata extraction, and orientation baking run inside `Isolate.run(...)` via top-level functions capturing no providers, repositories, plugins, or `BuildContext`.
- Thumbnail and preview widgets (`ImageSelectionList`, `ImagePreviewCard`) apply bounded `cacheWidth` to avoid decoding full-resolution bitmaps on the UI thread.
- Default safety limits (`30 MB`, `12,000 × 12,000 px`, `50 MP`) guard against OOM crashes on Android devices and are configurable per tool.

---

## 11. Reusable UI Components

All widgets live in `lib/features/image_tools/presentation/widgets/` (exported via `image_tools_widgets.dart`) and follow TechHub+ light/dark themes:

- `ImagePickerCard`
- `ImageSelectionList`
- `ImageMetadataCard`
- `ImagePreviewCard`
- `ImageProcessingProgressCard`
- `ImageResultCard`
- `ImageFormatSelector`
- `ImageDimensionFields`
- `ImageQualitySelector`
- `ImageEmptyState`
- `ImageErrorState`

---

## 12. Known Limitations

- **HEIC/HEIF:** Pure-Dart `package:image` does not decode or encode HEIC/HEIF; files are detected by signature and rejected with a clear message.
- **Animated GIF / WebP:** Multi-frame GIFs (up to 8 MB quick block scan + decoder check) and animated WebPs (`VP8X` animation bit) are detected and rejected for static-only operations rather than silently flattened.
- **EXIF metadata scope:** Currently extracts Orientation (`0x0112`) reliably for JPEG (and via `package:image` when populated); full EXIF tag editing/GPS reading is not part of Phase 11.1.
- **Mid-file cancellation:** Cancellation takes effect cleanly between batch items; an active synchronous decode/encode inside `Isolate.run` completes before its output is discarded.
- **Localization:** Shared widget strings are English-only for now and can be wired into ARB files during the Phase 11 final localization pass.

---

## 13. Phase 11.2 — Image Compressor (`image-compress`)

### Architecture
The production Image Compressor lives under `lib/features/image_tools/compressor/` and reuses Phase 11.1's `ImageToolsRepository`, `ImageValidationService`, `ImageFileService`, `ImageMetadataService`, `ImageProcessingService`, `ImageExportAdapterService`, `ImageHistoryAdapter`, and shared widgets:

```text
lib/features/image_tools/compressor/
  domain/models/
    image_compression_preset.dart       # Low, Balanced, High, Custom presets
    image_compressor_config.dart        # Output format, quality, maxWidth/maxHeight, aspect lock, metadata strip
    image_compressor_state.dart         # Immutable screen/lifecycle state + kept/discarded sets
  data/services/
    image_compressor_service.dart       # Offline Isolate.run compression worker via ImageProcessingService
  presentation/
    providers/
      image_compressor_provider.dart    # ImageCompressorController (NotifierProvider)
    screens/
      image_compressor_screen.dart      # Wired into ToolWorkspaceDispatcher for slug `image-compress`
    widgets/
      compression_preset_selector.dart
      compression_options_card.dart
      compression_comparison_card.dart
      compression_batch_summary_card.dart
```

`ImageToolsRepository.compressImages(...)` exposes the compressor directly through the shared repository contract. Existing `ImageCompressExecutor` and `ToolRegistry` registration remain unchanged for compatibility.

### Supported Formats & Format-Specific Behavior

| Format | Input | Output | Compression Behavior |
|---|---|---|---|
| JPEG | Yes | Yes | Adjustable lossy quality (`10..100`), EXIF orientation normalized, transparency explicitly flattened onto white with user warning. |
| PNG | Yes | Yes | Transparency preserved. Uses genuine maximum lossless deflate (`level: 9`). Lossy quality slider is **disabled** honestly because PNG encoding is lossless. |
| WebP | Yes | Yes | Adjustable lossy quality (`10..100`, `method: 4`), transparency preserved (`alphaQuality: quality`). |
| GIF | Static only | Static only | Animated GIFs are explicitly rejected (`allowAnimated: false`) so frames are never silently flattened. Static GIF encoding does not offer lossy quality scaling; UI disables quality slider and recommends PNG/WebP. |
| BMP | Yes | Original only (warned) | Decodable as input to convert to JPEG/PNG/WebP. UI warns that BMP is uncompressed. |
| HEIC/HEIF | **No** | **No** | Detected by `ftyp` header and rejected explicitly with an unsupported-format message. |

### Compression Presets & Settings
- **Low compression:** High quality (`JPEG/WebP 88`).
- **Balanced (Recommended):** Balanced quality (`JPEG/WebP 76`).
- **High compression:** Smaller file (`JPEG/WebP 52`), softer fine detail.
- **Custom:** Exact quality slider (`10..100`, JPEG/WebP only), optional max width/height (downscale only, never upscales), maintain aspect ratio toggle, EXIF metadata stripping toggle (after orientation normalization).
- Presets never promise guaranteed reduction percentages.

### Result Calculations & Larger-Output Handling
- Uses real on-disk byte counts: `((originalBytes - outputBytes) / originalBytes) * 100`.
- When `outputBytes >= originalBytes`, the UI **never displays a false savings percentage**; it shows the actual output size/increase and offers **Keep anyway** or **Discard** (safely deletes only the app-managed output file).
- Batch mode summarizes total original bytes, total output bytes, net change, successful count, failed count, cancellation notice, **Save all**, **Share all**, and individual per-item cards.

### Output Storage & History
- Writes collision-safe outputs to `<getApplicationDocumentsDirectory()>/techhub_image_outputs/compressed/`. Original images are never modified or deleted.
- Gallery export reuses existing `ImageExportService` (`gal`); single & multi-file share reuse `share_plus`.
- Local history records completed operations via `HistoryController` (tool slug `image-compress`, preset label, input filename, totals, duration). Failed runs record failure; cancelled runs with zero successes are never recorded as successful.

### Performance & Memory Considerations
- Sequential batch processing via `ImageProcessingService` prevents holding multiple decoded bitmaps simultaneously.
- All decoding, orientation baking, downscaling (`Interpolation.average`), alpha compositing, metadata stripping, and encoding execute in `Isolate.run` via top-level isolate-safe functions.
- Before/after previews use bounded `cacheWidth` decoding.
- Cooperative cancellation finishes any in-flight isolate job, deletes its output safely, and halts remaining batch items.

### Format & Engine Limitations
- Pure-Dart `package:image` `4.13.1` cannot decode/encode HEIC/HEIF or compress animated GIFs/WebPs without losing frames.
- Lossless PNG deflate (`level: 9`) cannot match lossy quantization tools (`pngquant`); already-optimized PNGs may grow unless resized or converted to WebP/JPEG.
- UI strings are English-only pending the Phase 11 localization pass.

---

## 14. Phase 11.3 — Image Resizer (`image-resizer`)

### Architecture
The production Image Resizer lives under `lib/features/image_tools/resizer/` and reuses Phase 11.1's `ImageToolsRepository`, `ImageValidationService`, `ImageFileService`, `ImageMetadataService`, `ImageProcessingService`, `ImageExportAdapterService`, `ImageHistoryAdapter`, and shared widgets (plus Phase 11.2's `CompressorOutputFormatOption`):

```text
lib/features/image_tools/resizer/
  domain/models/
    image_resize_mode.dart             # customDimensions, percentage, preset
    image_resize_preset.dart           # Reference presets (not guaranteed platform specs)
    image_resizer_config.dart          # Mode, W/H, %, preset, aspect lock, format, quality, strip EXIF
    image_resizer_state.dart           # Immutable screen/lifecycle state
  data/services/
    image_resizer_executor.dart        # Registry marker for slug `image-resizer`
    image_resizer_service.dart         # Offline Isolate.run resizing engine via ImageProcessingService
  presentation/
    providers/
      image_resizer_provider.dart      # ImageResizerController (NotifierProvider)
    screens/
      image_resizer_screen.dart        # Wired into ToolWorkspaceDispatcher for slug `image-resizer`
    widgets/
      resize_mode_selector.dart
      resize_options_card.dart
      resize_result_card.dart
```

### Resize Modes & Reference Presets
- **Custom dimensions:** Exact width & height in pixels with numeric validation, aspect ratio lock, recursive-update protection (`_isSyncingDimensions`), stretching warning when unlocked, and **Reset to original**.
- **Percentage resizing:** Quick chips (`25%`, `50%`, `75%`, `100%`, `150%`, `200%`) plus custom numeric input (`5%–400%`).
- **Preset dimensions (reference only — platforms may change specs):**
  - WhatsApp profile (`640 × 640 px`)
  - Instagram square post (`1080 × 1080 px`)
  - Instagram portrait post (`1080 × 1350 px`)
  - Instagram story (`1080 × 1920 px`)
  - Facebook post (`1200 × 630 px`)
  - YouTube thumbnail (`1280 × 720 px`)
  - HD wallpaper (`1280 × 720 px`)
  - Full HD wallpaper (`1920 × 1080 px`)
  - Custom dimensions

### Aspect Ratio & Interpolation Strategy
- **Orientation normalization first:** `img.bakeOrientation(raw)` runs before computing target dimensions.
- **Locked aspect ratio:** Editing width recalculates height and vice versa without recursive controller loops; in batch mode, each image fits inside the shared bounding box keeping its own original aspect ratio.
- **Unlocked aspect ratio:** Independent width and height allowed with a clear stretching warning.
- **Interpolation selection:**
  - Pure downscale (`nextW <= origW && nextH <= origH`): `img.Interpolation.average` (anti-aliased area averaging).
  - Upscale or mixed axis scaling: `img.Interpolation.cubic` (bicubic interpolation).
  - Identical output dimensions: skips resampling to avoid unnecessary quality loss.

### Supported Formats & Performance Limits
- **Inputs:** JPEG, PNG, static WebP, static GIF, BMP. Animated GIFs/WebPs and HEIC/HEIF are explicitly rejected.
- **Outputs:** Keep Original, JPEG (flattens alpha onto white with warning), PNG (lossless, preserves transparency), WebP (lossy, preserves transparency).
- **Safety limits:** Width/height `1–12,000 px`, total output pixels `<= 50 MP` (`50,000,000`), percentage `5–400%`, quality `10–100`. Requests exceeding limits are blocked with actionable errors before processing.
- **Output storage:** `<getApplicationDocumentsDirectory()>/techhub_image_outputs/resized/` (collision-safe, originals untouched).
- **Batch execution & history:** Sequential processing with progress and cooperative cancellation; successful runs record original dimensions, output dimensions, output format, output path metadata, and timestamp via `HistoryController`.

---

## 15. Phase 11.4 — Image Converter (`image-converter`)

### Architecture
The production Image Converter lives under `lib/features/image_tools/converter/` and reuses Phase 11.1's `ImageToolsRepository`, `ImageValidationService`, `ImageFileService`, `ImageMetadataService`, `ImageProcessingService`, `ImageExportAdapterService`, and shared widgets without duplicating compression or resizing services:

```text
lib/features/image_tools/converter/
  domain/models/
    image_conversion_matrix.dart       # Capability-driven input/output conversion matrix
    image_background_color.dart        # Non-alpha background presets (White default)
    image_converter_config.dart        # Target format, quality, background color, metadata strip
    image_converter_state.dart         # Immutable screen/lifecycle state
  data/services/
    image_converter_executor.dart      # Registry marker for slug `image-converter`
    image_converter_service.dart       # Offline Isolate.run conversion engine
  presentation/
    providers/
      image_converter_provider.dart    # ImageConverterController (with retryFailed)
    screens/
      image_converter_screen.dart      # Wired into ToolWorkspaceDispatcher for slug `image-converter`
    widgets/
      conversion_options_card.dart
      conversion_result_view.dart
```

### Actual Input / Output Conversion Matrix

| Input Format | → JPEG | → PNG | → WebP | → BMP |
|---|---|---|---|---|
| JPEG | Yes | Yes | Yes | Yes |
| PNG | Yes (alpha filled) | Yes (alpha kept) | Yes (alpha kept) | Yes (alpha filled) |
| WebP (static) | Yes (alpha filled) | Yes (alpha kept) | Yes (alpha kept) | Yes (alpha filled) |
| BMP | Yes | Yes | Yes | Yes |
| GIF (static) | Yes (alpha filled) | Yes (alpha kept) | Yes (alpha kept) | Yes (alpha filled) |
| GIF (animated) | **Rejected** | **Rejected** | **Rejected** | **Rejected** |
| HEIC / HEIF | **Unsupported** | **Unsupported** | **Unsupported** | **Unsupported** |

- **Output selector honesty:** Only `JPEG`, `PNG`, `WebP`, and `BMP` are shown (`HEIC/HEIF` and animated/lossy `GIF` output are intentionally excluded).

### Transparency, Quality & File Naming
- **Transparency handling:** Alpha is preserved for `PNG` and `WebP`. When converting transparent inputs to `JPEG` or `BMP`, the UI informs the user and provides background fill selection (`White` default `#FFFFFF`, `Light Gray`, `Cream`, `Soft Blue`, `Black`) — never silently filling with unexpected black.
- **Quality behavior:** Lossy quality slider (`10–100`) is enabled only for `JPEG` and `WebP`, and disabled honestly for lossless `PNG` and uncompressed `BMP`.
- **File naming & storage:** Writes collision-safe `original_name_converted.ext` (appending `_1`, `_2` if needed) under `<getApplicationDocumentsDirectory()>/techhub_image_outputs/converted/`. Extension always matches the actual encoded format; originals are never overwritten.
- **Batch & Retry:** Sequential processing with totals, per-item results, **Save all**, **Share all**, and **Retry failed files**.
- **History:** Successful runs record format conversion, output filename/path metadata, output size, and timestamp via `HistoryController`.

### Limitations
- `package:image` `4.13.1` cannot decode/encode HEIC/HEIF or convert animated GIFs/WebPs while preserving animation frames.
- BMP output is uncompressed and typically produces much larger files.
- UI strings are English-only pending the Phase 11 localization pass.

---

## 16. Phase 11.5 — Image Crop & Rotate (`image-crop`)

### Architecture
The production Image Crop & Rotate tool lives under `lib/features/image_tools/crop/` with **zero new dependencies**. Live preview uses GPU transforms (`RotatedBox` → `Transform.flip`) with a lightweight `CustomPainter` crop overlay; pixel encoding executes once inside `Isolate.run` only when the user confirms **Apply & save**:

```text
lib/features/image_tools/crop/
  domain/models/
    crop_aspect_ratio_preset.dart      # Free, Original, 1:1, 3:4, 4:3, 9:16, 16:9, 2:3, 3:2, Custom
    normalized_crop_rect.dart          # Normalized [0..1] crop rect & pixel conversion
    image_crop_config.dart             # Aspect ratio, rotation turns, flips, cropRect, format, quality
    image_crop_state.dart              # Explicit ImageCropStatus lifecycle + state
  data/services/
    image_crop_executor.dart           # Registry marker for slug `image-crop`
    image_crop_service.dart            # Offline Isolate.run transformation worker
  presentation/
    providers/
      image_crop_provider.dart         # ImageCropController (NotifierProvider)
    screens/
      image_crop_screen.dart           # Wired into ToolWorkspaceDispatcher for slug `image-crop`
    widgets/
      interactive_crop_canvas.dart     # Draggable corner/pan overlay + rule-of-thirds grid
      crop_controls_panel.dart         # Rotate CW/CCW, Flip H/V, Reset, Aspect ratios, Output options
      crop_result_view.dart            # Final preview, dimensions, size, Save, Share, Edit again
```

### Exact Transformation Order
Applied identically in the live preview and the isolate worker:
1. Normalize EXIF orientation (`img.bakeOrientation`).
2. Rotate clockwise by `rotationTurns * 90°` (`img.copyRotate`).
3. Apply horizontal and/or vertical flip (`img.flipHorizontal` / `img.flipVertical`) in the rotated coordinate space.
4. Crop using normalized `[0..1]` coordinates clamped to the transformed bounds (`img.copyCrop`).
5. Flatten transparency over white **only** for `JPEG` (with warning); preserve alpha for `PNG` and `WebP`.
6. Optionally strip EXIF metadata and encode once into `<getApplicationDocumentsDirectory()>/techhub_image_outputs/cropped/`.

### Supported Aspect Ratios & Output Behavior
- **Presets:** `Free`, `Original`, `1:1`, `3:4`, `4:3`, `9:16`, `16:9`, `2:3`, `3:2`, and `Custom` (`W:H`).
- **Lifecycle states:** `idle`, `loadingImage`, `ready`, `editing`, `applying`, `completed`, `failed`, `cancelled`.
- **Output formats:** `JPEG` (lossy quality `10–100`), `PNG` (lossless, alpha preserved, quality slider disabled), `WebP` (lossy quality `10–100`, alpha preserved).
- **Inputs rejected honestly:** Animated GIFs/WebPs and HEIC/HEIF.
- **History:** Records completed runs via `HistoryController` (slug `image-crop`, rotation degrees, output dimensions, format, duration).

---

## 17. Phase 11.6 — AI Image Background Remover (`background-remover`)

### Availability Status: **Unavailable / Model Not Bundled (Honest Disabled State)**
No verified ML runtime plugin (`onnxruntime`, `tflite_flutter`, `google_mlkit_subject_segmentation`) or segmentation model binary (`.onnx` / `.tflite`) is currently installed or bundled in `flutter_app/pubspec.yaml` or `flutter_app/assets/`. Per project rules, **no unverified or unlicensed model was bundled and no fake background removal is presented**. The screen honestly disables the **Remove background** action via `UnavailableBackgroundRemovalEngine` until a verified model engine is wired into `backgroundRemovalEngineProvider`.

### Technology & Licensing Evaluation

| Candidate | Runtime / Delivery | License | Commercial Use? | Size (approx.) | Android Notes | Decision |
|---|---|---|---|---|---|---|
| **U²-Net portable (`u2netp`)** | ONNX / TFLite (bundled offline) | **Apache-2.0** | **Yes** (with notice) | ~4.4–4.6 MB (FP32 ONNX) | Works fully offline after bundling; needs ONNX Runtime or TFLite plugin + verified checkpoint | **Top future candidate** |
| **MODNet (MobileNetV2)** | ONNX / TFLite (bundled offline) | **Apache-2.0** | **Yes** (with notice) | ~24–26 MB (FP32 ONNX) | Strong for human portraits; larger app footprint | Viable portrait candidate |
| **ML Kit Subject Segmentation** | Google Play Services (`google_mlkit_subject_segmentation`) | Google ML Kit ToS (Beta) | Subject to ToS | Dynamically downloaded | **Android-only**, requires `minSdk >= 24`, Play Services, initial internet download; offline after download | Optional Android candidate |
| **BRIA RMBG-1.4 / RMBG-2.0** | ONNX / PyTorch | **CC BY-NC 4.0** / source-available | **No** (paid license required) | Large | Requires paid BRIA commercial license for production apps | **Rejected** |

### Architecture & Reusable 10-Step Pipeline
All architecture, model lifecycle states, checkerboard preview, background replacement options, and real isolate-based mask compositing are implemented under `lib/features/image_tools/background_remover/` and ready to activate once a verified engine implements `BackgroundRemovalEngine`:

1. Validate input image (`ImageValidationService`, `allowAnimated: false`).
2. Normalize EXIF orientation (`img.bakeOrientation`).
3. Resize input per `BackgroundRemovalModelMetadata` requirements *(inside pluggable engine)*.
4. Run on-device segmentation inference *(inside pluggable engine)*.
5. Convert grayscale segmentation mask (`0..255`) into foreground alpha channel.
6. Resize mask back to original oriented image dimensions (`Interpolation.linear`).
7. Optional alpha-mask edge smoothing (`img.gaussianBlur`, radius `0–3 px`).
8. Composite selected background (**Transparent**, **White**, **Custom color**, or **Background image**).
9. Encode final output (`PNG`/`WebP` for transparency; `JPEG` strictly requires an opaque background).
10. Save collision-safe output to `<getApplicationDocumentsDirectory()>/techhub_image_outputs/background_removed/`.

### Privacy & Storage Behavior
- **Fully offline design:** No image is ever uploaded to any external or third-party server.
- **Model download:** None occurs in the current build. If ML Kit Subject Segmentation is adopted later, Play Services performs an initial model download (documented before enabling).
- **Originals preserved:** Output is saved into app-managed `techhub_image_outputs/background_removed/`; original images are never modified or deleted.
- **History:** Successful runs (once an engine is plugged in) record mode and output format via `HistoryController` without storing sensitive image payloads.

### Known Blockers & Limitations
- No ONNX/TFLite runtime package or verified model weights are bundled in this build (network-less sandbox cannot fetch packages/models with checksums).
- `android/app/build.gradle.kts` currently inherits `minSdk = flutter.minSdkVersion`; ML Kit Subject Segmentation requires confirming `minSdk >= 24`.
- No inference latency or segmentation accuracy benchmarks are claimed because no model is bundled yet.
- UI strings are English-only pending the Phase 11 localization pass.

---

## 18. Phase 11.7 — Advanced Offline Image Editor (`image-editor`)

### Architecture
The non-destructive offline Image Editor lives under `lib/features/image_tools/editor/` and reuses Phase 11.1's shared services/widgets plus Phase 11.5's `InteractiveCropCanvas`, `NormalizedCropRect`, `CropAspectRatioPreset`, and `CropResultView`:

```text
lib/features/image_tools/editor/
  domain/
    enums/
      image_filter_type.dart           # 8 real preset filters backed by ImageAdjustmentModel
      image_edit_action.dart           # adjust, filter, crop, rotate, flip, reset
    models/
      image_adjustment_model.dart      # Real numeric adjustments with safe ranges
      image_edit_config.dart           # Complete non-destructive edit configuration
      image_editor_state.dart          # Preview buffers, config, undo/redo stacks, export state
    repositories/
      image_editor_repository.dart     # Separates preview prep, preview render, and final export
  data/
    repositories/
      image_editor_repository_impl.dart
    services/
      image_editor_executor.dart       # Registry marker for slug `image-editor`
      image_editor_service.dart        # Single-pass isolate pipeline + unsharp mask + vignette
  presentation/
    providers/
      image_editor_provider.dart       # Debounced (120 ms) preview renderer + undo/redo (depth 25)
    screens/
      image_editor_screen.dart         # Wired into ToolWorkspaceDispatcher for slug `image-editor`
    widgets/
      editor_adjustments_panel.dart
      editor_filters_panel.dart
      editor_export_panel.dart
```

### Editing Pipeline Order
Applied identically to the downsampled preview and the full-resolution final export:
1. Normalize EXIF orientation (`img.bakeOrientation`).
2. Rotate clockwise (`rotationTurns * 90°`).
3. Flip horizontal / vertical.
4. Crop normalized `[0..1]` rectangle.
5. Single-pass per-pixel tone & color adjustments: **exposure** (`2^ev`) → **brightness** (`+offset`) → **contrast** (mid-gray pivot) → **warmth** (R/B balance shift) → **saturation** (luma blend) → **grayscale** → **sepia**.
6. Spatial effects: **blur** (`img.gaussianBlur`), **sharpen** (unsharp mask blend against radius-1 blur), **vignette** (smooth radial falloff).
7. Final export only: flatten alpha onto white for `JPEG` (with warning); preserve alpha for `PNG` / `WebP`; optional EXIF strip; encode once to `<getApplicationDocumentsDirectory()>/techhub_image_outputs/edited/`.

### Adjustment Ranges & Preset Filters
- `brightness`, `contrast`, `saturation`, `exposure`, `warmth`: `-1.0` to `+1.0`
- `blur`: `0` to `10 px`
- `sharpen`, `vignette`: `0.0` to `1.0`
- `grayscale`, `sepia`: boolean toggles
- **Presets:** `Original`, `Black & White`, `Vintage`, `Warm`, `Cool`, `Vivid`, `Soft`, `Dramatic` (each defined strictly using real `ImageAdjustmentModel` values).

### Undo/Redo, Preview Optimization & History
- **Non-destructive undo/redo:** Capped at **25** `ImageEditSnapshot` entries. Continuous slider drags push one snapshot at drag start (`onChangeStart`).
- **Preview performance:** Downsamples preview base to `720 px` max edge once on load; slider updates debounce preview rendering by `120 ms` and discard stale generation results. Final export always re-reads and processes the original full-resolution image.
- **History:** Records only successfully exported images via `HistoryController` (slug `image-editor`, output dimensions, output size, duration).
- **Supported formats:** `JPEG`, `PNG`, `WebP` (static BMP/GIF inputs allowed); animated GIFs/WebPs and HEIC/HEIF rejected.

### Known Limitations
- Lightweight adjustment editor only (no layers, brushes, text overlays, or curves).
- Pure-Dart pixel loops execute inside `Isolate.run`; very large images (`> 20 MP`) take noticeably longer during final export than GPU shaders.
- UI strings are English-only pending the Phase 11 localization pass.

---

## 19. Phase 11.8 — Passport Size Photo Maker (`passport-photo`)

### Architecture
Implemented under `lib/features/image_tools/passport_photo/`, reusing Phase 11.1's shared services/widgets, Phase 11.5's `InteractiveCropCanvas` & `NormalizedCropRect`, and Phase 11.6's `backgroundRemovalEngineProvider` + `BackgroundCompositorService`.

### Supported Sizes & DPI Calculations
- **Reference presets:**
  - India passport photo: `35 × 45 mm`
  - US passport photo: `2 × 2 inches`
  - Custom millimetres, Custom inches, Custom pixels
- **DPI options:** `150 DPI`, `300 DPI`, `600 DPI`, or custom (`72–1200 DPI`).
- **Formulas:**
  - Millimetres: `pixels = (mm × DPI / 25.4).round()`
  - Inches: `pixels = (inches × DPI).round()`
- **Embedded DPI metadata limitation:** `package:image` `4.13.1` JPEG/PNG encoders do not write embedded physical DPI tags in this pipeline. The UI explicitly distinguishes calculated pixel dimensions from embedded DPI metadata.
- **Official compliance disclaimer:** Dimensions are reference presets only. Official requirements vary by issuing authority; TechHub+ does **not** guarantee acceptance or official compliance.

### Portrait Alignment, Background & Printable Sheet
- **Input:** Gallery selection via `file_picker` (no camera plugin is currently installed).
- **Manual alignment:** Reuses `InteractiveCropCanvas` with **Center portrait** and **Reset positioning** (no face detection plugin is installed).
- **Background replacement:** Checks Phase 11.6 `backgroundRemovalEngineProvider`. While no verified segmentation model is bundled, automatic background removal options are disabled honestly and **Keep original** stays fully functional.
- **Printable sheets:** Supports `A4` (`210 × 297 mm`), `4 × 6 in`, and custom `mm` sheets with configurable copy count, margins, spacing, optional cut guides, live `SheetLayoutPreview`, non-overlapping placement math, `60 MP` sheet safety cap, and `PNG`/`JPEG` export.

### Privacy & Storage
- On-device only — passport photos never leave the device.
- Originals preserved; outputs saved to `<getApplicationDocumentsDirectory()>/techhub_image_outputs/passport_photo/`.
- History records preset, calculated pixel dimensions, and DPI via `HistoryController` without storing image payloads.

---

## 20. Phase 11.9 — Final Integration, Polish & Monetization Preparation

### Complete Registered Image Tools Suite (No Duplicates)

All 7 Phase 11 tools are registered in `ToolRegistry` (`tools_providers.dart`), mapped in `ToolWorkspaceDispatcher`, indexed by `CatalogVisualMapper` under category `image-tools`, and described by `ImageToolsCatalogManifest` (`imageToolsCatalogProvider`):

| Display Name | Tool Slug / ID | Route | Executor | Availability | Configurable Access Tier |
|---|---|---|---|---|---|
| Image Compressor | `image-compress` | `/tools/image-compress` | `ImageCompressExecutor` | Available offline | Free (`basicImageTools`, `batchProcessing`) |
| Image Resizer | `image-resizer` | `/tools/image-resizer` | `ImageResizerExecutor` | Available offline | Free (`basicImageTools`, `batchProcessing`) |
| Image Converter | `image-converter` | `/tools/image-converter` | `ImageConverterExecutor` | Available offline | Free (`basicImageTools`, `batchProcessing`) |
| Image Crop & Rotate | `image-crop` | `/tools/image-crop` | `ImageCropExecutor` | Available offline | Free (`basicImageTools`) |
| AI Background Remover | `background-remover` | `/tools/background-remover` | `BackgroundRemoverExecutor` | Model unavailable | Configurable (`backgroundRemoval`) |
| Image Editor | `image-editor` | `/tools/image-editor` | `ImageEditorExecutor` | Available offline | Configurable (`basicImageTools`, `advancedImageEditing`) |
| Passport Size Photo Maker | `passport-photo` | `/tools/passport-photo` | `PassportPhotoExecutor` | Available offline | Configurable (`basicImageTools`, `passportPhotoSheet`) |

> **Routing:** All tools share TechHub+'s single parameterized GoRouter route `/tools/:slug` (`AppRoutes.toolDetailPattern`, name `'toolDetail'`) → `ToolDetailScreen` → `ToolWorkspaceDispatcher`, automatically supporting back navigation, favorites, search, recently used tools, categories, and deep links with zero duplicate or conflicting route definitions.

### Shared Services, UI Polish & Consistency
- **Shared privacy disclosure:** All 7 tool screens now render `ImagePrivacyBanner` (`lib/features/image_tools/presentation/widgets/image_privacy_banner.dart`) instead of duplicated card boilerplate.
- **Shared widgets reused:** `ImagePickerCard`, `ImageSelectionList`, `ImageMetadataCard`, `ImagePreviewCard`, `ImageProcessingProgressCard`, `ImageResultCard`, `ImageFormatSelector`, `ImageDimensionFields`, `ImageQualitySelector`, `ImageEmptyState`, `ImageErrorState`, `InteractiveCropCanvas`, `CheckerboardPreview`.
- **Gallery & sharing:** Unified on `ImageExportAdapterService` wrapping TechHub+'s existing `ImageExportService` (`gal` + `share_plus`). Zero duplicate gallery/share services.
- **History integration:** All tools record **only genuinely completed operations** via existing `HistoryController` / `ExecutionHistoryScreen` (safe metadata-only Drift persistence). Added `ImageHistoryAdapter.outputFileExists(...)` to guard against missing/deleted files. Tapping history entries navigates cleanly to `/tools/<slug>` without crashing if an exported file was moved or deleted.
- **Storage consistency:**
  - Temporary working files: `<getTemporaryDirectory()>/techhub_image_temp/`
  - Permanent outputs (unique, collision-safe filenames):
    - Compressor: `techhub_image_outputs/compressed/`
    - Resizer: `techhub_image_outputs/resized/`
    - Converter: `techhub_image_outputs/converted/` (`original_name_converted.ext`)
    - Crop & Rotate: `techhub_image_outputs/cropped/`
    - Background Remover: `techhub_image_outputs/background_removed/`
    - Image Editor: `techhub_image_outputs/edited/`
    - Passport Photo: `techhub_image_outputs/passport_photo/`
  - User originals are **never** overwritten or deleted (`ImageFileService.deleteManagedFile` enforces a trailing-slash managed-directory boundary check).
- **Theme & responsiveness:** All screens consume `Theme.of(context)`, `context.techHubColors`, `AppSpacing`, `AppRadii`, and accessible 48 dp touch targets via `TechHubPrimaryButton`/`TechHubSecondaryButton`, supporting light/dark modes and small/large Android screens.
- **Monetization preparation:** `ImageToolAccessTier` (`free`, `configurablePro`) and `ImageToolFeatureKey` (`basicImageTools`, `batchProcessing`, `advancedImageEditing`, `backgroundRemoval`, `passportPhotoSheet`) provide clean configuration metadata aligned with existing `UserPublicDto.isPremium` **without** enforcing artificial paywalls, subscriptions, or payment flows.

### Phase 11.10 Verification Status

Automated verification performed on 2026-12-24:

- `flutter pub get`: completed successfully.
- `flutter analyze`: no Phase 11 errors or warnings; 18 remaining style `info` findings are
  constructor-initializing-formal preferences.
- Focused Phase 11 foundation suite:
  [test/features/image_tools/image_tools_foundation_test.dart](/D:/TechHub/flutter_app/test/features/image_tools/image_tools_foundation_test.dart):
  8 tests passed, 0 failed.
- `flutter build apk --debug`: completed successfully; APK is at
  `build/app/outputs/flutter-apk/app-debug.apk`.

### Remaining Known Limitations (Phase 11.10)
- **Backend catalog seeding:** Verify `backend/app/db/seed.py` contains all seven image-tool
  entries with `image-tools` category and `execution_mode: offline`.
- **Background remover model:** Disabled until a verified, licensed model and runtime are
  bundled. No real inference was executed in this environment.
- **HEIC/HEIF & animated GIF/WebP:** Explicitly rejected because `package:image` `4.13.1`
  cannot decode HEIC/HEIF or preserve animation frames on static pipelines.
- **Passport photo DPI metadata & camera/face detection:** Calculated pixels are exact;
  embedded DPI header tags, camera capture, and auto face detection are not bundled.
- **Localization:** Image Tools UI strings are English-only pending a dedicated ARB
  localization pass.
- **Device verification:** Gallery permissions, camera capture, low-memory behavior,
  transparent PNG display, sharing, screen rotation, and real on-device background removal
  remain device-level checklist items; no Android device/emulator was used for those checks.
