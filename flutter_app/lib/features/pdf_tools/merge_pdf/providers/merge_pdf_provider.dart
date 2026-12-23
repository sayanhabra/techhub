import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/pdf_tools/core/enums/pdf_processing_status.dart';
import 'package:techhub_app/features/pdf_tools/core/exceptions/pdf_processing_exception.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_processing_progress.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_processing_service.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/data/merge_pdf_executor.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/data/merge_pdf_service.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/domain/models/merge_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/domain/models/merge_pdf_document_model.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/domain/models/merge_pdf_result_model.dart';
import 'package:techhub_app/features/pdf_tools/providers/pdf_providers.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_size_utils.dart';

typedef ShareMergedPdfFn =
    Future<ShareResult> Function(String filePath, {String? text});

final mergePdfShareProvider = Provider<ShareMergedPdfFn>((ref) {
  return (filePath, {String? text}) {
    return SharePlus.instance.share(
      ShareParams(files: [XFile(filePath)], text: text),
    );
  };
});

final mergePdfServiceProvider = Provider<MergePdfService>((ref) {
  return MergePdfService(
    pdfRepository: ref.watch(pdfRepositoryProvider),
    pdfFileService: ref.watch(pdfFileServiceProvider),
  );
});

enum MergePdfShareOutcome { success, cancelled, failed }

@immutable
class MergePdfState {
  const MergePdfState({
    this.documents = const [],
    this.rejectedFiles = const [],
    this.duplicateSkippedNames = const [],
    this.config = const MergePdfConfig(),
    this.isPicking = false,
    this.isMerging = false,
    this.isFinalizingWrite = false,
    this.isSharing = false,
    this.progress,
    this.result,
    this.error,
  });

  final List<MergePdfDocumentModel> documents;
  final List<MergePdfRejectedFile> rejectedFiles;
  final List<String> duplicateSkippedNames;
  final MergePdfConfig config;
  final bool isPicking;
  final bool isMerging;
  final bool isFinalizingWrite;
  final bool isSharing;
  final PdfProcessingProgress? progress;
  final MergePdfResultModel? result;
  final PdfProcessingException? error;

  int get documentCount => documents.length;

  int get totalPageCount =>
      documents.fold<int>(0, (sum, doc) => sum + doc.pageCount);

  int get totalInputBytes =>
      documents.fold<int>(0, (sum, doc) => sum + doc.fileSizeBytes);

  bool get hasLockedDocuments => documents.any((d) => d.needsPassword);

  bool get canMerge =>
      documents.length >= 2 &&
      !hasLockedDocuments &&
      documents.every((d) => d.isValid) &&
      !isPicking &&
      !isMerging;

  bool get hasResult => result != null;

