import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/crop_aspect_ratio_preset.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/normalized_crop_rect.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_config.dart';
import 'package:techhub_app/features/image_tools/editor/data/repositories/image_editor_repository_impl.dart';
import 'package:techhub_app/features/image_tools/editor/data/services/image_editor_service.dart';
import 'package:techhub_app/features/image_tools/editor/domain/enums/image_edit_action.dart';
import 'package:techhub_app/features/image_tools/editor/domain/enums/image_filter_type.dart';
import 'package:techhub_app/features/image_tools/editor/domain/models/image_adjustment_model.dart';
import 'package:techhub_app/features/image_tools/editor/domain/models/image_edit_config.dart';
import 'package:techhub_app/features/image_tools/editor/domain/models/image_editor_state.dart';
import 'package:techhub_app/features/image_tools/editor/domain/repositories/image_editor_repository.dart';
import 'package:techhub_app/features/image_tools/presentation/providers/image_tools_providers.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_file_size_formatter.dart';

final imageEditorServiceProvider = Provider<ImageEditorService>((ref) {
  return ImageEditorService(fileService: ref.watch(imageFileServiceProvider));
});

final imageEditorRepositoryProvider = Provider<ImageEditorRepository>((ref) {
  return ImageEditorRepositoryImpl(
    service: ref.watch(imageEditorServiceProvider),
  );
});

/// Non-destructive Image Editor controller with debounced preview rendering
/// and capped undo/redo history stacks.
class ImageEditorController extends Notifier<ImageEditorState> {
  static const int _maxHistoryDepth = 25;
  static const Duration _previewDebounce = Duration(milliseconds: 120);

  Timer? _debounceTimer;
  int _renderGeneration = 0;

  @override
  ImageEditorState build() {
    ref.onDispose(() {
      _debounceTimer?.cancel();
      _renderGeneration++;
    });
    return const ImageEditorState();
  }

  Future<void> pickImage() async {
    if (state.isBusy) return;
    _debounceTimer?.cancel();
    _renderGeneration++;

    state = state.copyWith(
      status: ImageEditorStatus.loadingImage,
      clearError: true,
      clearFeedback: true,
      clearResult: true,
    );

    try {
      final toolsRepo = ref.read(imageToolsRepositoryProvider);
      final picked = await toolsRepo.pickSingleImage();
      if (!ref.mounted) return;
      if (picked == null) {
        state = state.copyWith(
          status: state.hasImage
              ? ImageEditorStatus.ready
              : ImageEditorStatus.idle,
        );
        return;
      }

      final validation = await toolsRepo.validateFile(
        picked.filePath,
        config: const ImageValidationConfig(allowAnimated: false),
      );
      if (!ref.mounted) return;
      if (!validation.isValid) {
        state = state.copyWith(
          status: ImageEditorStatus.failed,
          errorMessage: validation.userMessage ?? 'Unsupported image file.',
        );
        return;
      }

      final metadata = await toolsRepo.extractMetadata(picked.filePath);
      if (!ref.mounted) return;

      final previewBase = await ref
          .read(imageEditorRepositoryProvider)
          .preparePreviewBase(picked.filePath);
      if (!ref.mounted) return;

      final model = picked.copyWith(
        format: validation.detectedFormat,
        metadata: metadata,
      );
      final defaultFmt =
          ImageEditConfig.supportedOutputFormats.contains(model.format)
          ? model.format
          : ImageFormat.jpeg;

      state = ImageEditorState(
        status: ImageEditorStatus.ready,
        selectedImage: model,
        previewBytes: previewBase,
        originalPreviewBytes: previewBase,
        config: ImageEditConfig(outputFormat: defaultFmt),
      );
    } catch (error, stackTrace) {
      final mapped = ImageProcessingException.fromError(
        error,
        stackTrace: stackTrace,
      );
      if (ref.mounted) {
        state = state.copyWith(
          status: ImageEditorStatus.failed,
          errorMessage: mapped.userMessage,
        );
      }
    }
  }

  void applyFilter(ImageFilterType filter) {
    _commitEdit(
      ImageEditAction.filter,
      state.config.copyWith(filter: filter, adjustments: filter.adjustments),
    );
  }

  /// Updates an adjustment value while optionally pushing an undo snapshot.
  void updateAdjustments(
    ImageAdjustmentModel adjustments, {
    bool recordUndo = true,
  }) {
    final nextConfig = state.config.copyWith(
      adjustments: adjustments,
      filter: ImageFilterType.original,
    );
    if (recordUndo) {
      _commitEdit(ImageEditAction.adjust, nextConfig);
    } else {
      state = state.copyWith(config: nextConfig, showBeforeOriginal: false);
      _schedulePreviewRender();
    }
  }

