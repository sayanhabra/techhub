import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/passport_photo/domain/models/passport_photo_config.dart';

/// Step-based workflow index for the Phase 11.8 Passport Size Photo Maker.
enum PassportStep {
  selectPhoto('Select photo'),
  selectSize('Photo size'),
  adjustPortrait('Adjust portrait'),
  selectBackground('Background'),
  selectDpi('DPI & quality'),
  preview('Preview'),
  sheet('Printable sheet'),
  export('Save & share');

  const PassportStep(this.title);

  final String title;
}

@immutable
class PassportPhotoState {
  const PassportPhotoState({
    this.step = PassportStep.selectPhoto,
    this.selectedImage,
    this.config = const PassportPhotoConfig(),
    this.isBgRemovalAvailable = false,
    this.bgRemovalUnavailableReason,
    this.singleResult,
    this.sheetResult,
    this.isBusy = false,
    this.isExporting = false,
    this.errorMessage,
    this.feedbackMessage,
    this.feedbackIsError = false,
  });

  final PassportStep step;
  final ImageFileModel? selectedImage;
  final PassportPhotoConfig config;
  final bool isBgRemovalAvailable;
  final String? bgRemovalUnavailableReason;
  final ImageProcessingResult? singleResult;
  final ImageProcessingResult? sheetResult;
  final bool isBusy;
  final bool isExporting;
  final String? errorMessage;
  final String? feedbackMessage;
  final bool feedbackIsError;

  bool get hasImage => selectedImage != null;

  PassportPhotoState copyWith({
    PassportStep? step,
    ImageFileModel? selectedImage,
    bool clearSelectedImage = false,
    PassportPhotoConfig? config,
    bool? isBgRemovalAvailable,
    String? bgRemovalUnavailableReason,
    bool clearBgReason = false,
    ImageProcessingResult? singleResult,
    bool clearSingleResult = false,
    ImageProcessingResult? sheetResult,
    bool clearSheetResult = false,
    bool? isBusy,
    bool? isExporting,
    String? errorMessage,
    bool clearError = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    bool? feedbackIsError,
  }) {
    return PassportPhotoState(
      step: step ?? this.step,
      selectedImage: clearSelectedImage
          ? null
          : (selectedImage ?? this.selectedImage),
      config: config ?? this.config,
      isBgRemovalAvailable: isBgRemovalAvailable ?? this.isBgRemovalAvailable,
      bgRemovalUnavailableReason: clearBgReason
          ? null
          : (bgRemovalUnavailableReason ?? this.bgRemovalUnavailableReason),
      singleResult: clearSingleResult
          ? null
          : (singleResult ?? this.singleResult),
      sheetResult: clearSheetResult ? null : (sheetResult ?? this.sheetResult),
      isBusy: isBusy ?? this.isBusy,
      isExporting: isExporting ?? this.isExporting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      feedbackIsError: feedbackIsError ?? this.feedbackIsError,
    );
  }
}
