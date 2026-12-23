import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/pdf_tools/core/enums/pdf_processing_status.dart';
import 'package:techhub_app/features/pdf_tools/core/exceptions/pdf_processing_exception.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_document_model.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_processing_progress.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_processing_service.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/data/pdf_to_images_executor.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/data/pdf_to_images_service.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/domain/models/converted_image_model.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/domain/models/pdf_page_selection_model.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/domain/models/pdf_to_images_config.dart';
import 'package:techhub_app/features/pdf_tools/providers/pdf_providers.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tools_providers.dart';

typedef SharePdfImagesFn =
    Future<ShareResult> Function(List<String> filePaths, {String? text});

final pdfToImagesShareProvider = Provider<SharePdfImagesFn>((ref) {
  return (filePaths, {String? text}) {
    return SharePlus.instance.share(
      ShareParams(
        files: filePaths.map(XFile.new).toList(growable: false),
        text: text,
      ),
    );
  };
});

final pdfToImagesServiceProvider = Provider<PdfToImagesService>((ref) {
  return PdfToImagesService(
    pdfRepository: ref.watch(pdfRepositoryProvider),
    pdfFileService: ref.watch(pdfFileServiceProvider),
  );
});

enum PdfToImagesShareOutcome { success, cancelled, failed }

@immutable
class PdfToImagesState {
  const PdfToImagesState({
    this.document,
    this.pages = const [],
    this.thumbnails = const {},
    this.loadingThumbnails = const {},
    this.config = const PdfToImagesConfig(),
    this.rangeError,
    this.isPicking = false,
    this.isConverting = false,
    this.isExporting = false,
    this.needsPassword = false,
    this.progress,
    this.convertedImages = const [],
    this.outputSessionDirectory,
    this.totalOutputBytes = 0,
    this.durationMs = 0,
    this.error,
  });

  final PdfDocumentModel? document;
  final List<PdfPageSelectionModel> pages;
  final Map<int, Uint8List> thumbnails;
  final Set<int> loadingThumbnails;
  final PdfToImagesConfig config;
  final String? rangeError;
  final bool isPicking;
  final bool isConverting;
  final bool isExporting;
  final bool needsPassword;
  final PdfProcessingProgress? progress;
  final List<ConvertedImageModel> convertedImages;
  final String? outputSessionDirectory;
  final int totalOutputBytes;
  final int durationMs;
  final PdfProcessingException? error;

  List<int> get resolvedTargetPageNumbers {
    final doc = document;
    if (doc == null) return const [];
    switch (config.pageMode) {
      case PdfToImagesPageMode.allPages:
        return List<int>.generate(doc.pageCount, (i) => i + 1, growable: false);
      case PdfToImagesPageMode.selectedPages:
        return pages
            .where((p) => p.isSelected)
            .map((p) => p.pageNumber)
            .toList(growable: false);
      case PdfToImagesPageMode.customRange:
        final parsed = PdfPageRangeParser.parse(
          config.customRangeInput,
          doc.pageCount,
        );
        return parsed.isValid ? parsed.pageNumbers : const [];
    }
  }

  int get selectedPageCount => resolvedTargetPageNumbers.length;

  bool get canConvert =>
      document != null &&
      selectedPageCount > 0 &&
      !isPicking &&
      !isConverting &&
      rangeError == null;

  bool get hasResults => convertedImages.isNotEmpty;