  /// Pushes a single undo entry right before a continuous slider drag starts.
  void beginAdjustmentSession() {
    if (!state.hasImage) return;
    _pushUndo(ImageEditAction.adjust, state.config);
  }

  void rotateClockwise() {
    _commitEdit(
      ImageEditAction.rotate,
      state.config.copyWith(
        rotationTurns: state.config.rotationTurns + 1,
        cropRect: NormalizedCropRect.full,
      ),
    );
  }

  void rotateAnticlockwise() {
    _commitEdit(
      ImageEditAction.rotate,
      state.config.copyWith(
        rotationTurns: state.config.rotationTurns - 1,
        cropRect: NormalizedCropRect.full,
      ),
    );
  }

  void toggleFlipHorizontal() {
    _commitEdit(
      ImageEditAction.flip,
      state.config.copyWith(flipHorizontal: !state.config.flipHorizontal),
    );
  }

  void toggleFlipVertical() {
    _commitEdit(
      ImageEditAction.flip,
      state.config.copyWith(flipVertical: !state.config.flipVertical),
    );
  }

  void selectAspectPreset(CropAspectRatioPreset preset) {
    final meta = state.selectedImage?.metadata;
    var cropRect = NormalizedCropRect.full;
    if (meta != null) {
      final tDims = state.config.toCropConfig().transformedDimensions(
        meta.width,
        meta.height,
      );
      final origRatio = tDims.height > 0 ? tDims.width / tDims.height : null;
      final targetRatio = preset.resolveRatio(originalRatio: origRatio);
      if (targetRatio != null) {
        cropRect = NormalizedCropRect.centeredForAspectRatio(
          imageWidth: tDims.width.toDouble(),
          imageHeight: tDims.height.toDouble(),
          targetRatio: targetRatio,
        );
      }
    }
    _commitEdit(
      ImageEditAction.crop,
      state.config.copyWith(aspectPreset: preset, cropRect: cropRect),
    );
  }

  void updateCropRect(NormalizedCropRect rect) {
    if (!rect.isValid) return;
    state = state.copyWith(
      config: state.config.copyWith(cropRect: rect),
      showBeforeOriginal: false,
    );
    _schedulePreviewRender();
  }

  void setOutputFormat(ImageFormat format) {
    if (!ImageEditConfig.supportedOutputFormats.contains(format)) return;
    state = state.copyWith(
      config: state.config.copyWith(outputFormat: format),
      clearError: true,
    );
  }

  void setQuality(int quality) {
    state = state.copyWith(config: state.config.copyWith(quality: quality));
  }

  void setStripMetadata(bool strip) {
    state = state.copyWith(
      config: state.config.copyWith(stripMetadata: strip),
    );
  }

  void toggleBeforeOriginal(bool showOriginal) {
    state = state.copyWith(showBeforeOriginal: showOriginal);
  }

  void undo() {
    if (!state.canUndo) return;
    final undoCopy = List<ImageEditSnapshot>.from(state.undoStack);
    final previous = undoCopy.removeLast();
    final redoCopy = <ImageEditSnapshot>[
      ...state.redoStack,
      ImageEditSnapshot(action: previous.action, config: state.config),
    ];
    state = state.copyWith(
      config: previous.config,
      undoStack: List<ImageEditSnapshot>.unmodifiable(undoCopy),
      redoStack: List<ImageEditSnapshot>.unmodifiable(redoCopy),
      showBeforeOriginal: false,
    );
    _schedulePreviewRender(immediate: true);
  }

  void redo() {
    if (!state.canRedo) return;
    final redoCopy = List<ImageEditSnapshot>.from(state.redoStack);
    final next = redoCopy.removeLast();
    final undoCopy = <ImageEditSnapshot>[
      ...state.undoStack,
      ImageEditSnapshot(action: next.action, config: state.config),
    ];
    state = state.copyWith(
      config: next.config,
      undoStack: List<ImageEditSnapshot>.unmodifiable(undoCopy),
      redoStack: List<ImageEditSnapshot>.unmodifiable(redoCopy),
      showBeforeOriginal: false,
    );
    _schedulePreviewRender(immediate: true);
  }

  void resetEdits() {
    if (!state.hasImage || !state.config.hasEdits) return;
    _commitEdit(
      ImageEditAction.reset,
      ImageEditConfig(
        outputFormat: state.config.outputFormat,
        quality: state.config.quality,
        stripMetadata: state.config.stripMetadata,
      ),
    );
  }

