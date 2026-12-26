import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/image_tools/compressor/data/services/image_compressor_service.dart';
import 'package:techhub_app/features/image_tools/compressor/domain/models/image_compression_preset.dart';
import 'package:techhub_app/features/image_tools/compressor/domain/models/image_compressor_config.dart';
import 'package:techhub_app/features/image_tools/compressor/domain/models/image_compressor_state.dart';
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

/// Dedicated Riverpod controller for the Phase 11.2 Image Compressor.
///
/// Reuses Phase 11.1's [ImageToolsRepository], [ImageExportAdapterService],
/// and existing [HistoryController].
class ImageCompressorController extends Notifier<ImageCompressorState> {
  StreamSubscription<ImageProcessingProgress>? _progressSub;
  late final ImageToolsRepository _repository;
  String? _activeOperationId;

  static const ImageValidationConfig _selectionValidation =
      ImageValidationConfig(allowAnimated: false);

  @override
  ImageCompressorState build() {
    _repository = ref.read(imageToolsRepositoryProvider);
    ref.onDispose(() {
      _progressSub?.cancel();
      if (_activeOperationId != null) {
        _repository.cancelOperation(_activeOperationId!);
      }
    });
    return const ImageCompressorState();
  }

  /// Picks and validates a single image, rejecting unsupported/animated files clearly.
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

      final inspected = picked.copyWith(
        format: validation.detectedFormat,
        metadata: metadata,
      );
      final nextQuality = _syncQualityForSelection(
        state.config,
        inspected.format,
      );

