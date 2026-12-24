import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/image_tools/converter/data/services/image_converter_service.dart';
import 'package:techhub_app/features/image_tools/converter/domain/models/image_background_color.dart';
import 'package:techhub_app/features/image_tools/converter/domain/models/image_conversion_matrix.dart';
import 'package:techhub_app/features/image_tools/converter/domain/models/image_converter_state.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_processing_status.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_operation_history_entry.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_progress.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_config.dart';
import 'package:techhub_app/features/image_tools/domain/repositories/image_tools_repository.dart';
import 'package:techhub_app/features/image_tools/presentation/providers/image_tools_providers.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_file_size_formatter.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';

/// Dedicated Riverpod controller for the Phase 11.4 Image Converter.
class ImageConverterController extends Notifier<ImageConverterState> {
  StreamSubscription<ImageProcessingProgress>? _progressSub;
  late final ImageToolsRepository _repository;
  String? _activeOperationId;

  static const ImageValidationConfig _selectionValidation =
      ImageValidationConfig(allowAnimated: false);

  @override
  ImageConverterState build() {
    _repository = ref.read(imageToolsRepositoryProvider);
    ref.onDispose(() {
      _progressSub?.cancel();
      if (_activeOperationId != null) {
        _repository.cancelOperation(_activeOperationId!);
      }
    });
    return const ImageConverterState();
  }

  Future<void> pickSingleImage() async {
    if (state.isBusy) return;
    state = state.copyWith(
      status: ImageProcessingStatus.selecting,
      clearError: true,
      clearFeedback: true,
      skippedMessages: const [],
    );

    try {
      final repo = ref.read(imageToolsRepositoryProvider);
      final picked = await repo.pickSingleImage();
      if (!ref.mounted) return;
      if (picked == null) {
        state = state.copyWith(
          status: state.hasSelection
              ? ImageProcessingStatus.ready
              : ImageProcessingStatus.idle,
        );
        return;
      }

      state = state.copyWith(status: ImageProcessingStatus.validating);
      final validation = await repo.validateFile(
        picked.filePath,
        config: _selectionValidation,
      );
      if (!ref.mounted) return;
      if (!validation.isValid) {
        state = state.copyWith(
          status: state.hasSelection
              ? ImageProcessingStatus.ready
              : ImageProcessingStatus.idle,
          errorMessage: validation.userMessage ?? 'Unsupported image file.',
        );
        return;
      }

      final metadata = await repo.extractMetadata(picked.filePath);
      if (!ref.mounted) return;

      final model = picked.copyWith(
        format: validation.detectedFormat,
        metadata: metadata,
      );

      // Default to a different valid target format than the input when possible.
      var nextConfig = state.config;
      if (nextConfig.outputFormat == model.format) {
        final alternate = ImageConversionMatrix.supportedOutputFormats
            .firstWhere(
              (f) => f != model.format,
              orElse: () => ImageFormat.jpeg,
            );
        nextConfig = nextConfig.copyWith(outputFormat: alternate);
      }

      state = state.copyWith(
        selectedImages: List<ImageFileModel>.unmodifiable([model]),
        config: nextConfig,
        status: ImageProcessingStatus.ready,
        clearBatchResult: true,
        clearProgress: true,
        showOriginalPreview: false,
        skippedMessages: validation.warnings,
      );
    } catch (error, stackTrace) {
      final mapped = ImageProcessingException.fromError(
        error,
        stackTrace: stackTrace,
      );
      if (ref.mounted) {
        state = state.copyWith(
          status: state.hasSelection
              ? ImageProcessingStatus.ready
              : ImageProcessingStatus.idle,
          errorMessage: mapped.userMessage,
        );
      }
    }
  }

