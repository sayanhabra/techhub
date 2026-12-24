import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/image_crop_config.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';

/// Lifecycle states required for the Phase 11.5 interactive crop editor.
enum ImageCropStatus {
  idle,
  loadingImage,
  ready,
  editing,
  applying,
  completed,
  failed,
  cancelled;

  bool get isBusy => this == loadingImage || this == applying;

  String get displayLabel => switch (this) {
    idle => 'Idle',
    loadingImage => 'Loading image',
    ready => 'Ready',
    editing => 'Editing',
    applying => 'Applying transformations',
    completed => 'Completed',
    failed => 'Failed',
    cancelled => 'Cancelled',
  };
}

/// Immutable Riverpod state keeping all crop/transform configuration outside UI widgets.
@immutable
class ImageCropState {
  const ImageCropState({
    this.status = ImageCropStatus.idle,
    this.selectedImage,
    this.config = const ImageCropConfig(),
    this.result,
    this.errorMessage,
    this.feedbackMessage,
    this.feedbackIsError = false,
    this.isExporting = false,
    this.activeOperationId,
  });

  final ImageCropStatus status;
  final ImageFileModel? selectedImage;
  final ImageCropConfig config;
  final ImageProcessingResult? result;
  final String? errorMessage;
  final String? feedbackMessage;
  final bool feedbackIsError;
  final bool isExporting;
  final String? activeOperationId;

  bool get hasImage => selectedImage != null;
  bool get isBusy => status.isBusy;

  ImageCropState copyWith({
    ImageCropStatus? status,
    ImageFileModel? selectedImage,
    bool clearSelectedImage = false,
    ImageCropConfig? config,
    ImageProcessingResult? result,
    bool clearResult = false,
    String? errorMessage,
    bool clearError = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    bool? feedbackIsError,
    bool? isExporting,
    String? activeOperationId,
    bool clearActiveOperationId = false,
  }) {
    return ImageCropState(
      status: status ?? this.status,
      selectedImage: clearSelectedImage
          ? null
          : (selectedImage ?? this.selectedImage),
      config: config ?? this.config,
      result: clearResult ? null : (result ?? this.result),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      feedbackIsError: feedbackIsError ?? this.feedbackIsError,
      isExporting: isExporting ?? this.isExporting,
      activeOperationId: clearActiveOperationId
          ? null
          : (activeOperationId ?? this.activeOperationId),
    );
  }
}