      state = state.copyWith(
        selectedImages: List<ImageFileModel>.unmodifiable([inspected]),
        config: nextQuality,
        status: ImageProcessingStatus.ready,
        clearBatchResult: true,
        clearProgress: true,
        keptOutputPaths: const {},
        discardedOutputPaths: const {},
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

  /// Picks and validates multiple images, skipping duplicates/unsupported files honestly.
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
      final nextConfig = combined.isNotEmpty
          ? _syncQualityForSelection(state.config, combined.first.format)
          : state.config;

      state = state.copyWith(
        selectedImages: combined,
        config: nextConfig,
        status: combined.isNotEmpty
            ? ImageProcessingStatus.ready
            : ImageProcessingStatus.idle,
        clearBatchResult: accepted.isNotEmpty,
        clearProgress: accepted.isNotEmpty,
        keptOutputPaths: accepted.isNotEmpty ? const {} : state.keptOutputPaths,
        discardedOutputPaths: accepted.isNotEmpty
            ? const {}
            : state.discardedOutputPaths,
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
    if (state.isBusy) return;
    if (index < 0 || index >= state.selectedImages.length) return;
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
    state = state.copyWith(
      selectedImages: const [],
      status: ImageProcessingStatus.idle,
      clearBatchResult: true,
      clearProgress: true,
      clearError: true,
      clearFeedback: true,
      skippedMessages: const [],
      keptOutputPaths: const {},
      discardedOutputPaths: const {},
      showOriginalPreview: false,
    );
  }

  void selectPreset(ImageCompressorPreset preset) {
    if (state.isBusy) return;
    final refFormat = _effectiveFormatForPreview(state.config.outputFormat);
    state = state.copyWith(
      config: state.config.copyWith(
        preset: preset,
        quality: preset == ImageCompressorPreset.custom
            ? state.config.quality
            : preset.qualityForFormat(
                refFormat,
                customQuality: state.config.quality,
              ),
      ),
      clearError: true,
    );
  }

  void setOutputFormat(CompressorOutputFormatOption format) {
    if (state.isBusy) return;
    final resolved = _effectiveFormatForPreview(format);
    final nextQuality = state.config.preset == ImageCompressorPreset.custom
        ? state.config.quality
        : state.config.preset.qualityForFormat(
            resolved,
            customQuality: state.config.quality,
          );
    state = state.copyWith(
      config: state.config.copyWith(outputFormat: format, quality: nextQuality),
      clearError: true,
    );
  }

  void setQuality(int quality) {
    if (state.isBusy) return;
    state = state.copyWith(
      config: state.config.copyWith(
        preset: ImageCompressorPreset.custom,
        quality: quality.clamp(
          ImageCompressorConfig.minQuality,
          ImageCompressorConfig.maxQuality,
        ),
      ),
      clearError: true,
    );
  }

  void setMaxWidth(int? width) {
    if (state.isBusy) return;
    state = state.copyWith(
      config: width == null
          ? state.config.copyWith(clearMaxWidth: true)
          : state.config.copyWith(maxWidth: width),
      clearError: true,
    );
  }

  void setMaxHeight(int? height) {
    if (state.isBusy) return;
    state = state.copyWith(
      config: height == null
          ? state.config.copyWith(clearMaxHeight: true)
          : state.config.copyWith(maxHeight: height),
      clearError: true,
    );
  }

  void setMaintainAspectRatio(bool maintain) {
    if (state.isBusy) return;
    state = state.copyWith(
      config: state.config.copyWith(maintainAspectRatio: maintain),
    );
  }

  void setStripMetadata(bool strip) {
    if (state.isBusy) return;
    state = state.copyWith(config: state.config.copyWith(stripMetadata: strip));
  }

  void togglePreviewMode(bool showOriginal) {
    state = state.copyWith(showOriginalPreview: showOriginal);
  }

  /// Runs single or sequential batch compression through Phase 11.1's repository.
  Future<void> compress({
    required String toolName,
    String? maxWidthRaw,
    String? maxHeightRaw,
  }) async {
    if (state.isBusy) return;
    if (state.selectedImages.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Select at least one image before compressing.',
      );
      return;
    }

    // Parse optional resize inputs strictly so invalid values are never silently ignored.
    var effectiveConfig = state.config;
    if (maxWidthRaw != null) {
      final trimmed = maxWidthRaw.trim();
      if (trimmed.isEmpty) {
        effectiveConfig = effectiveConfig.copyWith(clearMaxWidth: true);
      } else {
        final parsed = int.tryParse(trimmed);
        if (parsed == null || parsed < 1) {
          state = state.copyWith(
            errorMessage: 'Enter a valid positive number for maximum width.',
          );
          return;
        }
        effectiveConfig = effectiveConfig.copyWith(maxWidth: parsed);
      }
    }
    if (maxHeightRaw != null) {
      final trimmed = maxHeightRaw.trim();
      if (trimmed.isEmpty) {
        effectiveConfig = effectiveConfig.copyWith(clearMaxHeight: true);
      } else {
        final parsed = int.tryParse(trimmed);
        if (parsed == null || parsed < 1) {
          state = state.copyWith(
            errorMessage: 'Enter a valid positive number for maximum height.',
          );
          return;
        }
        effectiveConfig = effectiveConfig.copyWith(maxHeight: parsed);
      }
    }

    final configError = ref
        .read(imageCompressorServiceProvider)
        .validateConfig(effectiveConfig);
    if (configError != null) {
      state = state.copyWith(errorMessage: configError.userMessage);
      return;
    }

    // Transition synchronously to `processing` before awaiting stream cleanup
    // so rapid double-taps cannot start duplicate compression runs.
    state = state.copyWith(
      config: effectiveConfig,
      status: ImageProcessingStatus.processing,
      clearBatchResult: true,
      clearError: true,
      clearFeedback: true,
      keptOutputPaths: const {},
      discardedOutputPaths: const {},
      showOriginalPreview: false,
    );

    await _progressSub?.cancel();
    if (!ref.mounted) return;
    final repo = ref.read(imageToolsRepositoryProvider);
    final handle = repo.compressImages(
      files: state.selectedImages,
      config: effectiveConfig,
      validationConfig: _selectionValidation,
    );
    _activeOperationId = handle.operationId;

    state = state.copyWith(
      activeOperationId: handle.operationId,
      progress: ImageProcessingProgress(
        operationId: handle.operationId,
        currentFileIndex: 0,
        totalFiles: state.selectedImages.length,
        status: ImageProcessingStatus.processing,
        percentage: 0,
        message: 'Preparing compression...',
      ),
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
                ? 'Compression was cancelled.'
                : (batchResult.failedResults.firstOrNull?.errorMessage ??
                      'Unable to compress the selected image(s).'))
          : null,
    );