  Future<void> pickMultipleImages({bool append = true}) async {
    if (state.isBusy) return;
    state = state.copyWith(
      status: ImageProcessingStatus.selecting,
      clearError: true,
      clearFeedback: true,
      skippedMessages: const [],
    );

    try {
      final repo = ref.read(imageToolsRepositoryProvider);
      final pickedList = await repo.pickMultipleImages();
      if (!ref.mounted) return;
      if (pickedList.isEmpty) {
        state = state.copyWith(
          status: state.hasSelection
              ? ImageProcessingStatus.ready
              : ImageProcessingStatus.idle,
        );
        return;
      }

      state = state.copyWith(status: ImageProcessingStatus.validating);
      final existing = append
          ? List<ImageFileModel>.from(state.selectedImages)
          : <ImageFileModel>[];
      final seenPaths = existing.map((e) => e.filePath).toSet();
      final skipped = <String>[];
      final accepted = <ImageFileModel>[];

      for (final picked in pickedList) {
        final validation = await repo.validateFile(
          picked.filePath,
          config: _selectionValidation,
          existingPaths: seenPaths,
        );
        if (!ref.mounted) return;

        if (!validation.isValid) {
          skipped.add(
            '${picked.fileName}: ${validation.userMessage ?? 'Skipped'}',
          );
          continue;
        }

        try {
          final metadata = await repo.extractMetadata(picked.filePath);
          if (!ref.mounted) return;
          seenPaths.add(picked.filePath);
          accepted.add(
            picked.copyWith(
              format: validation.detectedFormat,
              metadata: metadata,
            ),
          );
          skipped.addAll(validation.warnings);
        } catch (error) {
          final mapped = ImageProcessingException.fromError(error);
          skipped.add('${picked.fileName}: ${mapped.userMessage}');
        }
      }

      final combined = List<ImageFileModel>.unmodifiable([
        ...existing,
        ...accepted,
      ]);

      state = state.copyWith(
        selectedImages: combined,
        status: combined.isNotEmpty
            ? ImageProcessingStatus.ready
            : ImageProcessingStatus.idle,
        clearBatchResult: accepted.isNotEmpty,
        clearProgress: accepted.isNotEmpty,
        skippedMessages: List<String>.unmodifiable(skipped),
        errorMessage: accepted.isEmpty && skipped.isNotEmpty
            ? skipped.first
            : null,
      );
    } catch (error, stackTrace) {
      final mapped = ImageProcessingException.fromError(
        error,
        stackTrace: stackTrace,
      );
      if (ref.mounted) {
        state = state.copyWith(
          status: state.hasSelection
              ? ImageProcessingStatus.ready
              : ImageProcessingStatus.idle,
          errorMessage: mapped.userMessage,
        );
      }
    }
  }

  void removeSelectedAt(int index) {
    if (state.isBusy || index < 0 || index >= state.selectedImages.length) {
      return;
    }
    final next = List<ImageFileModel>.from(state.selectedImages)
      ..removeAt(index);
    state = state.copyWith(
      selectedImages: List<ImageFileModel>.unmodifiable(next),
      status: next.isNotEmpty
          ? ImageProcessingStatus.ready
          : ImageProcessingStatus.idle,
      clearBatchResult: true,
      clearProgress: true,
      clearError: true,
    );
  }

  void clearSelection() {
    if (state.isBusy) return;
    state = const ImageConverterState();
  }

  void setOutputFormat(ImageFormat format) {
    if (state.isBusy) return;
    if (!ImageConversionMatrix.supportedOutputFormats.contains(format)) return;
    state = state.copyWith(
      config: state.config.copyWith(outputFormat: format),
      clearError: true,
    );
  }

  void setQuality(int quality) {
    if (state.isBusy) return;
    state = state.copyWith(config: state.config.copyWith(quality: quality));
  }

  void setBackgroundColor(ImageBackgroundColorPreset color) {
    if (state.isBusy) return;
    state = state.copyWith(
      config: state.config.copyWith(backgroundColor: color),
    );
  }

  void setStripMetadata(bool strip) {
    if (state.isBusy) return;
    state = state.copyWith(config: state.config.copyWith(stripMetadata: strip));
  }

  void togglePreviewMode(bool showOriginal) {
    state = state.copyWith(showOriginalPreview: showOriginal);
  }

  Future<void> convert({required String toolName}) async {
    await _runConversion(
      files: state.selectedImages,
      toolName: toolName,
      priorSuccesses: const [],
    );
  }

  /// Retries only the failed items from the most recent batch run.
  Future<void> retryFailed({required String toolName}) async {
    final failedFiles = state.failedResults
        .map((r) => r.originalFile)
        .toList(growable: false);
    if (failedFiles.isEmpty) return;

    final keptSuccesses = state.successfulResults;
    await _runConversion(
      files: failedFiles,
      toolName: toolName,
      priorSuccesses: keptSuccesses,
    );
  }

  Future<void> _runConversion({
    required List<ImageFileModel> files,
    required String toolName,
    required List<ImageProcessingResult> priorSuccesses,
  }) async {
    if (state.isBusy) return;
    if (files.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Select at least one image before converting.',
      );
      return;
    }

