import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/pdf_tools/core/enums/pdf_processing_status.dart';
import 'package:techhub_app/features/pdf_tools/core/exceptions/pdf_processing_exception.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_processing_progress.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_processing_result.dart';
import 'package:techhub_app/features/pdf_tools/core/services/pdf_processing_service.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/data/images_to_pdf_executor.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/data/images_to_pdf_service.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/domain/models/image_to_pdf_config.dart';
import 'package:techhub_app/features/pdf_tools/images_to_pdf/domain/models/selected_image_model.dart';
import 'package:techhub_app/features/pdf_tools/providers/pdf_providers.dart';

typedef ImagesToPdfPickFn = Future<List<PickedImageInput>> Function();
typedef SharePdfFileFn =
    Future<ShareResult> Function(String filePath, {String? text});

/// Overridable multi-image picker provider for Images to PDF.
final imagesToPdfPickerProvider = Provider<ImagesToPdfPickFn>((ref) {
  return () async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
    );
    return files
        .where((f) => f.path != null && f.path!.trim().isNotEmpty)
        .map((f) => (path: f.path!, name: f.name))
        .toList(growable: false);
  };
});

/// Overridable share-sheet hook for sharing generated PDF files.
final imagesToPdfShareProvider = Provider<SharePdfFileFn>((ref) {
  return (filePath, {String? text}) {
    return SharePlus.instance.share(
      ShareParams(files: [XFile(filePath)], text: text),
    );
  };
});

final imagesToPdfServiceProvider = Provider<ImagesToPdfService>((ref) {
  return ImagesToPdfService(
    pdfRepository: ref.watch(pdfRepositoryProvider),
    pdfFileService: ref.watch(pdfFileServiceProvider),
  );
});

enum PdfShareOutcome { success, cancelled, failed }

@immutable
class ImagesToPdfState {
  const ImagesToPdfState({
    this.selectedImages = const [],
    this.config = const ImageToPdfConfig(),
    this.isPicking = false,
    this.isGenerating = false,
    this.isSharing = false,
    this.progress,
    this.result,
    this.error,
    this.noticeMessage,
  });

  final List<SelectedImageModel> selectedImages;
  final ImageToPdfConfig config;
  final bool isPicking;
  final bool isGenerating;
  final bool isSharing;
  final PdfProcessingProgress? progress;
  final PdfProcessingResult? result;
  final PdfProcessingException? error;
  final String? noticeMessage;

  bool get canGenerate =>
      selectedImages.isNotEmpty && !isPicking && !isGenerating;

  ImagesToPdfState copyWith({
    List<SelectedImageModel>? selectedImages,
    ImageToPdfConfig? config,
    bool? isPicking,
    bool? isGenerating,
    bool? isSharing,
    PdfProcessingProgress? progress,
    bool clearProgress = false,
    PdfProcessingResult? result,
    bool clearResult = false,
    PdfProcessingException? error,
    bool clearError = false,
    String? noticeMessage,
    bool clearNotice = false,
  }) {
    return ImagesToPdfState(
      selectedImages: selectedImages ?? this.selectedImages,
      config: config ?? this.config,
      isPicking: isPicking ?? this.isPicking,
      isGenerating: isGenerating ?? this.isGenerating,
      isSharing: isSharing ?? this.isSharing,
      progress: clearProgress ? null : (progress ?? this.progress),
      result: clearResult ? null : (result ?? this.result),
      error: clearError ? null : (error ?? this.error),
      noticeMessage: clearNotice ? null : (noticeMessage ?? this.noticeMessage),
    );
  }
}

/// Manages selected image ordering, validation, PDF configuration,
/// generation lifecycle, output renaming, and sharing for `image-to-pdf`.
class ImagesToPdfController extends Notifier<ImagesToPdfState> {
  StreamSubscription<PdfProcessingProgress>? _progressSub;
  PdfOperationTask? _activeTask;

  @override
  ImagesToPdfState build() {
    ref.onDispose(() {
      _progressSub?.cancel();
      _activeTask?.cancel();
    });
    return const ImagesToPdfState();
  }