  MergePdfState copyWith({
    List<MergePdfDocumentModel>? documents,
    List<MergePdfRejectedFile>? rejectedFiles,
    List<String>? duplicateSkippedNames,
    MergePdfConfig? config,
    bool? isPicking,
    bool? isMerging,
    bool? isFinalizingWrite,
    bool? isSharing,
    PdfProcessingProgress? progress,
    bool clearProgress = false,
    MergePdfResultModel? result,
    bool clearResult = false,
    PdfProcessingException? error,
    bool clearError = false,
  }) {
    return MergePdfState(
      documents: documents ?? this.documents,
      rejectedFiles: rejectedFiles ?? this.rejectedFiles,
      duplicateSkippedNames:
          duplicateSkippedNames ?? this.duplicateSkippedNames,
      config: config ?? this.config,
      isPicking: isPicking ?? this.isPicking,
      isMerging: isMerging ?? this.isMerging,
      isFinalizingWrite: isFinalizingWrite ?? this.isFinalizingWrite,
      isSharing: isSharing ?? this.isSharing,
      progress: clearProgress ? null : (progress ?? this.progress),
      result: clearResult ? null : (result ?? this.result),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Manages selected PDFs, per-file validation & password unlock, drag-and-drop
/// ordering, sequential native assembly, output sharing, and history recording.
class MergePdfController extends Notifier<MergePdfState> {
  static const int _maxCachedThumbnails = 20;

  final Map<String, String> _passwordsById = {};
  int _idCounter = 0;
  Future<void> _thumbnailQueue = Future<void>.value();
  StreamSubscription<PdfProcessingProgress>? _progressSub;
  PdfOperationTask? _activeTask;

  @override
  MergePdfState build() {
    ref.onDispose(() {
      _progressSub?.cancel();
      _activeTask?.cancel();
      _passwordsById.clear();
    });
    return const MergePdfState();
  }

  String _nextDocumentId() {
    _idCounter++;
    return 'merge_pdf_${_idCounter}_${DateTime.now().microsecondsSinceEpoch}';
  }

  String _canonicalPath(String rawPath) {
    final trimmed = rawPath.trim();
    if (Platform.isWindows) {
      return trimmed.toLowerCase();
    }
    return trimmed;
  }

  String? passwordForDocument(String docId) => _passwordsById[docId];

  Future<void> addPdfs() async {
    if (state.isPicking || state.isMerging) return;
    state = state.copyWith(
      isPicking: true,
      clearError: true,
      rejectedFiles: const [],
      duplicateSkippedNames: const [],
    );

    try {
      final picked = await ref
          .read(pdfRepositoryProvider)
          .pickPdfFiles(allowMultiple: true);
      if (!ref.mounted) return;
      if (picked.isEmpty) {
        state = state.copyWith(isPicking: false);
        return;
      }

      final service = ref.read(mergePdfServiceProvider);
      final existingKeys = state.documents
          .map((d) => _canonicalPath(d.filePath))
          .toSet();
      final added = <MergePdfDocumentModel>[];
      final rejected = <MergePdfRejectedFile>[];
      final duplicates = <String>[];

      for (final file in picked) {
        final key = _canonicalPath(file.path);
        if (existingKeys.contains(key)) {
          duplicates.add(file.name);
          continue;
        }
        existingKeys.add(key);

        try {
          final model = await service.inspectCandidatePdf(file.path);
          if (!ref.mounted) return;
          added.add(
            MergePdfDocumentModel(
              id: _nextDocumentId(),
              document: model,
              needsPassword: false,
              isUnlocked: true,
              isLoadingThumbnail: true,
            ),
          );
        } catch (error, stackTrace) {
          final mapped = PdfProcessingException.fromError(
            error,
            stackTrace: stackTrace,
          );
          if (mapped.code == PdfErrorCode.passwordRequired) {
            try {
              final lockedModel = await service.inspectLockedMetadata(
                file.path,
              );
              if (!ref.mounted) return;
              added.add(
                MergePdfDocumentModel(
                  id: _nextDocumentId(),
                  document: lockedModel,
                  needsPassword: true,
                  isUnlocked: false,
                ),
              );
            } catch (metaError, metaStack) {
              final metaMapped = PdfProcessingException.fromError(
                metaError,
                stackTrace: metaStack,
              );
              rejected.add(
                MergePdfRejectedFile(
                  fileName: file.name,
                  reason: metaMapped.userMessage,
                ),
              );
            }
          } else {
            rejected.add(
              MergePdfRejectedFile(
                fileName: file.name,
                reason: mapped.userMessage,
              ),
            );
          }
        }
      }

      if (!ref.mounted) return;
      final nextDocuments = [...state.documents, ...added];
      state = state.copyWith(
        isPicking: false,
        documents: nextDocuments,
        rejectedFiles: rejected,
        duplicateSkippedNames: duplicates,
        clearResult: added.isNotEmpty,
      );

      for (final doc in added) {
        if (!doc.needsPassword) {
          _scheduleThumbnail(doc.id, doc.filePath);
        }
      }
    } catch (error, stackTrace) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isPicking: false,
        error: PdfProcessingException.fromError(error, stackTrace: stackTrace),
      );
    }
  }

  /// Attempts to unlock a password-protected document in the merge queue.
  Future<bool> unlockDocument(String docId, String password) async {
    final index = state.documents.indexWhere((d) => d.id == docId);
    if (index < 0 || state.isMerging) return false;
    final current = state.documents[index];

    try {
      final inspected = await ref
          .read(mergePdfServiceProvider)
          .inspectCandidatePdf(current.filePath, password: password);
      if (!ref.mounted) return false;

      _passwordsById[docId] = password;
      final updated = [
        for (final doc in state.documents)
          doc.id == docId
              ? doc.copyWith(
                  document: inspected,
                  needsPassword: false,
                  isUnlocked: true,
                  clearPasswordError: true,
                  isLoadingThumbnail: true,
                )
              : doc,
      ];
      state = state.copyWith(documents: updated, clearError: true);
      _scheduleThumbnail(docId, inspected.filePath, password: password);
      return true;
    } catch (error, stackTrace) {
      if (!ref.mounted) return false;
      final mapped = PdfProcessingException.fromError(
        error,
        stackTrace: stackTrace,
        hasSuppliedPassword: password.isNotEmpty,
      );
      final updated = [
        for (final doc in state.documents)
          doc.id == docId
              ? doc.copyWith(passwordError: mapped.userMessage)
              : doc,
      ];
      state = state.copyWith(documents: updated);
      return false;
    }
  }

  void _scheduleThumbnail(String docId, String filePath, {String? password}) {
    _thumbnailQueue = _thumbnailQueue.then((_) async {
      if (!ref.mounted) return;
      if (!state.documents.any((d) => d.id == docId)) return;

      final bytes = await ref
          .read(mergePdfServiceProvider)
          .renderFirstPageThumbnail(filePath: filePath, password: password);
      if (!ref.mounted) return;

      final updated = <MergePdfDocumentModel>[];
      var cachedThumbCount = 0;
      for (final doc in state.documents) {
        if (doc.id == docId) {
          updated.add(
            doc.copyWith(thumbnailBytes: bytes, isLoadingThumbnail: false),
          );
          if (bytes != null) cachedThumbCount++;
        } else {
          if (doc.thumbnailBytes != null) {
            cachedThumbCount++;
          }
          updated.add(doc);
        }
      }

      // Evict older thumbnails beyond cap to keep memory bounded on huge queues.
      if (cachedThumbCount > _maxCachedThumbnails) {
        var excess = cachedThumbCount - _maxCachedThumbnails;
        for (var i = 0; i < updated.length && excess > 0; i++) {
          if (updated[i].id != docId && updated[i].thumbnailBytes != null) {
            updated[i] = updated[i].copyWith(clearThumbnail: true);
            excess--;
          }
        }
      }

      state = state.copyWith(documents: updated);
    });
  }

  void reorderDocuments(int oldIndex, int newIndex) {
    if (state.isMerging) return;
    if (oldIndex < 0 ||
        oldIndex >= state.documents.length ||
        newIndex < 0 ||
        newIndex >= state.documents.length ||
        oldIndex == newIndex) {
      return;
    }

    final list = List<MergePdfDocumentModel>.from(state.documents);
    final moved = list.removeAt(oldIndex);
    list.insert(newIndex, moved);
    state = state.copyWith(
      documents: list,
      clearResult: true,
      clearError: true,
    );
  }

  void removeDocument(String docId) {
    if (state.isMerging) return;
    _passwordsById.remove(docId);
    final remaining = state.documents
        .where((d) => d.id != docId)
        .toList(growable: false);
    state = state.copyWith(
      documents: remaining,
      clearResult: true,
      clearError: true,
    );
  }

  void clearAllDocuments() {
    if (state.isMerging) return;
    _passwordsById.clear();
    state = const MergePdfState();
  }

  void dismissNotices() {
    if (state.rejectedFiles.isEmpty && state.duplicateSkippedNames.isEmpty) {
      return;
    }
    state = state.copyWith(
      rejectedFiles: const [],
      duplicateSkippedNames: const [],
    );
  }

  void updateOutputFileName(String outputFileName) {
    if (state.isMerging) return;
    state = state.copyWith(
      config: state.config.copyWith(outputFileName: outputFileName),
      clearError: true,
    );
  }

  Future<void> mergePdfs({required String toolName}) async {
    if (!state.canMerge) return;

    await _progressSub?.cancel();
    final orderedInputs = state.documents
        .map(
          (doc) => MergePdfInput(
            filePath: doc.filePath,
            fileName: doc.fileName,
            expectedPageCount: doc.pageCount,
            password: _passwordsById[doc.id],
          ),
        )
        .toList(growable: false);

    final service = ref.read(mergePdfServiceProvider);
    final bundle = service.startMerge(
      inputs: orderedInputs,
      config: state.config,
    );
    _activeTask = bundle.task;

    state = state.copyWith(
      isMerging: true,
      isFinalizingWrite: false,
      progress: PdfProcessingProgress(
        operationId: bundle.task.operationId,
        progress: 0.05,
        totalSteps: orderedInputs.length,
        completedSteps: 0,
        status: PdfProcessingStatus.validating,
        statusMessage: 'Validating input PDF files...',
      ),
      clearResult: true,
      clearError: true,
    );

    _progressSub = bundle.task.progressStream.listen((p) {
      if (!ref.mounted) return;
      final finalizing =
          p.progress >= 0.88 && p.status == PdfProcessingStatus.processing;
      state = state.copyWith(progress: p, isFinalizingWrite: finalizing);
    });

    final res = await bundle.task.result;
    await _progressSub?.cancel();
    _progressSub = null;
    _activeTask = null;

    if (!ref.mounted) return;
    if (res.isSuccess) {
      final detailed = await bundle.getMergeOutput();
      if (!ref.mounted) return;
      final recordedResult = detailed?.durationMs == 0
          ? MergePdfResultModel(
              outputFilePath: detailed!.outputFilePath,
              outputFileName: detailed.outputFileName,
              outputFileSizeBytes: detailed.outputFileSizeBytes,
              mergedPageCount: detailed.mergedPageCount,
              sourceDocumentCount: detailed.sourceDocumentCount,
              sourceFileNames: detailed.sourceFileNames,
              durationMs: res.durationMs,
              outputDirectoryPath: detailed.outputDirectoryPath,
            )
          : detailed;

      state = state.copyWith(
        isMerging: false,
        isFinalizingWrite: false,
        result: recordedResult,
        clearError: true,
      );

      if (recordedResult != null) {
        await ref
            .read(historyControllerProvider.notifier)
            .recordSuccess(
              slug: MergePdfExecutor.toolSlug,
              toolName: toolName,
              summary:
                  '${recordedResult.sourceDocumentCount} PDFs • ${recordedResult.mergedPageCount} pages → ${recordedResult.outputFileName} (${PdfSizeUtils.formatBytes(recordedResult.outputFileSizeBytes)})',
              durationMs: res.durationMs,
            );
      }
    } else {
      state = state.copyWith(
        isMerging: false,
        isFinalizingWrite: false,
        error: PdfProcessingException(
          code: res.errorCode ?? PdfErrorCode.processingFailed,
          userMessage: res.errorMessage ?? 'Unable to merge selected PDFs.',
        ),
      );
    }
  }

  void cancelMerge() {
    if (!state.isMerging || state.isFinalizingWrite) return;
    _activeTask?.cancel();
  }

  Future<MergePdfShareOutcome> shareMergedPdf() async {
    final out = state.result;
    if (out == null || state.isSharing) return MergePdfShareOutcome.failed;

    final file = File(out.outputFilePath);
    if (!await file.exists()) {
      state = state.copyWith(
        error: PdfProcessingException.fileNotFound(
          'Merged PDF file is no longer available.',
        ),
      );
      return MergePdfShareOutcome.failed;
    }

    state = state.copyWith(isSharing: true);
    try {
      final shareResult = await ref.read(mergePdfShareProvider)(
        out.outputFilePath,
        text: out.outputFileName,
      );
      if (ref.mounted) {
        state = state.copyWith(isSharing: false);
      }
      return switch (shareResult.status) {
        ShareResultStatus.success => MergePdfShareOutcome.success,
        ShareResultStatus.dismissed => MergePdfShareOutcome.cancelled,
        ShareResultStatus.unavailable => MergePdfShareOutcome.failed,
      };
    } catch (_) {
      if (ref.mounted) {
        state = state.copyWith(isSharing: false);
      }
      return MergePdfShareOutcome.failed;
    }
  }

  void mergeMore() {
    if (state.isMerging) return;
    _passwordsById.clear();
    state = const MergePdfState();
  }

  void clearError() {
    if (state.error == null) return;
    state = state.copyWith(clearError: true);
  }
}

final mergePdfControllerProvider =
    NotifierProvider<MergePdfController, MergePdfState>(MergePdfController.new);