  Future<void> exportImage({required String toolName}) async {
    final file = state.selectedImage;
    if (file == null || state.isBusy) return;

    state = state.copyWith(
      status: ImageEditorStatus.exporting,
      clearError: true,
      clearFeedback: true,
      clearResult: true,
    );

    final result = await ref
        .read(imageEditorRepositoryProvider)
        .exportEditedImage(originalFile: file, config: state.config);

    if (!ref.mounted) return;

    if (!result.isSuccess) {
      state = state.copyWith(
        status: ImageEditorStatus.failed,
        errorMessage: result.errorMessage ?? 'Unable to export edited image.',
      );
      return;
    }

    state = state.copyWith(
      status: ImageEditorStatus.completed,
      result: result,
    );

    // Record ONLY successfully exported images.
    final dims = result.outputDimensions?.formatted ?? '';
    final size = ImageFileSizeFormatter.formatBytes(result.outputSizeBytes ?? 0);
    await ref
        .read(historyControllerProvider.notifier)
        .recordSuccess(
          slug: ImageEditorService.toolSlug,
          toolName: toolName,
          summary: '$dims • $size',
          durationMs: result.duration.inMilliseconds,
        );
  }

  Future<void> saveToGallery() async {
    final outputFile = state.result?.outputFile;
    if (outputFile == null || state.isExportingFile) return;
    state = state.copyWith(isExportingFile: true, clearFeedback: true);
    final outcome = await ref
        .read(imageExportAdapterServiceProvider)
        .saveToGallery(
          filePath: outputFile.filePath,
          suggestedFileName: outputFile.fileName,
        );
    if (!ref.mounted) return;
    state = state.copyWith(
      isExportingFile: false,
      feedbackMessage: outcome.message,
      feedbackIsError: !outcome.isSuccess,
    );
  }

  Future<void> shareOutput() async {
    final outputFile = state.result?.outputFile;
    if (outputFile == null || state.isExportingFile) return;
    state = state.copyWith(isExportingFile: true, clearFeedback: true);
    final outcome = await ref
        .read(imageExportAdapterServiceProvider)
        .shareSingleImage(
          filePath: outputFile.filePath,
          text: outputFile.fileName,
        );
    if (!ref.mounted) return;
    state = state.copyWith(
      isExportingFile: false,
      feedbackMessage: outcome.isSuccess ? null : outcome.message,
      feedbackIsError: !outcome.isSuccess && !outcome.isCancelled,
    );
  }

  void backToEditor() {
    state = state.copyWith(
      status: state.hasImage ? ImageEditorStatus.ready : ImageEditorStatus.idle,
      clearResult: true,
      clearError: true,
      clearFeedback: true,
    );
  }

  void resetAll() {
    _debounceTimer?.cancel();
    _renderGeneration++;
    state = const ImageEditorState();
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void clearFeedback() {
    state = state.copyWith(clearFeedback: true);
  }

  void _commitEdit(ImageEditAction action, ImageEditConfig nextConfig) {
    if (nextConfig == state.config) return;
    _pushUndo(action, state.config);
    state = state.copyWith(
      config: nextConfig,
      redoStack: const [],
      showBeforeOriginal: false,
      clearError: true,
    );
    _schedulePreviewRender();
  }

  void _pushUndo(ImageEditAction action, ImageEditConfig snapshot) {
    final nextUndo = <ImageEditSnapshot>[
      ...state.undoStack,
      ImageEditSnapshot(action: action, config: snapshot),
    ];
    if (nextUndo.length > _maxHistoryDepth) {
      nextUndo.removeAt(0);
    }
    state = state.copyWith(
      undoStack: List<ImageEditSnapshot>.unmodifiable(nextUndo),
      redoStack: const [],
    );
  }

  void _schedulePreviewRender({bool immediate = false}) {
    final base = state.originalPreviewBytes;
    if (base == null) return;
    _debounceTimer?.cancel();
    if (immediate) {
      _runPreviewRender(base, state.config);
      return;
    }
    _debounceTimer = Timer(_previewDebounce, () {
      if (ref.mounted) {
        _runPreviewRender(base, state.config);
      }
    });
  }

  Future<void> _runPreviewRender(
    Uint8List baseBytes,
    ImageEditConfig config,
  ) async {
    final gen = ++_renderGeneration;
    if (!config.hasEdits) {
      state = state.copyWith(
        previewBytes: state.originalPreviewBytes,
        isRenderingPreview: false,
      );
      return;
    }

    state = state.copyWith(isRenderingPreview: true);
    final rendered = await ref
        .read(imageEditorRepositoryProvider)
        .renderPreview(previewBaseBytes: baseBytes, config: config);

    if (!ref.mounted || gen != _renderGeneration) return;
    state = state.copyWith(
      previewBytes: rendered ?? state.previewBytes,
      isRenderingPreview: false,
    );
  }
}

final imageEditorControllerProvider =
    NotifierProvider<ImageEditorController, ImageEditorState>(
      ImageEditorController.new,
    );