    final configError = ref
        .read(imageConverterServiceProvider)
        .validateConfig(state.config);
    if (configError != null) {
      state = state.copyWith(errorMessage: configError.userMessage);
      return;
    }

    await _progressSub?.cancel();
    final repo = ref.read(imageToolsRepositoryProvider);
    final handle = repo.convertImages(
      files: files,
      config: state.config,
      validationConfig: _selectionValidation,
    );
    _activeOperationId = handle.operationId;

    state = state.copyWith(
      status: ImageProcessingStatus.processing,
      activeOperationId: handle.operationId,
      progress: ImageProcessingProgress(
        operationId: handle.operationId,
        currentFileIndex: 0,
        totalFiles: files.length,
        status: ImageProcessingStatus.processing,
        percentage: 0,
        message: 'Preparing conversion...',
      ),
      clearBatchResult: priorSuccesses.isEmpty,
      clearError: true,
      clearFeedback: true,
      showOriginalPreview: false,
    );

    _progressSub = handle.progressStream.listen((snapshot) {
      if (!ref.mounted) return;
      state = state.copyWith(status: snapshot.status, progress: snapshot);
    });

    final runResult = await handle.result;
    await _progressSub?.cancel();
    _progressSub = null;

    if (!ref.mounted) return;

    final mergedResults = priorSuccesses.isEmpty
        ? runResult.results
        : List<ImageProcessingResult>.unmodifiable([
            ...priorSuccesses,
            ...runResult.results,
          ]);
    final mergedTotal = priorSuccesses.length + runResult.totalRequested;
    final combinedBatch = ImageBatchProcessingResult(
      operationId: runResult.operationId,
      results: mergedResults,
      totalDuration: runResult.totalDuration,
      wasCancelled: runResult.wasCancelled,
      totalRequested: mergedTotal,
    );

    final finalStatus = combinedBatch.isFullSuccess
        ? ImageProcessingStatus.completed
        : combinedBatch.isPartialSuccess
        ? ImageProcessingStatus.partiallyCompleted
        : ImageProcessingStatus.failed;

    state = state.copyWith(
      status: finalStatus,
      clearActiveOperationId: true,
      batchResult: combinedBatch,
      errorMessage: combinedBatch.isTotalFailure
          ? (combinedBatch.wasCancelled
                ? 'Conversion was cancelled.'
                : (combinedBatch.failedResults.firstOrNull?.errorMessage ??
                      'Unable to convert the selected image(s).'))
          : null,
    );