  PdfToImagesState copyWith({
    PdfDocumentModel? document,
    bool clearDocument = false,
    List<PdfPageSelectionModel>? pages,
    Map<int, Uint8List>? thumbnails,
    Set<int>? loadingThumbnails,
    PdfToImagesConfig? config,
    String? rangeError,
    bool clearRangeError = false,
    bool? isPicking,
    bool? isConverting,
    bool? isExporting,
    bool? needsPassword,
    PdfProcessingProgress? progress,
    bool clearProgress = false,
    List<ConvertedImageModel>? convertedImages,
    String? outputSessionDirectory,
    bool clearOutputSessionDirectory = false,
    int? totalOutputBytes,
    int? durationMs,
    PdfProcessingException? error,
    bool clearError = false,
  }) {
    return PdfToImagesState(
      document: clearDocument ? null : (document ?? this.document),
      pages: pages ?? this.pages,
      thumbnails: thumbnails ?? this.thumbnails,
      loadingThumbnails: loadingThumbnails ?? this.loadingThumbnails,
      config: config ?? this.config,
      rangeError: clearRangeError ? null : (rangeError ?? this.rangeError),
      isPicking: isPicking ?? this.isPicking,
      isConverting: isConverting ?? this.isConverting,
      isExporting: isExporting ?? this.isExporting,
      needsPassword: needsPassword ?? this.needsPassword,
      progress: clearProgress ? null : (progress ?? this.progress),
      convertedImages: convertedImages ?? this.convertedImages,
      outputSessionDirectory: clearOutputSessionDirectory
          ? null
          : (outputSessionDirectory ?? this.outputSessionDirectory),
      totalOutputBytes: totalOutputBytes ?? this.totalOutputBytes,
      durationMs: durationMs ?? this.durationMs,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Manages PDF selection, validation, password unlock, lazy LRU thumbnails,
/// page selection/ranges, sequential rendering, and gallery/share export.
class PdfToImagesController extends Notifier<PdfToImagesState> {
  static const int _maxCachedThumbnails = 28;

  PdfDocument? _previewDocument;
  String? _pendingPasswordPath;
  String? _unlockedPassword;
  Future<void> _thumbnailQueue = Future<void>.value();
  StreamSubscription<PdfProcessingProgress>? _progressSub;
  PdfOperationTask? _activeTask;

  @override
  PdfToImagesState build() {
    ref.onDispose(() {
      _progressSub?.cancel();
      _activeTask?.cancel();
      _unlockedPassword = null;
      _pendingPasswordPath = null;
      _disposePreviewDocument();
    });
    return const PdfToImagesState();
  }

  void _disposePreviewDocument() {
    final doc = _previewDocument;
    _previewDocument = null;
    if (doc != null) {
      doc.dispose();
    }
  }

  Future<void> pickPdf() async {
    if (state.isPicking || state.isConverting) return;
    state = state.copyWith(isPicking: true, clearError: true);
    try {
      final picked = await ref
          .read(pdfRepositoryProvider)
          .pickPdfFiles(allowMultiple: false);
      if (!ref.mounted) return;
      if (picked.isEmpty) {
        state = state.copyWith(isPicking: false);
        return;
      }
      await loadPdfFromPath(picked.first.path);
    } catch (error, stackTrace) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isPicking: false,
        error: PdfProcessingException.fromError(error, stackTrace: stackTrace),
      );
    }
  }

  Future<void> loadPdfFromPath(String filePath, {String? password}) async {
    state = state.copyWith(isPicking: true, clearError: true);
    try {
      final repo = ref.read(pdfRepositoryProvider);
      final inspected = await repo.inspectDocument(
        filePath,
        password: password,
        includePageDetails: true,
      );
      if (!ref.mounted) return;

      _disposePreviewDocument();
      _previewDocument = await ref
          .read(pdfToImagesServiceProvider)
          .openDocumentForPreview(filePath, password: password);
      if (!ref.mounted) {
        _disposePreviewDocument();
        return;
      }

      _pendingPasswordPath = null;
      _unlockedPassword = password;

      final selections = inspected.pages
          .map((p) => PdfPageSelectionModel(page: p, isSelected: true))
          .toList(growable: false);

      state = state.copyWith(
        isPicking: false,
        needsPassword: false,
        document: inspected,
        pages: selections,
        thumbnails: const {},
        loadingThumbnails: const {},
        convertedImages: const [],
        clearOutputSessionDirectory: true,
        totalOutputBytes: 0,
        durationMs: 0,
        clearProgress: true,
        clearRangeError: true,
      );
    } catch (error, stackTrace) {
      if (!ref.mounted) return;
      final mapped = PdfProcessingException.fromError(
        error,
        stackTrace: stackTrace,
        hasSuppliedPassword: password != null && password.isNotEmpty,
      );
      final needsPwd =
          mapped.code == PdfErrorCode.passwordRequired ||
          mapped.code == PdfErrorCode.incorrectPassword;
      if (needsPwd) {
        _pendingPasswordPath = filePath;
      }
      state = state.copyWith(
        isPicking: false,
        needsPassword: needsPwd,
        error: mapped,
      );
    }
  }

  Future<void> unlockWithPassword(String password) async {
    final path = _pendingPasswordPath;
    if (path == null || path.trim().isEmpty) return;
    await loadPdfFromPath(path, password: password);
  }

  /// Lazily schedules rendering of one thumbnail with a bounded LRU cache (`<= 28`).
  void requestThumbnail(int pageNumber) {
    final previewDoc = _previewDocument;
    if (previewDoc == null ||
        state.thumbnails.containsKey(pageNumber) ||
        state.loadingThumbnails.contains(pageNumber)) {
      return;
    }

    state = state.copyWith(
      loadingThumbnails: {...state.loadingThumbnails, pageNumber},
    );

    _thumbnailQueue = _thumbnailQueue.then((_) async {
      if (!ref.mounted || _previewDocument != previewDoc) return;
      try {
        final bytes = await ref
            .read(pdfToImagesServiceProvider)
            .renderPageThumbnail(document: previewDoc, pageNumber: pageNumber);
        if (!ref.mounted || _previewDocument != previewDoc) return;

        final nextThumbs = Map<int, Uint8List>.from(state.thumbnails);
        if (bytes != null) {
          nextThumbs[pageNumber] = bytes;
          while (nextThumbs.length > _maxCachedThumbnails) {
            nextThumbs.remove(nextThumbs.keys.first);
          }
        }
        final nextLoading = Set<int>.from(state.loadingThumbnails)
          ..remove(pageNumber);
        state = state.copyWith(
          thumbnails: nextThumbs,
          loadingThumbnails: nextLoading,
        );
      } catch (_) {
        if (!ref.mounted) return;
        final nextLoading = Set<int>.from(state.loadingThumbnails)
          ..remove(pageNumber);
        state = state.copyWith(loadingThumbnails: nextLoading);
      }
    });
  }

  void togglePageSelection(int pageNumber) {
    if (state.isConverting) return;
    final updated = [
      for (final item in state.pages)
        item.pageNumber == pageNumber
            ? item.copyWith(isSelected: !item.isSelected)
            : item,
    ];
    state = state.copyWith(
      pages: updated,
      config: state.config.pageMode == PdfToImagesPageMode.selectedPages
          ? state.config
          : state.config.copyWith(pageMode: PdfToImagesPageMode.selectedPages),
      clearRangeError: true,
    );
  }

  void selectAllPages() {
    if (state.isConverting) return;
    final updated = [
      for (final item in state.pages) item.copyWith(isSelected: true),
    ];
    state = state.copyWith(
      pages: updated,
      config: state.config.pageMode == PdfToImagesPageMode.customRange
          ? state.config.copyWith(pageMode: PdfToImagesPageMode.selectedPages)
          : state.config,
      clearRangeError: true,
    );
  }

  void deselectAllPages() {
    if (state.isConverting) return;
    final updated = [
      for (final item in state.pages) item.copyWith(isSelected: false),
    ];
    state = state.copyWith(
      pages: updated,
      config: state.config.copyWith(
        pageMode: PdfToImagesPageMode.selectedPages,
      ),
      clearRangeError: true,
    );
  }

  void updateConfig(PdfToImagesConfig next) {
    if (state.isConverting) return;
    String? rangeErr;
    if (next.pageMode == PdfToImagesPageMode.customRange &&
        state.document != null) {
      final parsed = PdfPageRangeParser.parse(
        next.customRangeInput,
        state.document!.pageCount,
      );
      rangeErr = parsed.errorMessage;
    }
    state = state.copyWith(
      config: next,
      rangeError: rangeErr,
      clearRangeError: rangeErr == null,
      clearError: true,
    );
  }

  Future<void> convertPages({required String toolName}) async {
    final doc = state.document;
    if (doc == null || state.isConverting) return;

    if (state.config.pageMode == PdfToImagesPageMode.customRange) {
      final parsed = PdfPageRangeParser.parse(
        state.config.customRangeInput,
        doc.pageCount,
      );
      if (!parsed.isValid) {
        state = state.copyWith(rangeError: parsed.errorMessage);
        return;
      }
    }

    final targetPages = state.resolvedTargetPageNumbers;
    if (targetPages.isEmpty) {
      state = state.copyWith(
        error: PdfProcessingException.processingFailed(
          'Select at least one page before converting.',
        ),
      );
      return;
    }

    await _progressSub?.cancel();
    final service = ref.read(pdfToImagesServiceProvider);
    final bundle = service.startConversion(
      pdfPath: doc.filePath,
      pdfFileName: doc.fileName,
      selectedPageNumbers: targetPages,
      config: state.config,
      password: _unlockedPassword,
    );
    _activeTask = bundle.task;

    state = state.copyWith(
      isConverting: true,
      progress: PdfProcessingProgress(
        operationId: bundle.task.operationId,
        progress: 0.05,
        totalSteps: targetPages.length,
        completedSteps: 0,
        status: PdfProcessingStatus.validating,
        statusMessage: 'Validating PDF...',
      ),
      convertedImages: const [],
      clearOutputSessionDirectory: true,
      totalOutputBytes: 0,
      durationMs: 0,
      clearError: true,
    );

    _progressSub = bundle.task.progressStream.listen((p) {
      if (ref.mounted) {
        state = state.copyWith(progress: p);
      }
    });

    final res = await bundle.task.result;
    await _progressSub?.cancel();
    _progressSub = null;
    _activeTask = null;

    if (!ref.mounted) return;
    if (res.isSuccess) {
      final out = await bundle.getConversionOutput();
      if (!ref.mounted) return;
      final images = out?.images ?? const [];
      state = state.copyWith(
        isConverting: false,
        convertedImages: images,
        outputSessionDirectory: out?.sessionDirectoryPath,
        totalOutputBytes: out?.totalOutputBytes ?? 0,
        durationMs: res.durationMs,
        clearError: true,
      );

      await ref
          .read(historyControllerProvider.notifier)
          .recordSuccess(
            slug: PdfToImagesExecutor.toolSlug,
            toolName: toolName,
            summary:
                '${doc.fileName} • ${images.length} ${state.config.formatLabel} page(s)',
            durationMs: res.durationMs,
          );
    } else {
      state = state.copyWith(
        isConverting: false,
        error: PdfProcessingException(
          code: res.errorCode ?? PdfErrorCode.processingFailed,
          userMessage: res.errorMessage ?? 'Unable to convert PDF pages.',
        ),
      );
    }
  }

  void cancelConversion() {
    _activeTask?.cancel();
  }

  Future<ImageSaveResult?> saveImageToGallery(ConvertedImageModel image) async {
    if (state.isExporting) return null;
    state = state.copyWith(isExporting: true);
    try {
      final res = await ref
          .read(imageExportServiceProvider)
          .saveCompressedImage(
            filePath: image.outputFilePath,
            suggestedFileName: image.outputFileName,
          );
      if (ref.mounted) {
        state = state.copyWith(isExporting: false);
      }
      return res;
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(isExporting: false);
      }
      return ImageSaveFailure(
        type: ImageSaveErrorType.saveFailed,
        detail: error.toString(),
      );
    }
  }

