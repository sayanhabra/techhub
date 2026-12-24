import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/background_remover/domain/models/background_removal_config.dart';
import 'package:techhub_app/features/image_tools/background_remover/domain/models/background_removal_model_metadata.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';

/// Explicit availability status of the on-device segmentation model.
enum BackgroundModelStatus {
  checking,
  unavailable,
  readyToLoad,
  loading,
  ready,
  error,
  disposed;

  bool get isUsable => this == ready || this == readyToLoad;
  bool get isLoading => this == checking || this == loading;
}

/// Lifecycle state for the Background Remover screen and inference pipeline.
enum BackgroundRemovalRunStatus {
  idle,
  selecting,
  loadingModel,
  processing,
  compositing,
  completed,
  failed,
  cancelled;

  bool get isBusy =>
      this == selecting ||
      this == loadingModel ||
      this == processing ||
      this == compositing;
}

@immutable
class BackgroundRemoverState {
  const BackgroundRemoverState({
    this.modelStatus = BackgroundModelStatus.checking,
    this.modelMetadata = BackgroundRemovalModelMetadata.unbundled,
    this.modelUnavailableReason,
    this.runStatus = BackgroundRemovalRunStatus.idle,
    this.selectedImage,
    this.config = const BackgroundRemovalConfig(),
    this.result,
    this.showOriginalPreview = false,
    this.errorMessage,
    this.feedbackMessage,
    this.feedbackIsError = false,
    this.isExporting = false,
  });

  final BackgroundModelStatus modelStatus;
  final BackgroundRemovalModelMetadata modelMetadata;
  final String? modelUnavailableReason;
  final BackgroundRemovalRunStatus runStatus;
  final ImageFileModel? selectedImage;
  final BackgroundRemovalConfig config;
  final ImageProcessingResult? result;
  final bool showOriginalPreview;
  final String? errorMessage;
  final String? feedbackMessage;
  final bool feedbackIsError;
  final bool isExporting;

  bool get isModelAvailable => modelStatus.isUsable;
  bool get isBusy => runStatus.isBusy || modelStatus.isLoading;
  bool get hasImage => selectedImage != null;

  bool get canRunRemoval =>
      isModelAvailable &&
      hasImage &&
      !isBusy &&
      !config.hasTransparencyFormatConflict;

  BackgroundRemoverState copyWith({
    BackgroundModelStatus? modelStatus,
    BackgroundRemovalModelMetadata? modelMetadata,
    String? modelUnavailableReason,
    bool clearUnavailableReason = false,
    BackgroundRemovalRunStatus? runStatus,
    ImageFileModel? selectedImage,
    bool clearSelectedImage = false,
    BackgroundRemovalConfig? config,
    ImageProcessingResult? result,
    bool clearResult = false,
    bool? showOriginalPreview,
    String? errorMessage,
    bool clearError = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    bool? feedbackIsError,
    bool? isExporting,
  }) {
    return BackgroundRemoverState(
      modelStatus: modelStatus ?? this.modelStatus,
      modelMetadata: modelMetadata ?? this.modelMetadata,
      modelUnavailableReason: clearUnavailableReason
          ? null
          : (modelUnavailableReason ?? this.modelUnavailableReason),
      runStatus: runStatus ?? this.runStatus,
      selectedImage: clearSelectedImage
          ? null
          : (selectedImage ?? this.selectedImage),
      config: config ?? this.config,
      result: clearResult ? null : (result ?? this.result),
      showOriginalPreview: showOriginalPreview ?? this.showOriginalPreview,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      feedbackIsError: feedbackIsError ?? this.feedbackIsError,
      isExporting: isExporting ?? this.isExporting,
    );
  }
}
