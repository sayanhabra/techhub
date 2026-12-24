import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/image_tools/background_remover/data/services/background_compositor_service.dart';
import 'package:techhub_app/features/image_tools/background_remover/data/services/background_remover_executor.dart';
import 'package:techhub_app/features/image_tools/background_remover/domain/models/background_removal_config.dart';
import 'package:techhub_app/features/image_tools/background_remover/domain/models/background_removal_state.dart';
import 'package:techhub_app/features/image_tools/background_remover/domain/services/background_removal_engine.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_config.dart';
import 'package:techhub_app/features/image_tools/domain/repositories/image_tools_repository.dart';
import 'package:techhub_app/features/image_tools/presentation/providers/image_tools_providers.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';

/// Overridable on-device segmentation engine provider.
///
/// Defaults honestly to [UnavailableBackgroundRemovalEngine] until a verified,
/// commercially licensed model binary and ML runtime dependency are bundled.
final backgroundRemovalEngineProvider = Provider<BackgroundRemovalEngine>((
  ref,
) {
  final engine = const UnavailableBackgroundRemovalEngine();
  ref.onDispose(() {
    engine.dispose();
  });
  return engine;
});

final backgroundCompositorServiceProvider =
    Provider<BackgroundCompositorService>((ref) {
      return BackgroundCompositorService(
        fileService: ref.watch(imageFileServiceProvider),
      );
    });

/// Riverpod controller managing model availability lifecycle, background removal
/// pipeline execution, cancellation, compositing options, export, and history.
class BackgroundRemoverController extends Notifier<BackgroundRemoverState> {
  ImageCancellationToken? _activeToken;

  @override
  BackgroundRemoverState build() {
    ref.onDispose(() {
      _activeToken?.requestCancellation();
      _activeToken = null;
    });
    Future.microtask(_checkModelAvailability);
    return const BackgroundRemoverState();
  }

  Future<void> _checkModelAvailability() async {
    final engine = ref.read(backgroundRemovalEngineProvider);
    final availability = await engine.checkAvailability();
    if (!ref.mounted) return;
    if (!availability.isAvailable) {
      state = state.copyWith(
        modelStatus: BackgroundModelStatus.unavailable,
        modelMetadata: engine.metadata,
        modelUnavailableReason: availability.reason,
      );
      return;
    }
    state = state.copyWith(
      modelStatus: BackgroundModelStatus.readyToLoad,
      modelMetadata: engine.metadata,
      clearUnavailableReason: true,
    );
  }

  Future<void> pickImage() async {
    if (state.runStatus.isBusy) return;
    state = state.copyWith(
      runStatus: BackgroundRemovalRunStatus.selecting,
      clearError: true,
      clearFeedback: true,
      clearResult: true,
    );

    try {
      final repo = ref.read(imageToolsRepositoryProvider);
      final picked = await repo.pickSingleImage();
      if (!ref.mounted) return;
      if (picked == null) {
        state = state.copyWith(runStatus: BackgroundRemovalRunStatus.idle);
        return;
      }

      final validation = await repo.validateFile(
        picked.filePath,
        config: const ImageValidationConfig(allowAnimated: false),
      );
      if (!ref.mounted) return;
      if (!validation.isValid) {
        state = state.copyWith(
          runStatus: BackgroundRemovalRunStatus.failed,
          errorMessage: validation.userMessage ?? 'Unsupported image file.',
        );
        return;
      }

      final metadata = await repo.extractMetadata(picked.filePath);
      if (!ref.mounted) return;

      state = state.copyWith(
        selectedImage: picked.copyWith(
          format: validation.detectedFormat,
          metadata: metadata,
        ),
        runStatus: BackgroundRemovalRunStatus.idle,
        showOriginalPreview: false,
      );
    } catch (error, stackTrace) {
      final mapped = ImageProcessingException.fromError(
        error,
        stackTrace: stackTrace,
      );
      if (ref.mounted) {
        state = state.copyWith(
          runStatus: BackgroundRemovalRunStatus.failed,
          errorMessage: mapped.userMessage,
        );
      }
    }
  }

  Future<void> pickBackgroundImage() async {
    if (state.runStatus.isBusy) return;
    try {
      final repo = ref.read(imageToolsRepositoryProvider);
      final picked = await repo.pickSingleImage();
      if (!ref.mounted || picked == null) return;
      final validation = await repo.validateFile(
        picked.filePath,
        config: const ImageValidationConfig(allowAnimated: false),
      );
      if (!ref.mounted) return;
      if (!validation.isValid) {
        state = state.copyWith(
          errorMessage: validation.userMessage ?? 'Unsupported background image.',
        );
        return;
      }
      state = state.copyWith(
        config: state.config.copyWith(
          mode: BackgroundReplacementMode.backgroundImage,
          backgroundImagePath: picked.filePath,
        ),
        clearError: true,
      );
    } catch (error) {
      final mapped = ImageProcessingException.fromError(error);
      if (ref.mounted) {
        state = state.copyWith(errorMessage: mapped.userMessage);
      }
    }
  }

  void setBackgroundMode(BackgroundReplacementMode mode) {
    final nextFormat =
        mode == BackgroundReplacementMode.transparent &&
            !state.config.outputFormat.supportsTransparency
        ? ImageFormat.png
        : state.config.outputFormat;
    state = state.copyWith(
      config: state.config.copyWith(mode: mode, outputFormat: nextFormat),
      clearError: true,
    );
  }

