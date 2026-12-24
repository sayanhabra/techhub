import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/image_tools/crop/data/services/image_crop_service.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/crop_aspect_ratio_preset.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/image_crop_config.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/image_crop_state.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/normalized_crop_rect.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_config.dart';
import 'package:techhub_app/features/image_tools/domain/repositories/image_tools_repository.dart';
import 'package:techhub_app/features/image_tools/presentation/providers/image_tools_providers.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';

/// Dedicated Riverpod controller keeping all crop, rotate & flip configuration
/// outside the widget tree.
class ImageCropController extends Notifier<ImageCropState> {
  ImageCancellationToken? _activeToken;

  @override
  ImageCropState build() {
    ref.onDispose(() {
      _activeToken?.requestCancellation();
      _activeToken = null;
    });
    return const ImageCropState();
  }

  Future<void> pickImage() async {
    if (state.isBusy) return;
    state = state.copyWith(
      status: ImageCropStatus.loadingImage,
      clearError: true,
      clearFeedback: true,
      clearResult: true,
    );

    try {
      final repo = ref.read(imageToolsRepositoryProvider);
      final picked = await repo.pickSingleImage();
      if (!ref.mounted) return;
      if (picked == null) {
        state = state.copyWith(
          status: state.hasImage ? ImageCropStatus.ready : ImageCropStatus.idle,
        );
        return;
      }

      final validation = await repo.validateFile(
        picked.filePath,
        config: const ImageValidationConfig(allowAnimated: false),
      );
      if (!ref.mounted) return;
      if (!validation.isValid) {
        state = state.copyWith(
          status: ImageCropStatus.failed,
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

      final defaultFormat =
          ImageCropConfig.supportedOutputFormats.contains(model.format)
          ? model.format
          : ImageFormat.jpeg;

      state = ImageCropState(
        status: ImageCropStatus.ready,
        selectedImage: model,
        config: ImageCropConfig(outputFormat: defaultFormat),
      );
    } catch (error, stackTrace) {
      final mapped = ImageProcessingException.fromError(
        error,
        stackTrace: stackTrace,
      );
      if (ref.mounted) {
        state = state.copyWith(
          status: ImageCropStatus.failed,
          errorMessage: mapped.userMessage,
        );
      }
    }
  }

  void selectAspectPreset(CropAspectRatioPreset preset) {
    final image = state.selectedImage;
    final meta = image?.metadata;
    var nextConfig = state.config.copyWith(aspectPreset: preset);
    if (meta != null) {
      final targetRatio = nextConfig.resolvedAspectRatio(
        meta.width,
        meta.height,
      );
      final tDims = nextConfig.transformedDimensions(meta.width, meta.height);
      nextConfig = nextConfig.copyWith(
        cropRect: targetRatio == null
            ? NormalizedCropRect.full
            : NormalizedCropRect.centeredForAspectRatio(
                imageWidth: tDims.width.toDouble(),
                imageHeight: tDims.height.toDouble(),
                targetRatio: targetRatio,
              ),
      );
    }
    state = state.copyWith(
      status: ImageCropStatus.editing,
      config: nextConfig,
      clearError: true,
    );
  }

  void setCustomAspectRatio({double? width, double? height}) {
    var nextConfig = state.config.copyWith(
      aspectPreset: CropAspectRatioPreset.custom,
      customRatioWidth: width,
      clearCustomRatioWidth: width == null,
      customRatioHeight: height,
      clearCustomRatioHeight: height == null,
    );
    final meta = state.selectedImage?.metadata;
    if (meta != null) {
      final ratio = nextConfig.resolvedAspectRatio(meta.width, meta.height);
      if (ratio != null && ratio > 0) {
        final tDims = nextConfig.transformedDimensions(meta.width, meta.height);
        nextConfig = nextConfig.copyWith(
          cropRect: NormalizedCropRect.centeredForAspectRatio(
            imageWidth: tDims.width.toDouble(),
            imageHeight: tDims.height.toDouble(),
            targetRatio: ratio,
          ),
        );
      }
    }
    state = state.copyWith(
      status: ImageCropStatus.editing,
      config: nextConfig,
      clearError: true,
    );
  }

  void updateCropRect(NormalizedCropRect rect) {
    if (!rect.isValid) return;
    state = state.copyWith(
      status: ImageCropStatus.editing,
      config: state.config.copyWith(cropRect: rect),
      clearError: true,
    );
  }

  void rotateClockwise() {
    _applyRotationDelta(1);
  }

  void rotateAnticlockwise() {
    _applyRotationDelta(-1);
  }

  void _applyRotationDelta(int delta) {
    final nextTurns = state.config.rotationTurns + delta;
    var nextConfig = state.config.copyWith(
      rotationTurns: nextTurns,
      cropRect: NormalizedCropRect.full,
    );
    final meta = state.selectedImage?.metadata;
    if (meta != null) {
      final ratio = nextConfig.resolvedAspectRatio(meta.width, meta.height);
      if (ratio != null && ratio > 0) {
        final tDims = nextConfig.transformedDimensions(meta.width, meta.height);
        nextConfig = nextConfig.copyWith(
          cropRect: NormalizedCropRect.centeredForAspectRatio(
            imageWidth: tDims.width.toDouble(),
            imageHeight: tDims.height.toDouble(),
            targetRatio: ratio,
          ),
        );
      }
    }
    state = state.copyWith(
      status: ImageCropStatus.editing,
      config: nextConfig,
      clearError: true,
    );
  }

  void toggleFlipHorizontal() {
    state = state.copyWith(
      status: ImageCropStatus.editing,
      config: state.config.copyWith(
        flipHorizontal: !state.config.flipHorizontal,
      ),
      clearError: true,
    );
  }

  void toggleFlipVertical() {
    state = state.copyWith(
      status: ImageCropStatus.editing,
      config: state.config.copyWith(flipVertical: !state.config.flipVertical),
      clearError: true,
    );
  }

  void setOutputFormat(ImageFormat format) {
    if (!ImageCropConfig.supportedOutputFormats.contains(format)) return;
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

  void resetTransformations() {
    if (!state.hasImage) return;
    state = state.copyWith(
      status: ImageCropStatus.ready,
      config: ImageCropConfig(
        outputFormat: state.config.outputFormat,
        quality: state.config.quality,
        stripMetadata: state.config.stripMetadata,
      ),
      clearError: true,
    );
  }

  Future<void> apply({required String toolName}) async {
    final file = state.selectedImage;
    if (file == null || state.isBusy) return;

    final opId = 'crop_${DateTime.now().microsecondsSinceEpoch}';
    final token = ImageCancellationToken();
    _activeToken = token;

    state = state.copyWith(
      status: ImageCropStatus.applying,
      activeOperationId: opId,
      clearError: true,
      clearFeedback: true,
      clearResult: true,
    );

    final result = await ref
        .read(imageCropServiceProvider)
        .applyTransformations(
          file: file,
          config: state.config,
          token: token,
        );

    _activeToken = null;
    if (!ref.mounted) return;

    if (result.isCancelled || token.isCancellationRequested) {
      state = state.copyWith(
        status: ImageCropStatus.cancelled,
        clearActiveOperationId: true,
        feedbackMessage: 'Transformation cancelled.',
        feedbackIsError: false,
      );
      return;
    }

    if (!result.isSuccess) {
      state = state.copyWith(
        status: ImageCropStatus.failed,
        clearActiveOperationId: true,
        errorMessage: result.errorMessage ?? 'Unable to apply crop.',
      );
      await ref
          .read(historyControllerProvider.notifier)
          .recordFailure(
            slug: ImageCropService.toolSlug,
            toolName: toolName,
            errorCode: _mapValidationCode(result.errorCode),
            durationMs: result.duration.inMilliseconds,
          );
      return;
    }

    state = state.copyWith(
      status: ImageCropStatus.completed,
      clearActiveOperationId: true,
      result: result,
    );

    final outDims = result.outputDimensions?.formatted ?? '';
    final outFormat = result.outputFile?.format.label ?? '';
    await ref
        .read(historyControllerProvider.notifier)
        .recordSuccess(
          slug: ImageCropService.toolSlug,
          toolName: toolName,
          summary:
              '${state.config.rotationDegreesCw}° • $outDims • $outFormat',
          durationMs: result.duration.inMilliseconds,
        );
  }

  void cancelOperation() {
    if (!state.isBusy) return;
    _activeToken?.requestCancellation();
    state = state.copyWith(status: ImageCropStatus.cancelled);
  }

  Future<void> saveToGallery() async {
    final outputFile = state.result?.outputFile;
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

  Future<void> shareOutput() async {
    final outputFile = state.result?.outputFile;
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

  void editAgain() {
    state = state.copyWith(
      status: state.hasImage ? ImageCropStatus.editing : ImageCropStatus.idle,
      clearResult: true,
      clearError: true,
      clearFeedback: true,
    );
  }

  void resetAll() {
    _activeToken?.requestCancellation();
    _activeToken = null;
    state = const ImageCropState();
  }

  void clearFeedback() {
    state = state.copyWith(clearFeedback: true);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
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

final imageCropControllerProvider =
    NotifierProvider<ImageCropController, ImageCropState>(
      ImageCropController.new,
    );
