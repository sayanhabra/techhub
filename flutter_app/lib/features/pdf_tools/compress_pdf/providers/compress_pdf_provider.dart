import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/data/compress_pdf_executor.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/data/compress_pdf_service.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compress_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compress_pdf_result_model.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compression_preset.dart';
import 'package:techhub_app/features/pdf_tools/core/enums/pdf_processing_status.dart';
import 'package:techhub_app/features/pdf_tools/core/exceptions/pdf_processing_exception.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_document_model.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_processing_progress.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_processing_service.dart';
import 'package:techhub_app/features/pdf_tools/providers/pdf_providers.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_size_utils.dart';

typedef ShareCompressedPdfFn =
    Future<ShareResult> Function(String filePath, {String? text});

final compressPdfShareProvider = Provider<ShareCompressedPdfFn>((ref) {
  return (filePath, {String? text}) {
    return SharePlus.instance.share(
      ShareParams(files: [XFile(filePath)], text: text),
    );
  };
});

final compressPdfServiceProvider = Provider<CompressPdfService>((ref) {
  return CompressPdfService(
    pdfRepository: ref.watch(pdfRepositoryProvider),
    pdfFileService: ref.watch(pdfFileServiceProvider),
  );
});

enum CompressPdfShareOutcome { success, cancelled, failed }

enum CompressPdfSaveOutcome { success, cancelled, failed }

enum CompressPdfUiStatus {
  idle,
  validating,
  processing,
  completed,
  targetNotAchieved,
  failed,
  cancelled,
}

@immutable
class CompressPdfState {
  const CompressPdfState({
    this.document,
    this.config = const CompressPdfConfig(),
    this.isPicking = false,
    this.isCompressing = false,
    this.isFinalizingWrite = false,
    this.isSharing = false,
    this.isSaving = false,
    this.needsPassword = false,
    this.progress,
    this.result,
    this.discardNotice,
    this.error,
    this.status = CompressPdfUiStatus.idle,
  });

  final PdfDocumentModel? document;
  final CompressPdfConfig config;
  final bool isPicking;
  final bool isCompressing;
  final bool isFinalizingWrite;
  final bool isSharing;
  final bool isSaving;
  final bool needsPassword;
  final PdfProcessingProgress? progress;
  final CompressPdfResultModel? result;
  final String? discardNotice;
  final PdfProcessingException? error;
  final CompressPdfUiStatus status;

  bool get canCompress =>
      document != null &&
      document!.pageCount > 0 &&
      !isPicking &&
      !isCompressing;

  bool get hasResult => result != null;

  CompressPdfState copyWith({
    PdfDocumentModel? document,
    bool clearDocument = false,
    CompressPdfConfig? config,
    bool? isPicking,
    bool? isCompressing,
    bool? isFinalizingWrite,
    bool? isSharing,
    bool? isSaving,
    bool? needsPassword,
    PdfProcessingProgress? progress,
    bool clearProgress = false,
    CompressPdfResultModel? result,
    bool clearResult = false,
    String? discardNotice,
    bool clearDiscardNotice = false,
    PdfProcessingException? error,
    bool clearError = false,
    CompressPdfUiStatus? status,
  }) {
    return CompressPdfState(
      document: clearDocument ? null : (document ?? this.document),
      config: config ?? this.config,
      isPicking: isPicking ?? this.isPicking,
      isCompressing: isCompressing ?? this.isCompressing,
      isFinalizingWrite: isFinalizingWrite ?? this.isFinalizingWrite,
      isSharing: isSharing ?? this.isSharing,
      isSaving: isSaving ?? this.isSaving,
      needsPassword: needsPassword ?? this.needsPassword,
      progress: clearProgress ? null : (progress ?? this.progress),
      result: clearResult ? null : (result ?? this.result),
      discardNotice: clearDiscardNotice
          ? null
          : (discardNotice ?? this.discardNotice),
      error: clearError ? null : (error ?? this.error),
      status: status ?? this.status,
    );
  }
}

/// Manages source PDF validation, password unlock, compression presets/advanced
/// settings, progress/cancel, size comparison, output discard, share, and History.
class CompressPdfController extends Notifier<CompressPdfState> {
  String? _pendingPasswordPath;
  String? _unlockedPassword;
  StreamSubscription<PdfProcessingProgress>? _progressSub;
  PdfOperationTask? _activeTask;

  @override
  CompressPdfState build() {
    ref.onDispose(() {
      _progressSub?.cancel();
      _activeTask?.cancel();
      _unlockedPassword = null;
      _pendingPasswordPath = null;
    });
    return const CompressPdfState();
  }

  String? get unlockedPassword => _unlockedPassword;

