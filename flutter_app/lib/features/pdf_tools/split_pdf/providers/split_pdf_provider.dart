import 'dart:async';
import 'dart:io';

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
import 'package:techhub_app/features/pdf_tools/providers/pdf_providers.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/data/split_pdf_executor.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/data/split_pdf_service.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_mode.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_output_item.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_result_model.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_size_utils.dart';

typedef ShareSplitPdfsFn =
    Future<ShareResult> Function(List<String> filePaths, {String? text});

final splitPdfShareProvider = Provider<ShareSplitPdfsFn>((ref) {
  return (filePaths, {String? text}) {
    return SharePlus.instance.share(
      ShareParams(
        files: filePaths.map(XFile.new).toList(growable: false),
        text: text,
      ),
    );
  };
});

final splitPdfServiceProvider = Provider<SplitPdfService>((ref) {
  return SplitPdfService(
    pdfRepository: ref.watch(pdfRepositoryProvider),
    pdfFileService: ref.watch(pdfFileServiceProvider),
  );
});

enum SplitPdfShareOutcome { success, cancelled, failed }

@immutable
class SplitPdfState {
  const SplitPdfState({
    this.document,
    this.thumbnails = const {},
    this.loadingThumbnails = const {},
    this.config = const SplitPdfConfig(),
    this.isPicking = false,
    this.isSplitting = false,
    this.isFinalizingPart = false,
    this.isSharing = false,
    this.needsPassword = false,
    this.progress,
    this.result,
    this.error,
  });

  final PdfDocumentModel? document;
  final Map<int, Uint8List> thumbnails;
  final Set<int> loadingThumbnails;
  final SplitPdfConfig config;
  final bool isPicking;
  final bool isSplitting;
  final bool isFinalizingPart;
  final bool isSharing;
  final bool needsPassword;
  final PdfProcessingProgress? progress;
  final SplitPdfResultModel? result;
  final PdfProcessingException? error;

  SplitPdfPlan? get plan {
    final doc = document;
    if (doc == null) return null;
    return config.buildPlan(doc.pageCount);
  }

  int get expectedOutputCount => plan?.groups.length ?? 0;

  bool get canSplit {
    final p = plan;
    return document != null &&
        document!.pageCount > 0 &&
        p != null &&
        p.isValid &&
        !isPicking &&
        !isSplitting;
  }

  bool get hasResult => result != null && result!.outputs.isNotEmpty;