    await _recordHistory(
      batchResult: batchResult,
      toolName: toolName,
      preset: effectiveConfig.preset,
      finalStatus: finalStatus,
    );
  }

  /// Requests cooperative cancellation of the active compression operation.
  void cancelCompression() {
    final opId = state.activeOperationId;
    if (opId == null) return;
    ref.read(imageToolsRepositoryProvider).cancelOperation(opId);
  }

  /// Keeps an output explicitly (e.g. when user accepts an output larger than original).
  void keepOutput(String outputPath) {
    state = state.copyWith(
      keptOutputPaths: Set<String>.unmodifiable({
        ...state.keptOutputPaths,
        outputPath,
      }),
      feedbackMessage: 'Kept compressed output.',
      feedbackIsError: false,
    );
  }

  /// Discards an output file from app-managed storage without touching the original.
  Future<void> discardOutput(String outputPath) async {
    await ref
        .read(imageToolsRepositoryProvider)
        .deleteTemporaryFile(outputPath);
    if (!ref.mounted) return;
    final nextDiscarded = Set<String>.unmodifiable({
      ...state.discardedOutputPaths,
      outputPath,
    });
    state = state.copyWith(
      discardedOutputPaths: nextDiscarded,
      feedbackMessage: 'Discarded output. Original image is preserved.',
      feedbackIsError: false,
    );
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
    final targets = state.availableSuccessfulResults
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
    final paths = state.availableSuccessfulResults
        .map((r) => r.outputFile?.filePath)
        .whereType<String>()
        .toList(growable: false);
    if (paths.isEmpty || state.isExporting) return;
    state = state.copyWith(isExporting: true, clearFeedback: true);
    final outcome = await ref
        .read(imageExportAdapterServiceProvider)
        .shareMultipleImages(
          filePaths: paths,
          text: 'Compressed images from TechHub+',
        );
    if (!ref.mounted) return;
    state = state.copyWith(
      isExporting: false,
      feedbackMessage: outcome.isSuccess ? null : outcome.message,
      feedbackIsError: !outcome.isSuccess && !outcome.isCancelled,
    );
  }

  /// Clears results and resets for compressing another image cleanly.
  Future<void> compressAnother() async {
    await _progressSub?.cancel();
    _progressSub = null;
    cancelCompression();
    state = const ImageCompressorState();
  }

  void clearFeedback() {
    state = state.copyWith(clearFeedback: true);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  ImageFormat _effectiveFormatForPreview(CompressorOutputFormatOption option) {
    final explicit = option.toImageFormat();
    if (explicit != null) return explicit;
    return state.selectedImages.firstOrNull?.format ?? ImageFormat.jpeg;
  }

  ImageCompressorConfig _syncQualityForSelection(
    ImageCompressorConfig config,
    ImageFormat firstSourceFormat,
  ) {
    if (config.preset == ImageCompressorPreset.custom) return config;
    final resolved = config.outputFormat.resolveFor(firstSourceFormat);
    return config.copyWith(
      quality: config.preset.qualityForFormat(
        resolved,
        customQuality: config.quality,
      ),
    );
  }

  Future<void> _recordHistory({
    required ImageBatchProcessingResult batchResult,
    required String toolName,
    required ImageCompressorPreset preset,
    required ImageProcessingStatus finalStatus,
  }) async {
    // Never record failed or cancelled-without-success runs as successful.
    if (batchResult.successCount == 0) {
      if (!batchResult.wasCancelled) {
        final firstErr = batchResult.failedResults.firstOrNull?.errorCode;
        await ref
            .read(historyControllerProvider.notifier)
            .recordFailure(
              slug: ImageCompressorService.toolSlug,
              toolName: toolName,
              errorCode: _mapValidationCode(firstErr),
              durationMs: batchResult.totalDuration.inMilliseconds,
            );
      }
      return;
    }

    final firstSuccess = batchResult.successfulResults.first;
    final entry = ImageOperationHistoryEntry(
      toolId: ImageCompressorService.toolSlug,
      originalFileName: firstSuccess.originalFile.fileName,
      outputFileName: firstSuccess.outputFile?.fileName,
      outputPath: firstSuccess.outputFile?.filePath,
      originalSizeBytes: batchResult.totalOriginalBytes,
      outputSizeBytes: batchResult.totalOutputBytes,
      timestamp: DateTime.now().toUtc(),
      status: finalStatus,
      durationMs: batchResult.totalDuration.inMilliseconds,
    );

    final origStr = ImageFileSizeFormatter.formatBytes(
      batchResult.totalOriginalBytes,
    );
    final outStr = ImageFileSizeFormatter.formatBytes(
      batchResult.totalOutputBytes,
    );
    final summary = batchResult.totalRequested > 1
        ? '${preset.label} • ${batchResult.successCount}/${batchResult.totalRequested} • $origStr → $outStr'
        : '${preset.label} • ${firstSuccess.originalFile.fileName} • $origStr → $outStr';

    await ref
        .read(historyControllerProvider.notifier)
        .recordSuccess(
          slug: ImageCompressorService.toolSlug,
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

final imageCompressorControllerProvider =
    NotifierProvider<ImageCompressorController, ImageCompressorState>(
      ImageCompressorController.new,
    );
