import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/image_tools/compressor/domain/models/image_compressor_config.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_processing_status.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_operation_history_entry.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_progress.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_config.dart';
import 'package:techhub_app/features/image_tools/domain/repositories/image_tools_repository.dart';
import 'package:techhub_app/features/image_tools/presentation/providers/image_tools_providers.dart';
import 'package:techhub_app/features/image_tools/resizer/data/services/image_resizer_service.dart';
import 'package:techhub_app/features/image_tools/resizer/domain/models/image_resize_mode.dart';
import 'package:techhub_app/features/image_tools/resizer/domain/models/image_resize_preset.dart';
import 'package:techhub_app/features/image_tools/resizer/domain/models/image_resizer_state.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';

/// Dedicated Riverpod controller for the Phase 11.3 Image Resizer.
class ImageResizerController extends Notifier<ImageResizerState> {
  StreamSubscription<ImageProcessingProgress>? _progressSub;
  late final ImageToolsRepository _repository;
  String? _activeOperationId;

  static const ImageValidationConfig _selectionValidation =
      ImageValidationConfig(allowAnimated: false);

  @override
  ImageResizerState build() {
    _repository = ref.read(imageToolsRepositoryProvider);
    ref.onDispose(() {
      _progressSub?.cancel();
      if (_activeOperationId != null) {
        _repository.cancelOperation(_activeOperationId!);
      }
    });
    return const ImageResizerState();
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

      state = state.copyWith(
        selectedImages: List<ImageFileModel>.unmodifiable([model]),
        config: state.config.mode == ImageResizeToolMode.customDimensions
            ? state.config.copyWith(
                targetWidth: metadata.width,
                targetHeight: metadata.height,
              )
            : state.config,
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

      var nextConfig = state.config;
      if (combined.length == 1 &&
          combined.first.metadata != null &&
          nextConfig.targetWidth == null &&
          nextConfig.targetHeight == null) {
        nextConfig = nextConfig.copyWith(
          targetWidth: combined.first.metadata!.width,
          targetHeight: combined.first.metadata!.height,
        );
      }

      state = state.copyWith(
        selectedImages: combined,
        config: nextConfig,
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
    state = const ImageResizerState();
  }

  void setMode(ImageResizeToolMode mode) {
    if (state.isBusy) return;
    state = state.copyWith(
      config: state.config.copyWith(mode: mode),
      clearError: true,
    );
  }

  void setPreset(ImageResizePreset preset) {
    if (state.isBusy) return;
    state = state.copyWith(
      config: state.config.copyWith(
        mode: preset == ImageResizePreset.custom
            ? ImageResizeToolMode.customDimensions
            : ImageResizeToolMode.preset,
        preset: preset,
        targetWidth: preset.width ?? state.config.targetWidth,
        targetHeight: preset.height ?? state.config.targetHeight,
      ),
      clearError: true,
    );
  }

  void setPercentage(double percentage) {
    if (state.isBusy) return;
    state = state.copyWith(
      config: state.config.copyWith(
        mode: ImageResizeToolMode.percentage,
        percentage: percentage,
      ),
      clearError: true,
    );
  }

  void setTargetDimensions({int? width, int? height}) {
    if (state.isBusy) return;
    state = state.copyWith(
      config: state.config.copyWith(
        targetWidth: width,
        clearTargetWidth: width == null,
        targetHeight: height,
        clearTargetHeight: height == null,
      ),
      clearError: true,
    );
  }

  void setMaintainAspectRatio(bool maintain) {
    if (state.isBusy) return;
    state = state.copyWith(
      config: state.config.copyWith(maintainAspectRatio: maintain),
    );
  }

  void setOutputFormat(CompressorOutputFormatOption format) {
    if (state.isBusy) return;
    state = state.copyWith(
      config: state.config.copyWith(outputFormat: format),
      clearError: true,
    );
  }

  void setQuality(int quality) {
    if (state.isBusy) return;
    state = state.copyWith(config: state.config.copyWith(quality: quality));
  }

  void setStripMetadata(bool strip) {
    if (state.isBusy) return;
    state = state.copyWith(config: state.config.copyWith(stripMetadata: strip));
  }

  void togglePreviewMode(bool showOriginal) {
    state = state.copyWith(showOriginalPreview: showOriginal);
  }

  Future<void> resize({
    required String toolName,
    String? widthRaw,
    String? heightRaw,
    String? percentageRaw,
  }) async {
    if (state.isBusy) return;
    if (state.selectedImages.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Select at least one image before resizing.',
      );
      return;
    }

    var effectiveConfig = state.config;
    if (effectiveConfig.mode == ImageResizeToolMode.customDimensions) {
      final wText = widthRaw?.trim() ?? '';
      final hText = heightRaw?.trim() ?? '';
      final parsedW = int.tryParse(wText);
      final parsedH = int.tryParse(hText);
      if (parsedW == null || parsedH == null) {
        state = state.copyWith(
          errorMessage:
              'Enter valid numeric pixel values for width and height.',
        );
        return;
      }
      effectiveConfig = effectiveConfig.copyWith(
        targetWidth: parsedW,
        targetHeight: parsedH,
      );
    } else if (effectiveConfig.mode == ImageResizeToolMode.percentage &&
        percentageRaw != null &&
        percentageRaw.trim().isNotEmpty) {
      final parsedPct = double.tryParse(percentageRaw.trim());
      if (parsedPct == null) {
        state = state.copyWith(
          errorMessage: 'Enter a valid numeric percentage value.',
        );
        return;
      }
      effectiveConfig = effectiveConfig.copyWith(percentage: parsedPct);
    }

    final validationError = ref
        .read(imageResizerServiceProvider)
        .validateRequest(config: effectiveConfig, files: state.selectedImages);
    if (validationError != null) {
      state = state.copyWith(errorMessage: validationError.userMessage);
      return;
    }

    await _progressSub?.cancel();
    final repo = ref.read(imageToolsRepositoryProvider);
    final handle = repo.resizeImages(
      files: state.selectedImages,
      config: effectiveConfig,
      validationConfig: _selectionValidation,
    );
    _activeOperationId = handle.operationId;

    state = state.copyWith(
      config: effectiveConfig,
      status: ImageProcessingStatus.processing,
      activeOperationId: handle.operationId,
      progress: ImageProcessingProgress(
        operationId: handle.operationId,
        currentFileIndex: 0,
        totalFiles: state.selectedImages.length,
        status: ImageProcessingStatus.processing,
        percentage: 0,
        message: 'Preparing resize...',
      ),
      clearBatchResult: true,
      clearError: true,
      clearFeedback: true,
      showOriginalPreview: false,
    );

    _progressSub = handle.progressStream.listen((snapshot) {
      if (!ref.mounted) return;
      state = state.copyWith(status: snapshot.status, progress: snapshot);
    });

    final batchResult = await handle.result;
    await _progressSub?.cancel();
    _progressSub = null;

    if (!ref.mounted) return;

    final finalStatus = batchResult.isFullSuccess
        ? ImageProcessingStatus.completed
        : batchResult.isPartialSuccess
        ? ImageProcessingStatus.partiallyCompleted
        : ImageProcessingStatus.failed;

    state = state.copyWith(
      status: finalStatus,
      clearActiveOperationId: true,
      batchResult: batchResult,
      errorMessage: batchResult.isTotalFailure
          ? (batchResult.wasCancelled
                ? 'Resize operation was cancelled.'
                : (batchResult.failedResults.firstOrNull?.errorMessage ??
                      'Unable to resize the selected image(s).'))
          : null,
    );

    await _recordHistory(
      batchResult: batchResult,
      toolName: toolName,
      finalStatus: finalStatus,
    );
  }

  void cancelResize() {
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
          text: 'Resized images from TechHub+',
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
    cancelResize();
    state = const ImageResizerState();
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
              slug: ImageResizerService.toolSlug,
              toolName: toolName,
              errorCode: _mapValidationCode(firstErr),
              durationMs: batchResult.totalDuration.inMilliseconds,
            );
      }
      return;
    }

    final first = batchResult.successfulResults.first;
    final outFormat = first.outputFile?.format.label ?? 'Image';
    final origDims = first.originalDimensions != null
        ? '${first.originalDimensions!.width}×${first.originalDimensions!.height}'
        : '';
    final outDims = first.outputDimensions != null
        ? '${first.outputDimensions!.width}×${first.outputDimensions!.height}'
        : '';

    final entry = ImageOperationHistoryEntry(
      toolId: ImageResizerService.toolSlug,
      originalFileName: first.originalFile.fileName,
      outputFileName: first.outputFile?.fileName,
      outputPath: first.outputFile?.filePath,
      originalSizeBytes: batchResult.totalOriginalBytes,
      outputSizeBytes: batchResult.totalOutputBytes,
      timestamp: DateTime.now().toUtc(),
      status: finalStatus,
      durationMs: batchResult.totalDuration.inMilliseconds,
    );

    final summary = batchResult.totalRequested > 1
        ? 'Batch ${batchResult.successCount}/${batchResult.totalRequested} • $outFormat'
        : (origDims.isNotEmpty && outDims.isNotEmpty
              ? '$origDims → $outDims • $outFormat'
              : '${first.originalFile.fileName} • $outFormat');

    await ref
        .read(historyControllerProvider.notifier)
        .recordSuccess(
          slug: ImageResizerService.toolSlug,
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

final imageResizerControllerProvider =
    NotifierProvider<ImageResizerController, ImageResizerState>(
      ImageResizerController.new,
    );