    await _recordHistory(
      batchResult: combinedBatch,
      toolName: toolName,
      finalStatus: finalStatus,
    );
  }

  void cancelConversion() {
    final opId = state.activeOperationId;
    if (opId == null) return;
    ref.read(imageToolsRepositoryProvider).cancelOperation(opId);
  }

  Future<void> saveSingleToGallery(ImageProcessingResult result) async {
    final outputFile = result.outputFile;
    if (outputFile == null || state.isExporting) return;
    state = state.copyWith(isExporting: true, clearFeedback: true);
    final outcome = await ref
        .read(imageExportAdapterServiceProvider)
        .saveToGallery(
          filePath: outputFile.filePath,
          suggestedFileName: outputFile.fileName,
        );
    if (!ref.mounted) return;
    state = state.copyWith(
      isExporting: false,
      feedbackMessage: outcome.message,
      feedbackIsError: !outcome.isSuccess,
    );
  }

  Future<void> saveAllToGallery() async {
    final targets = state.successfulResults
        .where((r) => r.outputFile != null)
        .map(
          (r) => (
            filePath: r.outputFile!.filePath,
            suggestedFileName: r.outputFile!.fileName,
          ),
        )
        .toList(growable: false);
    if (targets.isEmpty || state.isExporting) return;
    state = state.copyWith(isExporting: true, clearFeedback: true);
    final outcome = await ref
        .read(imageExportAdapterServiceProvider)
        .saveMultipleToGallery(targets);
    if (!ref.mounted) return;
    state = state.copyWith(
      isExporting: false,
      feedbackMessage: outcome.message,
      feedbackIsError: outcome.failedCount > 0,
    );
  }

  Future<void> shareSingle(ImageProcessingResult result) async {
    final outputFile = result.outputFile;
    if (outputFile == null || state.isExporting) return;
    state = state.copyWith(isExporting: true, clearFeedback: true);
    final outcome = await ref
        .read(imageExportAdapterServiceProvider)
        .shareSingleImage(
          filePath: outputFile.filePath,
          text: outputFile.fileName,
        );
    if (!ref.mounted) return;
    state = state.copyWith(
      isExporting: false,
      feedbackMessage: outcome.isSuccess ? null : outcome.message,
      feedbackIsError: !outcome.isSuccess && !outcome.isCancelled,
    );
  }

  Future<void> shareAll() async {
    final paths = state.successfulResults
        .map((r) => r.outputFile?.filePath)
        .whereType<String>()
        .toList(growable: false);
    if (paths.isEmpty || state.isExporting) return;
    state = state.copyWith(isExporting: true, clearFeedback: true);
    final outcome = await ref
        .read(imageExportAdapterServiceProvider)
        .shareMultipleImages(
          filePaths: paths,
          text: 'Converted images from TechHub+',
        );
    if (!ref.mounted) return;
    state = state.copyWith(
      isExporting: false,
      feedbackMessage: outcome.isSuccess ? null : outcome.message,
      feedbackIsError: !outcome.isSuccess && !outcome.isCancelled,
    );
  }

  Future<void> reset() async {
    await _progressSub?.cancel();
    _progressSub = null;
    cancelConversion();
    state = const ImageConverterState();
  }

  void clearFeedback() {
    state = state.copyWith(clearFeedback: true);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  Future<void> _recordHistory({
    required ImageBatchProcessingResult batchResult,
    required String toolName,
    required ImageProcessingStatus finalStatus,
  }) async {
    if (batchResult.successCount == 0) {
      if (!batchResult.wasCancelled) {
        final firstErr = batchResult.failedResults.firstOrNull?.errorCode;
        await ref
            .read(historyControllerProvider.notifier)
            .recordFailure(
              slug: ImageConverterService.toolSlug,
              toolName: toolName,
              errorCode: _mapValidationCode(firstErr),
              durationMs: batchResult.totalDuration.inMilliseconds,
            );
      }
      return;
    }

    final first = batchResult.successfulResults.first;
    final targetLabel = state.config.outputFormat.label;
    final entry = ImageOperationHistoryEntry(
      toolId: ImageConverterService.toolSlug,
      originalFileName: first.originalFile.fileName,
      outputFileName: first.outputFile?.fileName,
      outputPath: first.outputFile?.filePath,
      originalSizeBytes: batchResult.totalOriginalBytes,
      outputSizeBytes: batchResult.totalOutputBytes,
      timestamp: DateTime.now().toUtc(),
      status: finalStatus,
      durationMs: batchResult.totalDuration.inMilliseconds,
    );

    final outSizeStr = ImageFileSizeFormatter.formatBytes(
      batchResult.totalOutputBytes,
    );
    final summary = batchResult.totalRequested > 1
        ? 'Batch ${batchResult.successCount}/${batchResult.totalRequested} → $targetLabel ($outSizeStr)'
        : '${first.originalFile.format.label} → $targetLabel • $outSizeStr';

    await ref
        .read(historyControllerProvider.notifier)
        .recordSuccess(
          slug: ImageConverterService.toolSlug,
          toolName: toolName,
          summary: summary,
          durationMs: entry.durationMs,
        );
  }

  ToolValidationCode _mapValidationCode(ImageErrorCode? code) {
    return switch (code) {
      ImageErrorCode.fileNotFound => ToolValidationCode.missingFile,
      ImageErrorCode.unsupportedFormat ||
      ImageErrorCode.unsupportedDecode ||
      ImageErrorCode.unsupportedEncode ||
      ImageErrorCode.unsupportedAnimatedImage ||
      ImageErrorCode.invalidSignature => ToolValidationCode.invalidFileType,
      ImageErrorCode.fileTooLarge => ToolValidationCode.fileTooLarge,
      ImageErrorCode.invalidQuality => ToolValidationCode.invalidQuality,
      ImageErrorCode.invalidDimensions ||
      ImageErrorCode.dimensionsTooLarge => ToolValidationCode.invalidDimensions,
      ImageErrorCode.corruptedImage ||
      ImageErrorCode.emptyFile => ToolValidationCode.unreadableImage,
      _ => ToolValidationCode.executionFailed,
    };
  }
}

final imageConverterControllerProvider =
    NotifierProvider<ImageConverterController, ImageConverterState>(
      ImageConverterController.new,
    );