  Future<void> pickPdf() async {
    if (state.isPicking || state.isCompressing) return;
    state = state.copyWith(
      isPicking: true,
      clearError: true,
      clearDiscardNotice: true,
    );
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
    state = state.copyWith(
      isPicking: true,
      status: CompressPdfUiStatus.validating,
      clearError: true,
      clearDiscardNotice: true,
    );
    try {
      final inspected = await ref
          .read(pdfRepositoryProvider)
          .inspectDocument(
            filePath,
            password: password,
            includePageDetails: false,
          );
      if (!ref.mounted) return;
      if (inspected.pageCount <= 0) {
        throw PdfProcessingException.corruptedPdf(
          'Selected PDF contains zero pages.',
        );
      }

      _pendingPasswordPath = null;
      _unlockedPassword = password;

      state = state.copyWith(
        isPicking: false,
        needsPassword: false,
        document: inspected,
        status: CompressPdfUiStatus.idle,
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

  void selectPreset(CompressionPreset preset) {
    if (state.isCompressing) return;
    state = state.copyWith(
      config: CompressPdfConfig.fromPreset(
        preset,
        colorMode: state.config.colorMode,
        preserveMetadata: state.config.preserveMetadata,
        outputFileName: state.config.outputFileName,
        customTargetSizeBytes: state.config.customTargetSizeBytes,
        customTargetSizeUnit: state.config.customTargetSizeUnit,
      ),
      clearError: true,
    );
  }

  void setCustomTargetSize({required int bytes}) {
    if (state.isCompressing) return;
    state = state.copyWith(
      config: state.config.copyWith(customTargetSizeBytes: bytes),
      clearError: true,
    );
  }

  void clearCustomTargetSize() {
    if (state.isCompressing) return;
    state = state.copyWith(
      config: state.config.copyWith(clearCustomTargetSize: true),
      clearError: true,
    );
  }

  void setCustomTargetSizeUnit(PdfTargetSizeUnit unit) {
    if (state.isCompressing) return;
    state = state.copyWith(
      config: state.config.copyWith(
        customTargetSizeUnit: unit,
      ),
      clearError: true,
    );
  }

  void updateConfig(CompressPdfConfig next) {
    if (state.isCompressing) return;
    state = state.copyWith(config: next, clearError: true);
  }

  Future<void> compressPdf({required String toolName}) async {
    final doc = state.document;
    if (doc == null || !state.canCompress) return;

    if (state.config.preset == CompressionPreset.custom) {
      final target = state.config.customTargetSizeBytes;
      if (target == null || target <= 0) {
        state = state.copyWith(
          error: const PdfProcessingException(
            code: PdfErrorCode.invalidPdf,
            userMessage: 'Enter a valid target output size.',
          ),
        );
        return;
      }
      if (target < 10 * 1024) {
        state = state.copyWith(
          error: const PdfProcessingException(
            code: PdfErrorCode.invalidPdf,
            userMessage: 'The target size is too small. Choose at least 10 KB.',
          ),
        );
        return;
      }
      if (target >= doc.fileSizeBytes) {
        state = state.copyWith(
          error: PdfProcessingException(
            code: PdfErrorCode.invalidPdf,
            userMessage:
                'Compression is unnecessary: the target is equal to or larger than the original PDF (${PdfSizeUtils.formatBytes(doc.fileSizeBytes)}).',
          ),
        );
        return;
      }
    }

    await _progressSub?.cancel();
    final service = ref.read(compressPdfServiceProvider);
    final bundle = service.startCompression(
      pdfPath: doc.filePath,
      pdfFileName: doc.fileName,
      config: state.config,
      password: _unlockedPassword,
      onFinalizingChanged: (finalizing) {
        if (ref.mounted) {
          state = state.copyWith(isFinalizingWrite: finalizing);
        }
      },
    );
    _activeTask = bundle.task;

    state = state.copyWith(
      isCompressing: true,
      isFinalizingWrite: false,
      status: CompressPdfUiStatus.processing,
      progress: PdfProcessingProgress(
        operationId: bundle.task.operationId,
        progress: 0.05,
        totalSteps: doc.pageCount,
        completedSteps: 0,
        status: PdfProcessingStatus.validating,
        statusMessage: 'Validating PDF...',
      ),
      clearResult: true,
      clearDiscardNotice: true,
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
      final rawOut = await bundle.getCompressionResult();
      if (!ref.mounted) return;
      final out = rawOut?.copyWith(durationMs: res.durationMs);
      state = state.copyWith(
        isCompressing: false,
        isFinalizingWrite: false,
        result: out,
        status: out?.targetNotAchievedMessage != null
            ? CompressPdfUiStatus.targetNotAchieved
            : CompressPdfUiStatus.completed,
        clearError: true,
      );

      // Record History strictly when genuine file-size reduction succeeded.
      if (out != null &&
          !out.isLargerOrUnchanged &&
          out.targetNotAchievedMessage == null) {
        await ref
            .read(historyControllerProvider.notifier)
            .recordSuccess(
              slug: CompressPdfExecutor.toolSlug,
              toolName: toolName,
              summary:
                  '${out.sourceFileName} • ${PdfSizeUtils.formatBytes(out.originalSizeBytes)} → ${PdfSizeUtils.formatBytes(out.compressedSizeBytes)} (${out.reductionPercentage.toStringAsFixed(1)}% saved, ${out.preset.title})',
              durationMs: res.durationMs,
            );
      }
    } else {
      state = state.copyWith(
        isCompressing: false,
        isFinalizingWrite: false,
        status: CompressPdfUiStatus.failed,
        error: PdfProcessingException(
          code: res.errorCode ?? PdfErrorCode.processingFailed,
          userMessage: res.errorMessage ?? 'Unable to compress this PDF.',
        ),
      );
    }
  }

  void cancelCompression() {
    if (!state.isCompressing || state.isFinalizingWrite) return;
    _activeTask?.cancel();
    state = state.copyWith(status: CompressPdfUiStatus.cancelled);
  }

  /// Deletes a larger-or-unchanged output PDF and retains the original source.
  Future<void> discardLargerOutput() async {
    final res = state.result;
    if (res == null) return;
    await ref
        .read(compressPdfServiceProvider)
        .discardOutputFile(res.outputFilePath);
    if (!ref.mounted) return;
    state = state.copyWith(
      clearResult: true,
      discardNotice:
          'Larger output (${res.outputFileName}) was discarded. Your original PDF remains unchanged.',
    );
  }

  Future<CompressPdfShareOutcome> shareCompressedPdf() async {
    final out = state.result;
    if (out == null || state.isSharing) return CompressPdfShareOutcome.failed;

    if (!await File(out.outputFilePath).exists()) {
      state = state.copyWith(
        error: PdfProcessingException.fileNotFound(
          'Compressed PDF file is no longer available.',
        ),
      );
      return CompressPdfShareOutcome.failed;
    }

    Future<CompressPdfSaveOutcome> saveCompressedPdf() async {
      final out = state.result;
      if (out == null || state.isSaving) return CompressPdfSaveOutcome.failed;
      final source = File(out.outputFilePath);
      if (!await source.exists()) {
        state = state.copyWith(
          error: PdfProcessingException.fileNotFound(
            'Compressed PDF file is no longer available.',
          ),
        );
        return CompressPdfSaveOutcome.failed;
      }

      state = state.copyWith(isSaving: true);
      try {
        final destination = await FilePicker.platform.saveFile(
          dialogTitle: 'Save compressed PDF',
          fileName: out.outputFileName,
          type: FileType.custom,
          allowedExtensions: const ['pdf'],
          bytes: await source.readAsBytes(),
        );
        if (destination == null) {
          if (ref.mounted) state = state.copyWith(isSaving: false);
          return CompressPdfSaveOutcome.cancelled;
        }
        final destinationFile = File(destination);
        if (destinationFile.path == source.path) {
          if (ref.mounted) state = state.copyWith(isSaving: false);
          return CompressPdfSaveOutcome.success;
        }
        await source.copy(destination);
        if (ref.mounted) state = state.copyWith(isSaving: false);
        return CompressPdfSaveOutcome.success;
      } catch (_) {
        if (ref.mounted) state = state.copyWith(isSaving: false);
        return CompressPdfSaveOutcome.failed;
      }
    }

    state = state.copyWith(isSharing: true);
    try {
      final shareRes = await ref.read(compressPdfShareProvider)(
        out.outputFilePath,
        text: out.outputFileName,
      );
      if (ref.mounted) {
        state = state.copyWith(isSharing: false);
      }
      return switch (shareRes.status) {
        ShareResultStatus.success => CompressPdfShareOutcome.success,
        ShareResultStatus.dismissed => CompressPdfShareOutcome.cancelled,
        ShareResultStatus.unavailable => CompressPdfShareOutcome.failed,
      };
    } catch (_) {
      if (ref.mounted) {
        state = state.copyWith(isSharing: false);
      }
      return CompressPdfShareOutcome.failed;
    }
  }

  void clearPdf() {
    if (state.isCompressing) return;
    _unlockedPassword = null;
    _pendingPasswordPath = null;
    state = const CompressPdfState();
  }

  void clearError() {
    if (state.error == null) return;
    state = state.copyWith(clearError: true);
  }
}

final compressPdfControllerProvider =
    NotifierProvider<CompressPdfController, CompressPdfState>(
      CompressPdfController.new,
    );
