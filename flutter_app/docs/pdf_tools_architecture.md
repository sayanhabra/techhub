# TechHub+ PDF Tools Suite — Architecture & Foundation (Phase 10.1)

## 1. Selected PDF Dependencies

| Package | Version | License | Primary Responsibility |
|---|---|---|---|
| `pdf` | `^3.14.0` | **Apache-2.0** | Pure-Dart PDF generation (`pw.Document`): Images-to-PDF creation, new PDF composition, and page layout in background Dart isolates. |
| `pdfrx` (`pdfrx_engine`) | `^2.4.8` (`0.4.7`) | **MIT** | Native PDFium FFI engine: streaming disk-backed PDF opening (`PdfDocument.openFile`), progressive page loading, page rendering/rasterization, page counts/geometry/rotation, encryption checks, and page assembly (`assemble` / `encodePdf`). |
| `file_picker` | `^13.6.3` (existing) | MIT | Scoped-storage-compatible Android & iOS file picking (`FileType.custom`, `allowedExtensions: ['pdf']`). |
| `path_provider` | `^2.1.6` (existing) | BSD-3-Clause | Platform temporary (`getTemporaryDirectory`) and app documents (`getApplicationDocumentsDirectory`) path resolution. |
| `image` | `^4.13.1` (existing) | MIT | Image decoding/re-encoding used when converting between raster images and PDF pages. |
| `flutter_riverpod` | `^3.5.0` (existing) | MIT | Dependency injection (`Provider`) and reactive state management (`NotifierProvider`). |