  SplitPdfState copyWith({
    PdfDocumentModel? document,
    bool clearDocument = false,
    Map<int, Uint8List>? thumbnails,
    Set<int>? loadingThumbnails,
    SplitPdfConfig? config,
    bool? isPicking,
    bool? isSplitting,
    bool? isFinalizingPart,
    bool? isSharing,
    bool? needsPassword,
    PdfProcessingProgress? progress,
    bool clearProgress = false,
    SplitPdfResultModel? result,
    bool clearResult = false,
    PdfProcessingException? error,
    bool clearError = false,
  }) {
    return SplitPdfState(
      document: clearDocument ? null : (document ?? this.document),
      thumbnails: thumbnails ?? this.thumbnails,
      loadingThumbnails: loadingThumbnails ?? this.loadingThumbnails,
      config: config ?? this.config,
      isPicking: isPicking ?? this.isPicking,
      isSplitting: isSplitting ?? this.isSplitting,
      isFinalizingPart: isFinalizingPart ?? this.isFinalizingPart,
      isSharing: isSharing ?? this.isSharing,
      needsPassword: needsPassword ?? this.needsPassword,
      progress: clearProgress ? null : (progress ?? this.progress),
      result: clearResult ? null : (result ?? this.result),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Manages source PDF selection, password unlock, lazy page thumbnails, split
/// configuration/range groups, sequential native output creation, rename/share,
/// and History logging.
class SplitPdfController extends Notifier<SplitPdfState> {
  static const int _maxCachedThumbnails = 28;

  PdfDocument? _previewDocument;
  String? _pendingPasswordPath;
  String? _unlockedPassword;
  int _rangeIdCounter = 1;
  Future<void> _thumbnailQueue = Future<void>.value();
  StreamSubscription<PdfProcessingProgress>? _progressSub;
  PdfOperationTask? _activeTask;

  @override
  SplitPdfState build() {
    ref.onDispose(() {
      _progressSub?.cancel();
      _activeTask?.cancel();
      _unlockedPassword = null;
      _pendingPasswordPath = null;
      _disposePreviewDocument();
    });
    return const SplitPdfState();
  }

  String? get unlockedPassword => _unlockedPassword;

  void _disposePreviewDocument() {
    final doc = _previewDocument;
    _previewDocument = null;
    if (doc != null) {
      doc.dispose();
    }
  }

  Future<void> pickPdf() async {
    if (state.isPicking || state.isSplitting) return;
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
      if (inspected.pageCount <= 0) {
        throw PdfProcessingException.corruptedPdf(
          'Selected PDF contains zero pages.',
        );
      }

      _disposePreviewDocument();
      _previewDocument = await ref
          .read(splitPdfServiceProvider)
          .openDocumentForPreview(filePath, password: password);
      if (!ref.mounted) {
        _disposePreviewDocument();
        return;
      }

      _pendingPasswordPath = null;
      _unlockedPassword = password;

      // Default to selecting page 1 (or 1-half) sensibly while keeping mode safe.
      final defaultFixed = inspected.pageCount >= 4 ? 2 : 1;
      final defaultRangeEnd = inspected.pageCount >= 2 ? 2 : 1;
      _rangeIdCounter = 1;

      state = state.copyWith(
        isPicking: false,
        needsPassword: false,
        document: inspected,
        thumbnails: const {},
        loadingThumbnails: const {},
        config: SplitPdfConfig(
          mode: state.config.mode,
          customRanges: [
            SplitPdfCustomRangeEntry(
              id: 'range_1',
              expression: '1-$defaultRangeEnd',
            ),
          ],
          fixedPagesPerFile: defaultFixed,
          selectedPageNumbers: const [],
          outputPrefix: state.config.outputPrefix,
        ),
        clearResult: true,
        clearProgress: true,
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
            .read(splitPdfServiceProvider)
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

  void setMode(SplitPdfMode mode) {
    if (state.isSplitting) return;
    state = state.copyWith(
      config: state.config.copyWith(mode: mode),
      clearError: true,
    );
  }

  void setOutputPrefix(String prefix) {
    if (state.isSplitting) return;
    state = state.copyWith(
      config: state.config.copyWith(outputPrefix: prefix),
      clearError: true,
    );
  }

  void setFixedPagesPerFile(int pagesPerFile) {
    if (state.isSplitting) return;
    state = state.copyWith(
      config: state.config.copyWith(fixedPagesPerFile: pagesPerFile),
      clearError: true,
    );
  }

  void addCustomRange() {
    if (state.isSplitting) return;
    _rangeIdCounter++;
    final updated = [
      ...state.config.customRanges,
      SplitPdfCustomRangeEntry(id: 'range_$_rangeIdCounter'),
    ];
    state = state.copyWith(
      config: state.config.copyWith(customRanges: updated),
      clearError: true,
    );
  }

  void updateCustomRange(String id, String expression) {
    if (state.isSplitting) return;
    final updated = [
      for (final r in state.config.customRanges)
        r.id == id ? r.copyWith(expression: expression) : r,
    ];
    state = state.copyWith(
      config: state.config.copyWith(customRanges: updated),
      clearError: true,
    );
  }

  void removeCustomRange(String id) {
    if (state.isSplitting || state.config.customRanges.length <= 1) return;
    final updated = state.config.customRanges
        .where((r) => r.id != id)
        .toList(growable: false);
    state = state.copyWith(
      config: state.config.copyWith(customRanges: updated),
      clearError: true,
    );
  }

  void toggleExtractPage(int pageNumber) {
    if (state.isSplitting) return;
    final set = state.config.selectedPageNumbers.toSet();
    if (!set.add(pageNumber)) {
      set.remove(pageNumber);
    }
    final sorted = set.toList()..sort();
    state = state.copyWith(
      config: state.config.copyWith(selectedPageNumbers: sorted),
      clearError: true,
    );
  }

  void selectAllExtractPages() {
    final doc = state.document;
    if (doc == null || state.isSplitting) return;
    final all = List<int>.generate(
      doc.pageCount,
      (i) => i + 1,
      growable: false,
    );
    state = state.copyWith(
      config: state.config.copyWith(selectedPageNumbers: all),
      clearError: true,
    );
  }

  void deselectAllExtractPages() {
    if (state.isSplitting) return;
    state = state.copyWith(
      config: state.config.copyWith(selectedPageNumbers: const []),
      clearError: true,
    );
  }

  Future<void> splitPdf({required String toolName}) async {
    final doc = state.document;
    if (doc == null || !state.canSplit) return;

    await _progressSub?.cancel();
    final service = ref.read(splitPdfServiceProvider);
    final bundle = service.startSplit(
      pdfPath: doc.filePath,
      pdfFileName: doc.fileName,
      totalPages: doc.pageCount,
      config: state.config,
      password: _unlockedPassword,
      onFinalizingPartChanged: (isFinalizing) {
        if (ref.mounted) {
          state = state.copyWith(isFinalizingPart: isFinalizing);
        }
      },
    );
    _activeTask = bundle.task;

    state = state.copyWith(
      isSplitting: true,
      isFinalizingPart: false,
      progress: PdfProcessingProgress(
        operationId: bundle.task.operationId,
        progress: 0.05,
        totalSteps: state.expectedOutputCount,
        completedSteps: 0,
        status: PdfProcessingStatus.validating,
        statusMessage: 'Validating PDF...',
      ),
      clearResult: true,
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
      final rawOut = await bundle.getSplitOutput();
      if (!ref.mounted) return;
      final out = rawOut?.copyWith(durationMs: res.durationMs);
      state = state.copyWith(
        isSplitting: false,
        isFinalizingPart: false,
        result: out,
        clearError: true,
      );

      if (out != null) {
        final namePreview = out.outputs
            .take(2)
            .map((e) => e.fileName)
            .join(', ');
        final moreTag = out.outputs.length > 2
            ? ' (+${out.outputs.length - 2} more)'
            : '';
        await ref
            .read(historyControllerProvider.notifier)
            .recordSuccess(
              slug: SplitPdfExecutor.toolSlug,
              toolName: toolName,
              summary:
                  '${out.sourceFileName} (${out.sourcePageCount}p) • ${out.mode.label} → ${out.outputs.length} PDF(s): $namePreview$moreTag (${PdfSizeUtils.formatBytes(out.totalOutputBytes)})',
              durationMs: res.durationMs,
            );
      }
    } else {
      state = state.copyWith(
        isSplitting: false,
        isFinalizingPart: false,
        error: PdfProcessingException(
          code: res.errorCode ?? PdfErrorCode.processingFailed,
          userMessage: res.errorMessage ?? 'Unable to split this PDF.',
        ),
      );
    }
  }

  void cancelSplit() {
    if (!state.isSplitting || state.isFinalizingPart) return;
    _activeTask?.cancel();
  }

  Future<bool> renameOutputFile(
    SplitPdfOutputItem target,
    String desiredName,
  ) async {
    final currentResult = state.result;
    if (currentResult == null || state.isSplitting) return false;

    try {
      final renamed = await ref
          .read(splitPdfServiceProvider)
          .renameOutputFile(
            sessionDirectoryPath: currentResult.sessionDirectoryPath,
            currentPath: target.filePath,
            desiredName: desiredName,
          );
      if (!ref.mounted) return false;
      final nextOutputs = [
        for (final item in currentResult.outputs)
          item.partNumber == target.partNumber &&
                  item.filePath == target.filePath
              ? item.copyWith(
                  filePath: renamed.path,
                  fileName: renamed.fileName,
                )
              : item,
      ];
      state = state.copyWith(
        result: currentResult.copyWith(outputs: nextOutputs),
        clearError: true,
      );
      return true;
    } catch (error, stackTrace) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        error: PdfProcessingException.fromError(error, stackTrace: stackTrace),
      );
      return false;
    }
  }

  Future<SplitPdfShareOutcome> shareOutputs(
    List<SplitPdfOutputItem> targets, {
    String? subjectText,
  }) async {
    if (targets.isEmpty || state.isSharing) return SplitPdfShareOutcome.failed;

    for (final item in targets) {
      if (!await File(item.filePath).exists()) {
        state = state.copyWith(
          error: PdfProcessingException.fileNotFound(
            'Output file missing: ${item.fileName}',
          ),
        );
        return SplitPdfShareOutcome.failed;
      }
    }

    state = state.copyWith(isSharing: true);
    try {
      final res = await ref.read(splitPdfShareProvider)(
        targets.map((e) => e.filePath).toList(growable: false),
        text: subjectText,
      );
      if (ref.mounted) {
        state = state.copyWith(isSharing: false);
      }
      return switch (res.status) {
        ShareResultStatus.success => SplitPdfShareOutcome.success,
        ShareResultStatus.dismissed => SplitPdfShareOutcome.cancelled,
        ShareResultStatus.unavailable => SplitPdfShareOutcome.failed,
      };
    } catch (_) {
      if (ref.mounted) {
        state = state.copyWith(isSharing: false);
      }
      return SplitPdfShareOutcome.failed;
    }
  }

  void clearPdf() {
    if (state.isSplitting) return;
    _unlockedPassword = null;
    _pendingPasswordPath = null;
    _disposePreviewDocument();
    state = const SplitPdfState();
  }

  void clearError() {
    if (state.error == null) return;
    state = state.copyWith(clearError: true);
  }
}

final splitPdfControllerProvider =
    NotifierProvider<SplitPdfController, SplitPdfState>(SplitPdfController.new);
