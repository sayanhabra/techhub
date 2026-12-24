import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/converter/domain/models/image_converter_config.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_processing_status.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_progress.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';

/// Immutable UI & lifecycle state for the Phase 11.4 Image Converter.
@immutable
class ImageConverterState {
  const ImageConverterState({
    this.selectedImages = const [],
    this.config = const ImageConverterConfig(),
    this.status = ImageProcessingStatus.idle,
    this.progress,
    this.batchResult,
    this.errorMessage,
    this.skippedMessages = const [],
    this.feedbackMessage,
    this.feedbackIsError = false,
    this.isExporting = false,
    this.showOriginalPreview = false,
    this.activeOperationId,
  });

  final List<ImageFileModel> selectedImages;
  final ImageConverterConfig config;
  final ImageProcessingStatus status;
  final ImageProcessingProgress? progress;
  final ImageBatchProcessingResult? batchResult;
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

  List<ImageProcessingResult> get successfulResults =>
      (batchResult?.results ?? const [])
          .where((r) => r.isSuccess)
          .toList(growable: false);

  List<ImageProcessingResult> get failedResults =>
      (batchResult?.results ?? const [])
          .where((r) => !r.isSuccess)
          .toList(growable: false);

  ImageProcessingResult? get singleResult {
    final all = batchResult?.results ?? const [];
    if (all.length == 1 && (batchResult?.totalRequested ?? 0) <= 1) {
      return all.first;
    }
    return null;
  }

  ImageConverterState copyWith({
    List<ImageFileModel>? selectedImages,
    ImageConverterConfig? config,
    ImageProcessingStatus? status,
    ImageProcessingProgress? progress,
    bool clearProgress = false,
    ImageBatchProcessingResult? batchResult,
    bool clearBatchResult = false,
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
    return ImageConverterState(
      selectedImages: selectedImages ?? this.selectedImages,
      config: config ?? this.config,
      status: status ?? this.status,
      progress: clearProgress ? null : (progress ?? this.progress),
      batchResult: clearBatchResult ? null : (batchResult ?? this.batchResult),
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