  Future<({int saved, int failed})> saveAllToGallery() async {
    if (state.isExporting || state.convertedImages.isEmpty) {
      return (saved: 0, failed: 0);
    }
    state = state.copyWith(isExporting: true);
    var saved = 0;
    var failed = 0;
    final exporter = ref.read(imageExportServiceProvider);
    for (final img in state.convertedImages) {
      final res = await exporter.saveCompressedImage(
        filePath: img.outputFilePath,
        suggestedFileName: img.outputFileName,
      );
      if (res is ImageSaveSuccess) {
        saved++;
      } else {
        failed++;
      }
    }
    if (ref.mounted) {
      state = state.copyWith(isExporting: false);
    }
    return (saved: saved, failed: failed);
  }

  Future<PdfToImagesShareOutcome> shareImages(
    List<ConvertedImageModel> targets, {
    String? subjectText,
  }) async {
    if (targets.isEmpty || state.isExporting) {
      return PdfToImagesShareOutcome.failed;
    }
    state = state.copyWith(isExporting: true);
    try {
      final res = await ref.read(pdfToImagesShareProvider)(
        targets.map((e) => e.outputFilePath).toList(growable: false),
        text: subjectText,
      );
      if (ref.mounted) {
        state = state.copyWith(isExporting: false);
      }
      return switch (res.status) {
        ShareResultStatus.success => PdfToImagesShareOutcome.success,
        ShareResultStatus.dismissed => PdfToImagesShareOutcome.cancelled,
        ShareResultStatus.unavailable => PdfToImagesShareOutcome.failed,
      };
    } catch (_) {
      if (ref.mounted) {
        state = state.copyWith(isExporting: false);
      }
      return PdfToImagesShareOutcome.failed;
    }
  }

  void clearPdf() {
    if (state.isConverting) return;
    _unlockedPassword = null;
    _pendingPasswordPath = null;
    _disposePreviewDocument();
    state = const PdfToImagesState();
  }

  void clearError() {
    if (state.error == null) return;
    state = state.copyWith(clearError: true);
  }
}

final pdfToImagesControllerProvider =
    NotifierProvider<PdfToImagesController, PdfToImagesState>(
      PdfToImagesController.new,
    );
