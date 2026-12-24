import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/compressor/domain/models/image_compressor_config.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_processing_status.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_progress.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';

/// Immutable UI & lifecycle state for the Phase 11.2 Image Compressor screen.
@immutable
class ImageCompressorState {
  const ImageCompressorState({
    this.selectedImages = const [],
    this.config = const ImageCompressorConfig(),
    this.status = ImageProcessingStatus.idle,
    this.progress,
    this.batchResult,
    this.keptOutputPaths = const {},
    this.discardedOutputPaths = const {},
    this.errorMessage,
    this.skippedMessages = const [],
    this.feedbackMessage,
    this.feedbackIsError = false,
    this.isExporting = false,
    this.showOriginalPreview = false,
    this.activeOperationId,
  });

  final List<ImageFileModel> selectedImages;
  final ImageCompressorConfig config;
  final ImageProcessingStatus status;
  final ImageProcessingProgress? progress;
  final ImageBatchProcessingResult? batchResult;

  /// Outputs explicitly kept by the user (e.g., when output >= original size).
  final Set<String> keptOutputPaths;

  /// Outputs explicitly discarded by the user (deleted from app-managed storage).
  final Set<String> discardedOutputPaths;

  final String? errorMessage;
  final List<String> skippedMessages;
  final String? feedbackMessage;
  final bool feedbackIsError;
  final bool isExporting;
  final bool showOriginalPreview;
  final String? activeOperationId;

  bool get isBusy => status.isBusy;
  bool get hasSelection => selectedImages.isNotEmpty;
  bool get isSingleMode => selectedImages.length == 1;
  bool get isBatchMode => selectedImages.length > 1;
  bool get hasResults => batchResult != null && batchResult!.results.isNotEmpty;

  List<ImageProcessingResult> get visibleResults {
    final all = batchResult?.results ?? const [];
    return all
        .where((r) {
          final outPath = r.outputFile?.filePath;
          return outPath == null || !discardedOutputPaths.contains(outPath);
        })
        .toList(growable: false);
  }

  List<ImageProcessingResult> get availableSuccessfulResults {
    return visibleResults.where((r) => r.isSuccess).toList(growable: false);
  }

  ImageProcessingResult? get singleResult {
    final visible = visibleResults;
    if (visible.length == 1 && (batchResult?.totalRequested ?? 0) <= 1) {
      return visible.first;
    }
    return null;
  }

  ImageCompressorState copyWith({
    List<ImageFileModel>? selectedImages,
    ImageCompressorConfig? config,
    ImageProcessingStatus? status,
    ImageProcessingProgress? progress,
    bool clearProgress = false,
    ImageBatchProcessingResult? batchResult,
    bool clearBatchResult = false,
    Set<String>? keptOutputPaths,
    Set<String>? discardedOutputPaths,
    String? errorMessage,
    bool clearError = false,
    List<String>? skippedMessages,
    String? feedbackMessage,
    bool clearFeedback = false,
    bool? feedbackIsError,
    bool? isExporting,
    bool? showOriginalPreview,
    String? activeOperationId,
    bool clearActiveOperationId = false,
  }) {
    return ImageCompressorState(
      selectedImages: selectedImages ?? this.selectedImages,
      config: config ?? this.config,
      status: status ?? this.status,
      progress: clearProgress ? null : (progress ?? this.progress),
      batchResult: clearBatchResult ? null : (batchResult ?? this.batchResult),
      keptOutputPaths: keptOutputPaths ?? this.keptOutputPaths,
      discardedOutputPaths: discardedOutputPaths ?? this.discardedOutputPaths,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      skippedMessages: skippedMessages ?? this.skippedMessages,
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      feedbackIsError: feedbackIsError ?? this.feedbackIsError,
      isExporting: isExporting ?? this.isExporting,
      showOriginalPreview: showOriginalPreview ?? this.showOriginalPreview,
      activeOperationId: clearActiveOperationId
          ? null
          : (activeOperationId ?? this.activeOperationId),
    );
  }
}