### Libraries Evaluated & Rejected
- **`syncfusion_flutter_pdf`**: Supports rich pure-Dart manipulation, encryption, watermarks, and forms, **but carries commercial license restrictions** (free only under Syncfusion's Community License cap of <$1M revenue and <=5 developers). Excluded in Phase 10.1 to keep TechHub+ free of commercial license liabilities.
- **`printing`**: Apache-2.0 wrapper around OS print/raster bridges. Not required at foundation stage because `pdfrx` already covers FFI PDFium rasterization and `share_plus` already handles sharing exported files.

---

## 2. Licensing Safety
All selected PDF and supporting dependencies use permissive open-source licenses (**MIT**, **Apache-2.0**, **BSD-3-Clause**). No paid or revenue-restricted SDKs are present in `pubspec.yaml` or `pubspec.lock`.

---

## 3. Architecture Overview

TechHub+ keeps PDF infrastructure strictly isolated under `lib/features/pdf_tools/` using feature-first clean layering compatible with the rest of the application:

```mermaid
flowchart TD
    UI["Phase 10.2+ PDF Tool Workspaces & Existing ToolDetailScreen"] --> CTRL["PdfProcessingController (Riverpod NotifierProvider)"]
    CTRL --> REPO["PdfRepository / PdfRepositoryImpl"]
    REPO --> FILE["PdfFileService (Picking, Scoped Dirs, Unique Names, Cleanup)"]
    REPO --> VAL["PdfValidationService (Exists, .pdf Ext, Size Limit, RandomAccessFile Probe)"]
    REPO --> META["PdfMetadataService (Bounded Binary /Info Reader + pdfrx Open/Dispose)"]
    REPO --> PROC["PdfProcessingService (Lifecycle, Progress Stream, CancellationToken, Timing)"]
    FILE --> UTILS["pdf_file_utils.dart & pdf_size_utils.dart"]
    VAL --> ERR["PdfProcessingException (PdfErrorCode + Safe Messages)"]
    META --> ERR
    PROC --> ERR
```

---

## 4. Folder Structure

```text
lib/features/pdf_tools/
  core/
    enums/
      pdf_operation_type.dart          # All 15 planned PDF tool operation types
      pdf_processing_status.dart       # idle, validating, processing, completed, cancelled, failed
    exceptions/
      pdf_processing_exception.dart    # Structured PdfErrorCode + sanitized userMessage
    models/
      pdf_document_model.dart          # File info, version, encryption, metadata, page list
      pdf_page_model.dart              # Page index/number, dimensions, rotation, selection
      pdf_operation_model.dart         # Immutable operation input descriptor & options
      pdf_processing_progress.dart     # Progress (0..1), steps, status, status message
      pdf_processing_result.dart       # Outcome, single/multi paths, durationMs, error info
    services/
      pdf_validation_service.dart      # File/extension/size/%PDF-/%%EOF verification
      pdf_file_service.dart            # Scoped temp/output dirs, unique names, cleanup
      pdf_metadata_service.dart        # Document inspection & metadata retrieval via pdfrx + probe
      pdf_processing_service.dart      # Unified task lifecycle, progress stream & cancellation
  domain/
    repositories/
      pdf_repository.dart              # Domain abstraction injected into controllers/use cases
  data/
    repositories/
      pdf_repository_impl.dart         # Repository implementation coordinating the core services
  providers/
    pdf_providers.dart                 # Riverpod Providers + PdfProcessingController
  utils/
    pdf_file_utils.dart                # Filename sanitization, PDF date decoding, RandomAccessFile probe
    pdf_size_utils.dart                # Human-readable formatting & safety size limits (250 MB default)
```

---

## 5. Service Responsibilities

- **`PdfValidationService` (`DefaultPdfValidationService`)**:
  - Verifies non-empty path, file existence, `.pdf` extension, non-empty byte size, and upper safety bound (`250 MB` default).
  - Performs a bounded `RandomAccessFile` probe checking the `%PDF-x.y` header and `%%EOF` trailer (never relies on file extension alone and never loads entire huge PDFs into memory).
- **`PdfFileService` (`DefaultPdfFileService`)**:
  - Integrates `FilePicker` for single and multi-PDF selection without copying source files unnecessarily.
  - Manages app-scoped working temp (`techhub_pdf_temp` under `getTemporaryDirectory`) and output directories (`techhub_pdf_outputs` under `getApplicationDocumentsDirectory`).
  - Generates collision-safe, non-overwriting output filenames (`<base>_<operation>_<micros>.pdf`) and cleans up temporary artifacts safely.
- **`PdfMetadataService` (`DefaultPdfMetadataService`)**:
  - Validates the file, lazily initializes `pdfrxFlutterInitialize()`, opens `PdfDocument.openFile(..., useProgressiveLoading: true)` with optional `createSimplePasswordProvider`, extracts page count and optional `PdfPageModel` dimensions/rotations, merges trailer `/Info` metadata (`Title`, `Author`, `Subject`, `Creator`, `Producer`, `CreationDate`, `ModDate`, `pdfVersion`, `isEncrypted`), and disposes `PdfDocument` handles unconditionally in `finally`.
- **`PdfProcessingService` (`DefaultPdfProcessingService`)**:
  - Provides `startOperation(...)` returning a `PdfOperationTask` (`operationId`, broadcast `progressStream`, awaitable `result`, and `cancel()`).
  - Enforces pre-validation, measures `durationMs`, propagates `PdfCancellationToken`, maps exceptions safely via `PdfProcessingException.fromError`, and ensures `StreamController`s and temp workspace caches are closed/disposed cleanly.

---

## 6. Model Responsibilities

All models under `lib/features/pdf_tools/core/models/` are `@immutable` Dart classes implementing `copyWith`, `toJson()`, `fromJson()`, and value equality:
- `PdfDocumentModel`: Source file descriptors, page count, encryption flag, PDF version, standard `/Info` metadata, and optional `List<PdfPageModel>`.
- `PdfPageModel`: Zero-based `pageIndex`, 1-based `pageNumber`, point `width`/`height`, `rotation` (`0/90/180/270`), and `isSelected` flag for multi-page tools.
- `PdfOperationModel`: Operation ID, `PdfOperationType`, input paths, output filename hint, and dynamic `options` map.
- `PdfProcessingProgress`: Operation ID, `progress` (`0.0`–`1.0`), `totalSteps`, `completedSteps`, `PdfProcessingStatus`, and localized/readable status text.
- `PdfProcessingResult`: Success flag, output path(s), size, duration, `PdfErrorCode`, `errorMessage`, and optional resulting `PdfDocumentModel`.

---

## 7. Error Handling Strategy

- Every failure is mapped through `PdfProcessingException` onto a typed `PdfErrorCode` (`invalidPdf`, `corruptedPdf`, `fileNotFound`, `permissionDenied`, `insufficientStorage`, `unsupportedFormat`, `passwordRequired`, `incorrectPassword`, `processingFailed`, `cancelled`, `libraryError`).
- `userMessage` always contains clean, user-friendly wording and **never** includes raw stack traces or internal exception dumps.
- `technicalDetail` + stack traces are printed only when `kDebugMode` is true, matching `DioLogger` conventions.

---

## 8. File Storage & Platform Compatibility

- **Android (API 21+ / Scoped Storage):** Source PDFs are selected through Android's document picker (`FilePicker`), working artifacts stay inside `getTemporaryDirectory()/techhub_pdf_temp`, and saved outputs live inside `getApplicationDocumentsDirectory()/techhub_pdf_outputs` (or exported via `share_plus` / MediaStore when needed). No broad storage permissions are added.
- **iOS (13.0+ Sandbox):** Relies exclusively on `getTemporaryDirectory()` and `getApplicationDocumentsDirectory()` with `FilePicker` security-scoped file access, respecting iOS App Sandbox rules without hardcoding paths.

---

## 9. Performance Considerations

- Binary probing uses `RandomAccessFile` bounded reads (`<= 64 KB` head + `<= 128 KB` tail) so validating a 200 MB PDF never triggers an `OutOfMemoryError`.
- PDF inspection defaults to `useProgressiveLoading: true` and disposes native PDFium `PdfDocument` handles immediately after metadata inspection.
- Pure-Dart heavy image-to-PDF / bitmap generation operations in Phase 10.2+ should execute inside background isolates (`Isolate.run` or PDFium's worker via `PdfrxEntryFunctions.instance.compute`) while reporting progress via `PdfOperationTask`.
- `PdfProcessingController` guards `isBusy` to prevent duplicate concurrent execution from rapid button taps and cancels active tasks on widget/provider disposal.

---

## 10. Integrating Phase 10.2+ PDF Tools

Subsequent PDF tools (`image-to-pdf`, `pdf-merge`, `pdf-split`, `pdf-compress`, `pdf-to-image`, rotation, page editing, metadata viewer, security, watermarks, page numbers) integrate cleanly without modifying core services:

1. Create a tool-specific executor/use case (e.g., under `lib/features/pdf_tools/operations/`) implementing the required `PdfOperationType`.
2. Call `ref.read(pdfRepositoryProvider).createOutputPath(...)` for unique non-overwriting destination paths.
3. Dispatch execution via:
   ```dart
   final controller = ref.read(pdfProcessingControllerProvider.notifier);
   final result = await controller.runOperation(
     operation: PdfOperationModel(
       operationId: 'op_${DateTime.now().microsecondsSinceEpoch}',
       type: PdfOperationType.mergePdf,
       inputPaths: selectedPaths,
     ),
     executor: (token, reportProgress) async {
       // Check token.throwIfCancelled() between pages/files
       // Emit PdfProcessingProgress snapshots via reportProgress(...)
       // Produce output using `pdf` and/or `pdfrx` and return PdfProcessingResult.success(...)
     },
   );
   ```
4. Register the Phase 10.2+ executor/workspace in `ToolWorkspaceDispatcher` / `ToolRegistry` when its UI workspace is ready, referencing `PdfSuiteCatalogMapping.slugToOperation`.

---

## 11. Phase 10.2 — Images to PDF (`image-to-pdf`)

### Workflow
1. User opens **Images to PDF** (`/tools/image-to-pdf`) via `ToolDetailScreen` -> `ToolWorkspaceDispatcher` -> `ImagesToPdfWorkspace`.
2. **Selection (`image_selection_area.dart` & `ImagesToPdfService.inspectPickedImages`):** Multi-select via `imagesToPdfPickerProvider` (`FilePicker.pickFiles` restricted to `jpg`, `jpeg`, `png`, `webp`). Validates file existence, magic headers, 25 MB limit, deduplicates paths, and decodes dimensions in a background Isolate.
3. **Reordering (`selected_image_grid.dart` & `image_preview_card.dart`):** Drag-and-drop `ReorderableListView` backed by stable `SelectedImageModel.id` keys, explicit `#1..N` page badges, remove button, and low-memory `cacheWidth: 240` thumbnails.
4. **Page Configuration (`pdf_page_settings.dart` & `ImageToPdfConfig`):**
   - **Basic Options:** Page Size (`A4`, `A3`, `Letter`, `Legal`, `Original`), Orientation (`Auto`, `Portrait`, `Landscape`), Image Fitting (`Fit Inside` -> `BoxFit.contain`, `Fill Page` -> `BoxFit.cover` with `ClipRect`, `Original Aspect` -> `BoxFit.scaleDown`).
   - **Advanced Options:** Margins (`None`, `Small`, `Medium`, `Custom` 0–72 pt), Quality (`Low`, `Medium`, `High`), Custom Output Filename.
5. **Generation & Progress (`ImagesToPdfService.startPdfGeneration`):** Executes via Phase 10.1 `PdfRepository.startOperation` with `validatePdfInputs: false`. Images are processed **sequentially one page at a time** inside `Isolate.run` (`bakeOrientation`, quality max-edge downscale `1280px / 1920px / 3000px`, PNG preservation when alpha exists or JPEG encoding when opaque including WebP) so memory from each page can be collected before the next. Emits real per-page `PdfProcessingProgress` snapshots and checks `PdfCancellationToken` before every page and before writing output.
6. **Output Management & Preview:** Writes to `PdfFileService.getOutputDirectory()` (`techhub_pdf_outputs`) using collision-safe naming defaulting to `TechHub_Images_to_PDF_YYYYMMDD_HHMMSS.pdf` (appending `_1`, `_2` if needed, never overwriting). Supports safe **Rename**, **Open PDF** (`PdfPreviewScreen` using `pdfrx` `PdfViewer.file`), **Share PDF** (`share_plus`), and **Create Another PDF**.
7. **State Management & Resource Cleanup:** `ImagesToPdfController` (`NotifierProvider`) tracks selection, order, config, progress stream subscription, cancellation, result, and errors; automatically cancels active subscriptions/tasks on disposal.
8. **Known Limitations:** Changing Low/Medium/High quality adjusts max-edge resolution and JPEG quality factors without guaranteeing an exact PDF byte size; full device gallery saving directly into Android MediaStore Downloads (beyond app documents output + Share sheet) and localized `bn`/`hi` labels for PDF sub-widgets can be wired cleanly in the Phase 10 final localization/verification pass.

---

## 12. Phase 10.3 — PDF to Images (`pdf-to-image`)

### Workflow
1. User opens **PDF to Images** (`/tools/pdf-to-image`) via `ToolDetailScreen` -> `ToolWorkspaceDispatcher` -> `PdfToImagesWorkspace`.
2. **Selection, Validation & Password Unlock (`pdf_selection_area.dart`, `pdf_document_info_card.dart`, `pdf_to_images_provider.dart`):**
   - Picks a PDF via Phase 10.1 `PdfRepository.pickPdfFiles(allowMultiple: false)` -> `PdfRepository.inspectDocument(..., includePageDetails: true)`.
   - Validates extension/size limits (`PdfSizeUtils.defaultMaxInputBytes`), detects encrypted PDFs (`PdfErrorCode.passwordRequired` / `PdfErrorCode.incorrectPassword`), and exposes inline password unlock (`unlockWithPassword`) without leaking credentials to logs or disk.
   - Displays filename, byte size, page count, page dimensions (points), and optional PDF title/author/version.
3. **Lazy Thumbnail Preview & Page Selection (`pdf_page_selection_grid.dart`, `pdf_page_thumbnail.dart`):**
   - Supports **All Pages**, **Selected Pages** (individual tap toggles, Select All / Deselect All), and **Custom Range** (`PdfPageRangeParser` validating e.g. `1-5, 8, 10-12` against `1..pageCount`, rejecting reversed/out-of-bounds ranges while preserving order and deduplicating pages).
   - Opens a `pdfrx` preview handle managed by `PdfToImagesController` and renders visible `180px` thumbnails serially on demand with a bounded LRU cache (`_maxCachedThumbnails = 28`).
4. **Image Settings & Memory Guard (`pdf_image_settings.dart`, `PdfToImagesConfig`):**
   - Formats: `PNG (Lossless)`, `JPEG`, `WebP`.
   - DPI presets: `72`, `96`, `150` (default), `200`, `300`, displaying live pixel estimates (`expectedPixelSize`).
   - Lossy quality presets: `Low (60%)`, `Medium (80%)`, `High (92%)` (shown only for JPEG/WebP).
   - Background option: `White` vs `Transparent` (PNG & WebP only; JPEG always forces white background via `effectiveBackground`).
   - Enforces `PdfToImagesService.maxSinglePagePixels = 45,000,000` without silently overriding user-selected DPI.
5. **Sequential Conversion, Cancellation & Disposal (`PdfToImagesService.startConversion`):**
   - Executes inside `PdfRepository.startOperation`, processing **one page at a time**: `PdfPage.render(...)` renders to `BGRA8888`, converts cleanly via `img.Image.fromBytes(..., order: img.ChannelOrder.bgra)` inside `Isolate.run`, encodes PNG/JPEG/WebP, immediately disposes `PdfImage`, checks `PdfCancellationToken`, and streams real per-page `PdfProcessingProgress`.
   - Writes sequentially named files (`TechHub_PDF_Page_001.<ext>`) into a dedicated session directory under `techhub_pdf_outputs/pdf_to_images/`, cleaning up partial files on cancellation or failure and always disposing native `PdfDocument` handles.
6. **Results, Preview, Gallery Export & Share (`pdf_conversion_result.dart`, `converted_image_preview.dart`, `pdf_to_images_preview_screen.dart`):**
   - Lists converted page images with downsampled thumbnails (`cacheWidth: 260`), page badge, format badge, dimensions, and byte size.
   - Tapping any card opens `PdfToImagesPreviewScreen` (`PageView.builder` + `InteractiveViewer`) loading full-resolution files on demand.
   - **Save to Gallery** (`Save All` / single image) delegates to existing `ImageExportService` (`gal`), and **Share** (`Share All` / single image) delegates to `share_plus`.
   - Records local tool history (`HistoryController.recordSuccess`) only after conversion succeeds.
7. **Known Limitations:** `pdf_to_images` UI strings are currently English-only (deferred to the Phase 10 localization pass alongside `images_to_pdf`); WebP encoding via `package:image` depends on pure-Dart encoder behavior where lossless/transparent output is preserved, whereas some third-party viewers prefer PNG for transparency.

---

## 13. Phase 10.4 — Merge PDF (`pdf-merge`)

### Architecture & Behavior
1. **Merge Workflow:** Opens from `/tools/pdf-merge` via `ToolDetailScreen` -> `ToolWorkspaceDispatcher` -> `MergePdfWorkspace`. Users pick multiple PDFs (`PdfRepository.pickPdfFiles(allowMultiple: true)`), add additional PDFs without losing existing order, unlock any password-protected files individually, drag-and-drop to set order (`#1..N`), preview individual files or the merged output, and share/reset.
2. **PDF Assembly Engine:** Uses `pdfrx` (`2.4.8` / `pdfrx_engine 0.4.7`) native PDFium assembly: `PdfDocument.createNew` (`FPDF_CreateNewDocument`), `targetDoc.pages = [...targetDoc.pages, ...srcDoc.pages]`, `targetDoc.assemble()` (`FPDF_ImportPagesByIndex`), `targetDoc.reloadPages(pageNumbersToReload: ...)`, and `targetDoc.encodePdf(incremental: false, removeSecurity: false)` (`FPDF_SaveAsCopy`). No page rasterization or `pdf` image rebuild is used.
3. **Document Ordering:** `MergePdfDocumentModel` entries carry stable generated IDs (`merge_pdf_<counter>_<ts>`) backing `ReorderableListView.builder`. New additions append cleanly while preventing duplicate paths; per-file validation failures list individually without dropping valid files.
4. **Page Preservation:** `FPDF_ImportPagesByIndex` preserves original vector graphics, selectable/searchable text streams, embedded fonts, annotations attached to page trees, crop/media boxes, mixed page dimensions (e.g., Letter + A4 + Landscape), and page rotations.
5. **Metadata & Outline Handling:** Because `pdfrx` `2.4.8` creates an empty `FPDF_CreateNewDocument` without public `/Info` dictionary setters (`Title`, `Author`, `Subject`) or cross-document bookmark/outline merging (`FPDFBookmark_*` setters), those fields are intentionally omitted from UI settings and documented honestly rather than faked.
6. **Output File Management:** `MergePdfService.resolveNonOverwritingOutputPath` writes to `PdfFileService.getOutputDirectory()` (`techhub_pdf_outputs`) defaulting to `TechHub_Merged_PDF_YYYYMMDD_HHMMSS.pdf`, supporting sanitized custom names with `_1`, `_2` collision suffixes and atomic temp staging cleanup (`techhub_pdf_temp`) so incomplete files never remain on disk.
7. **Memory Management:** Source PDFs are opened, imported, rebound to `targetDoc` via `reloadPages(pageNumbersToReload: 1..N)`, and disposed **one document at a time** instead of holding every source PDF open simultaneously; document thumbnails (`104 px` PNG) are lazily rendered and capped (`<= 20` cached) with immediate handle disposal.
8. **Cancellation Limitations:** Cooperative cancellation (`PdfCancellationToken`) aborts safely between per-document `assemble()` iterations. Once `targetDoc.encodePdf()` (`FPDF_SaveAsCopy`) begins (`progress >= 0.88`), PDFium write execution cannot be interrupted mid-call, so `PdfMergeProgress` disables the Cancel button honestly during that finalizing step and checks cancellation immediately upon return before publishing any output file.
9. **History Integration:** On merge completion only, `MergePdfController` calls `HistoryController.recordSuccess` with catalog slug `pdf-merge`, source document count, total page count, output filename, formatted byte size, and elapsed duration (no PDF payloads or raw passwords stored).
10. **Known Limitations:** `/Info` document metadata editing and merging source document bookmark outlines are not exposed by `pdfrx` `2.4.8`; `encodePdf()` buffers the assembled PDF copy in native/Dart bytes before writing to disk; UI strings are English-only pending the final Phase 10 localization pass.

---

## 14. Phase 10.5 — Split PDF (`pdf-split`)

### Architecture & Behavior
1. **Split PDF Workflow:** Opens from `/tools/pdf-split` via `ToolDetailScreen` -> `ToolWorkspaceDispatcher` -> `SplitPdfWorkspace`. Users pick a single PDF via Phase 10.1 (`PdfRepository.pickPdfFiles(allowMultiple: false)`), unlock encrypted PDFs in memory when needed, inspect metadata (`PdfDocumentInfoCard`) and original PDF (`PdfPreviewScreen`), configure a splitting mode, preview generated outputs, rename or share individual/all PDFs, and reset.
2. **Splitting Modes (`SplitPdfMode`):**
   - `everyPage`: Generates one single-page PDF per page (`Page_001.pdf`, `Page_002.pdf`, ...).
   - `customRanges`: Evaluates multiple user-added range expressions (`1-5`, `6-10`, `1,3,5`) into `Part_001_p1-5.pdf`, `Part_002_p6-10.pdf`, etc.
   - `fixedPageCount`: Partitions `1..N` sequentially by user-selected pages per file (trailing remainder automatically forms the final part).
   - `extractSelected`: Lets users toggle individual pages in a lazy thumbnail grid (`PdfSplitPageGrid` reusing `PdfPageThumbnailTile`) and produces one `Extracted_...pdf` keeping original document page order without duplicates.
3. **Page-Range Parser (`PdfPageRangeUtils`):** Reusable pure-Dart validator rejecting empty strings, empty comma segments, malformed hyphens, non-numeric tokens, pages `< 1` or `> totalPages`, reversed ranges, and duplicate page numbers within a range; `evaluateCustomGroups` detects cross-group overlaps as validation blockers and reports omitted gap pages transparently.
4. **Page Grouping Logic (`SplitPdfConfig.buildPlan`):** Pure deterministic planner computing ordered `SplitPdfOutputGroup` descriptors (`partNumber`, `pageNumbers`, `suggestedFileName`, `pageRangeLabel`) prior to execution.
5. **Native PDF Assembly (`SplitPdfService.startSplit`):** Uses the same verified Phase 10.4 `pdfrx` (`2.4.8` / `pdfrx_engine 0.4.7`) PDFium page-import engine (`PdfDocument.createNew`, `targetDoc.pages = pickedPages`, `targetDoc.assemble()` via `FPDF_ImportPagesByIndex`, `targetDoc.reloadPages`, and `targetDoc.encodePdf`) processed sequentially one output part at a time.
6. **Page Preservation:** Preserves original vector graphics, selectable/searchable text, embedded fonts, page crop/media sizes, mixed page dimensions, and rotations without rasterization.
7. **Output Folder Structure:** Writes session files under `<appDocuments>/techhub_pdf_outputs/split_pdf/<sanitized_base>_<micros>/` using collision-safe filenames (`_1`, `_2` suffix checks) and temp staging files in `techhub_pdf_temp` moved cleanly on completion. Supports safe per-part renaming inside the session folder.
8. **Cancellation Behaviour:** Cooperative cancellation (`PdfCancellationToken`) aborts cleanly between independent output-part builds; while `targetDoc.encodePdf()` (`FPDF_SaveAsCopy`) executes inside PDFium, Cancel is disabled honestly (`isFinalizingPart`) and checked immediately on return, removing all partial session outputs/staging files upon cancellation or error.
9. **Memory Management:** Opens source PDF once per operation, allocates only one `targetDoc` per output part, disposes each `targetDoc` in `finally` before advancing to the next group, and renders lazy page thumbnails (`180 px` PNG) under a bounded LRU cap (`<= 28`).
10. **History Integration:** Calls `HistoryController.recordSuccess` exclusively on completion with catalog slug `pdf-split`, source filename, mode, page count, output count, total byte size, and elapsed duration.
11. **Known Limitations:** `pdfrx` `2.4.8` `encodePdf()` buffers each generated output PDF's bytes in memory prior to disk write and does not retain/merge cross-part `/Info` metadata or bookmark trees; `split_pdf` UI strings are English-only pending the Phase 10 localization pass.

---

## 15. Phase 10.6 — Compress PDF (`pdf-compress`)

### Architecture & Compression Engine
1. **Compression Architecture:** Opens from `/tools/pdf-compress` via `ToolDetailScreen` -> `ToolWorkspaceDispatcher` -> `CompressPdfWorkspace`, built on Phase 10.1 (`PdfRepository`, `PdfFileService`, `PdfValidationService`, `PdfProcessingService`).
2. **Selected Compression Engine:** Combines `pdfrx` (`2.4.8`) / `pdfrx_engine` (`0.4.7`), `pdfium_dart` (`0.2.5`) executed on PDFium's dedicated `PdfrxEntryFunctions.instance.compute` worker isolate, `ffi` (`2.2.0`), and `package:image` (`4.13.1`) inside `Isolate.run`.
3. **Lossless vs Lossy Operations:**
   - **Lossless Structural Rewrite:** `FPDF_SaveAsCopy(..., FPDF_NO_INCREMENTAL)` drops incremental append revisions and unreferenced objects (including stale replaced image streams) while preserving `/Info` metadata, bookmarks, hyperlinks, annotations, fonts, vector graphics, and searchable text. Turning off **Preserve Document Metadata** re-imports pages cleanly via `PdfDocument.createNew` (`FPDF_ImportPagesByIndex`) to drop document-level `/Info` tags and outlines.
   - **Lossy Embedded Image Recompression:** Scans `FPDF_PAGEOBJ_IMAGE` objects via `FPDFImageObj_GetImageMetadata` and `FPDFPageObj_GetMatrix`, skips transparent/SMask images (`FPDFPageObj_HasTransparency != 0`) and tiny icons (`< 48 px`), extracts one bitmap at a time (`FPDFImageObj_GetBitmap`), downsamples only when exceeding rendered DPI bounds, optionally converts to grayscale (`img.grayscale`), encodes JPEG via `image`, and replaces the stream inline via `FPDFImageObj_LoadJpegFileInline` + `FPDFPageObj_SetMatrix` + `FPDFPage_GenerateContent` **only when genuinely smaller** than `FPDFImageObj_GetImageDataRaw` (or within 5% for explicit grayscale).
4. **Compression Presets (`CompressionPreset`):**
   - `low`: High Quality (`300 DPI`, JPEG `90`, avoids re-encoding already-compact images)
   - `medium` (Recommended): Balanced (`150 DPI`, JPEG `75`)
   - `high`: Smallest File (`96 DPI`, JPEG `55`, displays soft-photo quality warning)
5. **Content Preservation:** Never rasterizes whole pages into flat images; preserves searchable text, vector paths, embedded fonts, page dimensions, rotations, page order, links, and annotations when metadata preservation is enabled.
6. **Compression Calculations:** Uses real on-disk byte counts (`savingsBytes = originalSizeBytes - compressedSizeBytes`, `reductionPercentage = (savingsBytes / originalSizeBytes) * 100`). When `compressedSizeBytes >= originalSizeBytes`, displays a clear warning and offers `discardLargerOutput` rather than recording false savings.
7. **Output File Handling:** Saves collision-safe outputs under `techhub_pdf_outputs/compress_pdf/TechHub_Compressed_YYYYMMDD_HHMMSS.pdf` (or custom name) via staging + post-write validation (`inspectDocument` verifying matching page count), never overwriting the source PDF.
8. **Performance & Licensing:** Processes one image bitmap at a time and disposes native buffers/handles in `finally`; all packages (`pdfrx`, `pdfium_dart`, `image`, `ffi`) use permissive BSD/MIT/Apache licensing.
9. **Known Limitations:** Transparent/SMask images, images nested inside Form XObjects, font subsetting, and JBIG2/JB2 optimization are not modified by PDFium C APIs; `encodePdf()` buffers the saved PDF copy in memory; UI strings are English-only pending the Phase 10 localization pass.