  void setCustomColor(Color color) {
    state = state.copyWith(
      config: state.config.copyWith(
        mode: BackgroundReplacementMode.customColor,
        customColor: color,
      ),
      clearError: true,
    );
  }

  void setEdgeSmoothing(int radius) {
    state = state.copyWith(
      config: state.config.copyWith(edgeSmoothingRadius: radius),
    );
  }

  void setOutputFormat(ImageFormat format) {
    if (!BackgroundRemovalConfig.supportedOutputFormats.contains(format)) {
      return;
    }
    state = state.copyWith(
      config: state.config.copyWith(outputFormat: format),
      clearError: true,
    );
  }

  void setQuality(int quality) {
    state = state.copyWith(config: state.config.copyWith(quality: quality));
  }

  void togglePreviewMode(bool showOriginal) {
    state = state.copyWith(showOriginalPreview: showOriginal);
  }

  /// Executes the full 10-step on-device background removal pipeline when a
  /// verified segmentation engine is available.
  Future<void> removeBackground({required String toolName}) async {
    if (!state.isModelAvailable) {
      state = state.copyWith(
        errorMessage:
            state.modelUnavailableReason ??
            'On-device background removal model is not available in this build.',
      );
      return;
    }
    final image = state.selectedImage;
    if (image == null || state.isBusy) return;

    if (state.config.hasTransparencyFormatConflict) {
      state = state.copyWith(
        errorMessage:
            'JPEG does not support transparency. Select PNG/WebP or choose an opaque background.',
      );
      return;
    }

    final token = ImageCancellationToken();
    _activeToken = token;
    final engine = ref.read(backgroundRemovalEngineProvider);

    try {
      if (state.modelStatus == BackgroundModelStatus.readyToLoad) {
        state = state.copyWith(
          modelStatus: BackgroundModelStatus.loading,
          runStatus: BackgroundRemovalRunStatus.loadingModel,
          clearError: true,
          clearFeedback: true,
          clearResult: true,
        );
        await engine.initialize();
        if (!ref.mounted) return;
        state = state.copyWith(modelStatus: BackgroundModelStatus.ready);
      }

      if (token.isCancellationRequested) {
        state = state.copyWith(runStatus: BackgroundRemovalRunStatus.cancelled);
        return;
      }

      state = state.copyWith(
        runStatus: BackgroundRemovalRunStatus.processing,
        clearError: true,
        clearResult: true,
      );

      final bytes = await File(image.filePath).readAsBytes();
      final mask = await engine.segmentSubject(
        orientedImageBytes: bytes,
        token: token,
      );
      if (!ref.mounted) return;

      if (token.isCancellationRequested) {
        state = state.copyWith(runStatus: BackgroundRemovalRunStatus.cancelled);
        return;
      }

      state = state.copyWith(runStatus: BackgroundRemovalRunStatus.compositing);
      final result = await ref
          .read(backgroundCompositorServiceProvider)
          .compositeAndSave(
            originalFile: image,
            orientedSourceBytes: bytes,
            mask: mask,
            config: state.config,
          );
      if (!ref.mounted) return;

      if (!result.isSuccess) {
        state = state.copyWith(
          runStatus: BackgroundRemovalRunStatus.failed,
          errorMessage:
              result.errorMessage ?? 'Background removal failed.',
        );
        await ref
            .read(historyControllerProvider.notifier)
            .recordFailure(
              slug: BackgroundRemoverExecutor.toolSlug,
              toolName: toolName,
              errorCode: ToolValidationCode.executionFailed,
              durationMs: result.duration.inMilliseconds,
            );
        return;
      }

      state = state.copyWith(
        runStatus: BackgroundRemovalRunStatus.completed,
        result: result,
        showOriginalPreview: false,
      );

      final outFmt = result.outputFile?.format.label ?? 'PNG';
      await ref
          .read(historyControllerProvider.notifier)
          .recordSuccess(
            slug: BackgroundRemoverExecutor.toolSlug,
            toolName: toolName,
            summary: '${state.config.mode.label} • $outFmt',
            durationMs: result.duration.inMilliseconds,
          );
    } catch (error, stackTrace) {
      final mapped = ImageProcessingException.fromError(
        error,
        stackTrace: stackTrace,
      );
      if (ref.mounted) {
        state = state.copyWith(
          modelStatus: state.modelStatus == BackgroundModelStatus.loading
              ? BackgroundModelStatus.error
              : state.modelStatus,
          runStatus: BackgroundRemovalRunStatus.failed,
          errorMessage: mapped.userMessage,
        );
      }
    } finally {
      _activeToken = null;
    }
  }

  void cancelActive() {
    _activeToken?.requestCancellation();
    ref.read(backgroundRemovalEngineProvider).cancelActiveInference();
    if (state.runStatus.isBusy) {
      state = state.copyWith(runStatus: BackgroundRemovalRunStatus.cancelled);
    }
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

  void reset() {
    cancelActive();
    state = BackgroundRemoverState(
      modelStatus: state.modelStatus,
      modelMetadata: state.modelMetadata,
      modelUnavailableReason: state.modelUnavailableReason,
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void clearFeedback() {
    state = state.copyWith(clearFeedback: true);
  }
}

final backgroundRemoverControllerProvider =
    NotifierProvider<BackgroundRemoverController, BackgroundRemoverState>(
      BackgroundRemoverController.new,
    );
