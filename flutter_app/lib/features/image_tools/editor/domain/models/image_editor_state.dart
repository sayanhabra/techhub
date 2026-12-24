import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/editor/domain/enums/image_edit_action.dart';
import 'package:techhub_app/features/image_tools/editor/domain/models/image_edit_config.dart';

enum ImageEditorStatus {
  idle,
  loadingImage,
  ready,
  exporting,
  completed,
  failed;

  bool get isBusy => this == loadingImage || this == exporting;
}

@immutable
class ImageEditSnapshot {
  const ImageEditSnapshot({
    required this.action,
    required this.config,
  });

  final ImageEditAction action;
  final ImageEditConfig config;
}

/// Immutable state for the non-destructive Phase 11.7 Image Editor.
@immutable
class ImageEditorState {
  const ImageEditorState({
    this.status = ImageEditorStatus.idle,
    this.selectedImage,
    this.previewBytes,
    this.originalPreviewBytes,
    this.isRenderingPreview = false,
    this.showBeforeOriginal = false,
    this.config = const ImageEditConfig(),
    this.undoStack = const [],
    this.redoStack = const [],
    this.result,
    this.errorMessage,
    this.feedbackMessage,
    this.feedbackIsError = false,
    this.isExportingFile = false,
  });

  final ImageEditorStatus status;
  final ImageFileModel? selectedImage;

  /// Downsampled rendered preview bytes reflecting [config].
  final Uint8List? previewBytes;

  /// Downsampled unedited oriented preview bytes for instant before/after comparison.
  final Uint8List? originalPreviewBytes;

  final bool isRenderingPreview;
  final bool showBeforeOriginal;
  final ImageEditConfig config;
  final List<ImageEditSnapshot> undoStack;
  final List<ImageEditSnapshot> redoStack;
  final ImageProcessingResult? result;
  final String? errorMessage;
  final String? feedbackMessage;
  final bool feedbackIsError;
  final bool isExportingFile;

  bool get hasImage => selectedImage != null;
  bool get isBusy => status.isBusy;
  bool get canUndo => undoStack.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;

  ImageEditorState copyWith({
    ImageEditorStatus? status,
    ImageFileModel? selectedImage,
    bool clearSelectedImage = false,
    Uint8List? previewBytes,
    bool clearPreviewBytes = false,
    Uint8List? originalPreviewBytes,
    bool clearOriginalPreviewBytes = false,
    bool? isRenderingPreview,
    bool? showBeforeOriginal,
    ImageEditConfig? config,
    List<ImageEditSnapshot>? undoStack,
    List<ImageEditSnapshot>? redoStack,
    ImageProcessingResult? result,
    bool clearResult = false,
    String? errorMessage,
    bool clearError = false,
    String? feedbackMessage,
    bool clearFeedback = false,
    bool? feedbackIsError,
    bool? isExportingFile,
  }) {
    return ImageEditorState(
      status: status ?? this.status,
      selectedImage: clearSelectedImage
          ? null
          : (selectedImage ?? this.selectedImage),
      previewBytes: clearPreviewBytes
          ? null
          : (previewBytes ?? this.previewBytes),
      originalPreviewBytes: clearOriginalPreviewBytes
          ? null
          : (originalPreviewBytes ?? this.originalPreviewBytes),
      isRenderingPreview: isRenderingPreview ?? this.isRenderingPreview,
      showBeforeOriginal: showBeforeOriginal ?? this.showBeforeOriginal,
      config: config ?? this.config,
      undoStack: undoStack ?? this.undoStack,
      redoStack: redoStack ?? this.redoStack,
      result: clearResult ? null : (result ?? this.result),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      feedbackIsError: feedbackIsError ?? this.feedbackIsError,
      isExportingFile: isExportingFile ?? this.isExportingFile,
    );
  }
}