  Future<void> pickImages() async {
    if (state.isPicking || state.isGenerating) return;
    state = state.copyWith(
      isPicking: true,
      clearError: true,
      clearNotice: true,
    );
    try {
      final picked = await ref.read(imagesToPdfPickerProvider)();
      if (!ref.mounted) return;
      if (picked.isEmpty) {
        state = state.copyWith(isPicking: false);
        return;
      }

      final existingPaths = state.selectedImages.map((e) => e.filePath).toSet();
      final report = await ref
          .read(imagesToPdfServiceProvider)
          .inspectPickedImages(picked, existingPaths: existingPaths);
      if (!ref.mounted) return;

      final notices = <String>[];
      if (report.duplicateCount > 0) {
        notices.add('${report.duplicateCount} duplicate image(s) skipped.');
      }
      if (report.skippedFileNames.isNotEmpty) {
        notices.add(
          'Skipped ${report.skippedFileNames.length} unsupported or unreadable file(s).',
        );
      }

      state = state.copyWith(
        isPicking: false,
        selectedImages: [...state.selectedImages, ...report.accepted],
        clearResult: report.accepted.isNotEmpty,
        noticeMessage: notices.isEmpty ? null : notices.join(' '),
        error: (report.accepted.isEmpty && report.skippedFileNames.isNotEmpty)
            ? PdfProcessingException.unsupportedFormat(
                report.skippedFileNames.join(', '),
              )
            : null,
      );
    } catch (error, stackTrace) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isPicking: false,
        error: PdfProcessingException.fromError(error, stackTrace: stackTrace),
      );
    }
  }

  void removeImage(String id) {
    if (state.isGenerating) return;
    state = state.copyWith(
      selectedImages: state.selectedImages
          .where((img) => img.id != id)
          .toList(growable: false),
      clearError: true,
      clearNotice: true,
    );
  }

  void clearImages() {
    if (state.isGenerating) return;
    state = state.copyWith(
      selectedImages: const [],
      clearResult: true,
      clearProgress: true,
      clearError: true,
      clearNotice: true,
    );
  }

  void reorderImages(int oldIndex, int newIndex) {
    if (state.isGenerating ||
        oldIndex < 0 ||
        oldIndex >= state.selectedImages.length ||
        newIndex < 0 ||
        newIndex >= state.selectedImages.length ||
        oldIndex == newIndex) {
      return;
    }

    final list = List<SelectedImageModel>.from(state.selectedImages);
    final moved = list.removeAt(oldIndex);
    list.insert(newIndex, moved);
    state = state.copyWith(
      selectedImages: List<SelectedImageModel>.unmodifiable(list),
      clearResult: true,
    );
  }

  void updateConfig(ImageToPdfConfig next) {
    if (state.isGenerating) return;
    state = state.copyWith(config: next, clearError: true);
  }

  Future<void> generatePdf({required String toolName}) async {
    if (state.isGenerating) return;
    if (state.selectedImages.isEmpty) {
      state = state.copyWith(
        error: PdfProcessingException.fileNotFound(
          'Select at least one image.',
        ),
      );
      return;
    }

    await _progressSub?.cancel();
    final service = ref.read(imagesToPdfServiceProvider);
    final task = service.startPdfGeneration(
      images: state.selectedImages,
      config: state.config,
    );
    _activeTask = task;

    state = state.copyWith(
      isGenerating: true,
      progress: PdfProcessingProgress(
        operationId: task.operationId,
        progress: 0.05,
        totalSteps: state.selectedImages.length,
        completedSteps: 0,
        status: PdfProcessingStatus.processing,
        statusMessage: 'Starting PDF generation...',
      ),
      clearResult: true,
      clearError: true,
      clearNotice: true,
    );

    _progressSub = task.progressStream.listen((p) {
      if (ref.mounted) {
        state = state.copyWith(progress: p);
      }
    });

    final res = await task.result;
    await _progressSub?.cancel();
    _progressSub = null;
    _activeTask = null;

    if (!ref.mounted) return;
    if (res.isSuccess) {
      state = state.copyWith(
        isGenerating: false,
        result: res,
        clearError: true,
      );
      await ref
          .read(historyControllerProvider.notifier)
          .recordSuccess(
            slug: ImagesToPdfExecutor.toolSlug,
            toolName: toolName,
            summary:
                '${state.selectedImages.length} pages → ${res.outputFileName ?? 'PDF'}',
            durationMs: res.durationMs,
          );
    } else {
      state = state.copyWith(
        isGenerating: false,
        error: PdfProcessingException(
          code: res.errorCode ?? PdfErrorCode.processingFailed,
          userMessage: res.errorMessage ?? 'Unable to create PDF document.',
        ),
      );
    }
  }

  void cancelGeneration() {
    _activeTask?.cancel();
  }

  Future<bool> renameGeneratedPdf(String desiredName) async {
    final currentResult = state.result;
    final currentPath = currentResult?.outputFilePath;
    if (currentResult == null ||
        !currentResult.isSuccess ||
        currentPath == null ||
        desiredName.trim().isEmpty) {
      return false;
    }

    try {
      final renamed = await ref
          .read(imagesToPdfServiceProvider)
          .renameOutputPdf(currentPath: currentPath, desiredName: desiredName);
      if (!ref.mounted) return true;
      state = state.copyWith(
        result: currentResult.copyWith(
          outputFilePath: renamed.path,
          outputFileName: renamed.fileName,
          outputFilePaths: [renamed.path],
          document: currentResult.document?.copyWith(
            filePath: renamed.path,
            fileName: renamed.fileName,
          ),
        ),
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

  Future<PdfShareOutcome> shareGeneratedPdf() async {
    final outPath = state.result?.outputFilePath;
    if (outPath == null || state.isSharing) return PdfShareOutcome.failed;

    state = state.copyWith(isSharing: true);
    try {
      final res = await ref.read(imagesToPdfShareProvider)(
        outPath,
        text: state.result?.outputFileName,
      );
      if (!ref.mounted) return PdfShareOutcome.success;
      state = state.copyWith(isSharing: false);
      return switch (res.status) {
        ShareResultStatus.success => PdfShareOutcome.success,
        ShareResultStatus.dismissed => PdfShareOutcome.cancelled,
        ShareResultStatus.unavailable => PdfShareOutcome.failed,
      };
    } catch (_) {
      if (ref.mounted) {
        state = state.copyWith(isSharing: false);
      }
      return PdfShareOutcome.failed;
    }
  }

  void createAnother() {
    if (state.isGenerating) return;
    state = state.copyWith(
      selectedImages: const [],
      clearResult: true,
      clearProgress: true,
      clearError: true,
      clearNotice: true,
    );
  }

  void clearError() {
    if (state.error == null) return;
    state = state.copyWith(clearError: true);
  }
}

final imagesToPdfControllerProvider =
    NotifierProvider<ImagesToPdfController, ImagesToPdfState>(
      ImagesToPdfController.new,
    );
