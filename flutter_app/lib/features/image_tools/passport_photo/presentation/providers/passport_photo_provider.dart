import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/image_tools/background_remover/domain/models/background_removal_config.dart';
import 'package:techhub_app/features/image_tools/background_remover/presentation/providers/background_remover_provider.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/normalized_crop_rect.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_error_code.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_validation_config.dart';
import 'package:techhub_app/features/image_tools/domain/repositories/image_tools_repository.dart';
import 'package:techhub_app/features/image_tools/passport_photo/data/services/passport_photo_service.dart';
import 'package:techhub_app/features/image_tools/passport_photo/domain/models/passport_photo_config.dart';
import 'package:techhub_app/features/image_tools/passport_photo/domain/models/passport_photo_preset.dart';
import 'package:techhub_app/features/image_tools/passport_photo/domain/models/passport_photo_state.dart';
import 'package:techhub_app/features/image_tools/passport_photo/domain/models/passport_sheet_config.dart';
import 'package:techhub_app/features/image_tools/presentation/providers/image_tools_providers.dart';

final passportPhotoServiceProvider = Provider<PassportPhotoService>((ref) {
  return PassportPhotoService(fileService: ref.watch(imageFileServiceProvider));
});

/// Riverpod controller coordinating the 8-step Passport Photo Maker workflow.
class PassportPhotoController extends Notifier<PassportPhotoState> {
  @override
  PassportPhotoState build() {
    Future.microtask(_checkBackgroundEngine);
    return const PassportPhotoState();
  }

  Future<void> _checkBackgroundEngine() async {
    final availability = await ref
        .read(backgroundRemovalEngineProvider)
        .checkAvailability();
    if (!ref.mounted) return;
    state = state.copyWith(
      isBgRemovalAvailable: availability.isAvailable,
      bgRemovalUnavailableReason: availability.reason,
      clearBgReason: availability.isAvailable,
    );
  }

  void goToStep(PassportStep step) {
    if (!state.hasImage && step != PassportStep.selectPhoto) return;
    state = state.copyWith(step: step, clearError: true);
  }

  void nextStep() {
    final idx = state.step.index;
    if (idx < PassportStep.values.length - 1) {
      goToStep(PassportStep.values[idx + 1]);
    }
  }

  void previousStep() {
    final idx = state.step.index;
    if (idx > 0) {
      goToStep(PassportStep.values[idx - 1]);
    }
  }

  Future<void> pickPhoto() async {
    if (state.isBusy) return;
    state = state.copyWith(isBusy: true, clearError: true, clearFeedback: true);

    try {
      final repo = ref.read(imageToolsRepositoryProvider);
      final picked = await repo.pickSingleImage();
      if (!ref.mounted) return;
      if (picked == null) {
        state = state.copyWith(isBusy: false);
        return;
      }

      final validation = await repo.validateFile(
        picked.filePath,
        config: const ImageValidationConfig(allowAnimated: false),
      );
      if (!ref.mounted) return;
      if (!validation.isValid) {
        state = state.copyWith(
          isBusy: false,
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
      final centered = NormalizedCropRect.centeredForAspectRatio(
        imageWidth: metadata.width.toDouble(),
        imageHeight: metadata.height.toDouble(),
        targetRatio: state.config.targetAspectRatio,
      );

      state = state.copyWith(
        isBusy: false,
        selectedImage: model,
        config: state.config.copyWith(cropRect: centered),
        step: PassportStep.selectSize,
        clearSingleResult: true,
        clearSheetResult: true,
      );
    } catch (error, stackTrace) {
      final mapped = ImageProcessingException.fromError(
        error,
        stackTrace: stackTrace,
      );
      if (ref.mounted) {
        state = state.copyWith(isBusy: false, errorMessage: mapped.userMessage);
      }
    }
  }

  void selectPreset(PassportPhotoPreset preset) {
    final next = state.config.copyWith(
      preset: preset,
      customWidth: preset.width,
      customHeight: preset.height,
    );
    state = state.copyWith(
      config: _recenterCropForConfig(next),
      clearError: true,
    );
  }

  void setCustomSize({required double width, required double height}) {
    final next = state.config.copyWith(
      customWidth: width,
      customHeight: height,
    );
    state = state.copyWith(
      config: _recenterCropForConfig(next),
      clearError: true,
    );
  }

  void updateCropRect(NormalizedCropRect rect) {
    if (!rect.isValid) return;
    state = state.copyWith(config: state.config.copyWith(cropRect: rect));
  }

  void centerPortrait() {
    state = state.copyWith(
      config: _recenterCropForConfig(state.config),
      clearError: true,
    );
  }

  void resetPositioning() {
    state = state.copyWith(
      config: state.config.copyWith(cropRect: NormalizedCropRect.full),
      clearError: true,
    );
  }

  void setBackgroundOption(PassportBackgroundOption option) {
    if (option.requiresBackgroundRemoval && !state.isBgRemovalAvailable) {
      state = state.copyWith(
        errorMessage:
            state.bgRemovalUnavailableReason ??
            'Automatic background removal is unavailable in this build. Manual crop & resize remain available.',
      );
      return;
    }
    final nextFormat =
        option == PassportBackgroundOption.transparent &&
            state.config.outputFormat == ImageFormat.jpeg
        ? ImageFormat.png
        : state.config.outputFormat;
    state = state.copyWith(
      config: state.config.copyWith(
        backgroundOption: option,
        outputFormat: nextFormat,
      ),
      clearError: true,
    );
  }

  void setCustomBackgroundColor(Color color) {
    state = state.copyWith(
      config: state.config.copyWith(
        backgroundOption: PassportBackgroundOption.custom,
        customBackgroundColor: color,
      ),
    );
  }

  void setDpi(int dpi) {
    state = state.copyWith(
      config: state.config.copyWith(dpi: dpi),
      clearError: true,
    );
  }

  void setOutputFormat(ImageFormat format) {
    if (!PassportPhotoConfig.supportedExportFormats.contains(format)) return;
    state = state.copyWith(
      config: state.config.copyWith(outputFormat: format),
      clearError: true,
    );
  }

  void setQuality(int quality) {
    state = state.copyWith(config: state.config.copyWith(quality: quality));
  }

  void updateSheetConfig(PassportSheetConfig nextSheet) {
    state = state.copyWith(
      config: state.config.copyWith(sheetConfig: nextSheet),
      clearError: true,
    );
  }

  Future<void> generateSinglePhoto({required String toolName}) async {
    final source = state.selectedImage;
    if (source == null || state.isBusy) return;

    state = state.copyWith(isBusy: true, clearError: true, clearFeedback: true);

    final service = ref.read(passportPhotoServiceProvider);
    var singleResult = await service.generateSinglePhoto(
      sourceFile: source,
      config: state.config,
    );
    if (!ref.mounted) return;

    // Optional Phase 11.6 background removal when a real model engine is bundled.
    if (singleResult.isSuccess &&
        singleResult.outputFile != null &&
        state.config.backgroundOption.requiresBackgroundRemoval &&
        state.isBgRemovalAvailable) {
      final engine = ref.read(backgroundRemovalEngineProvider);
      final token = ImageCancellationToken();
      try {
        await engine.initialize();
        final outBytes = await File(
          singleResult.outputFile!.filePath,
        ).readAsBytes();
        final mask = await engine.segmentSubject(
          orientedImageBytes: outBytes,
          token: token,
        );
        final mode =
            state.config.backgroundOption ==
                PassportBackgroundOption.transparent
            ? BackgroundReplacementMode.transparent
            : BackgroundReplacementMode.customColor;
        singleResult = await ref
            .read(backgroundCompositorServiceProvider)
            .compositeAndSave(
              originalFile: singleResult.outputFile!,
              orientedSourceBytes: outBytes,
              mask: mask,
              config: BackgroundRemovalConfig(
                mode: mode,
                customColor:
                    state.config.resolvedBackgroundColor ?? Colors.white,
                outputFormat: state.config.outputFormat,
                quality: state.config.quality,
              ),
            );
      } catch (error) {
        final mapped = ImageProcessingException.fromError(error);
        state = state.copyWith(
          feedbackMessage:
              'Background removal could not run (${mapped.userMessage}). Saved cropped portrait instead.',
          feedbackIsError: true,
        );
      }
    }

    if (!ref.mounted) return;

    if (!singleResult.isSuccess) {
      state = state.copyWith(
        isBusy: false,
        errorMessage:
            singleResult.errorMessage ?? 'Unable to generate passport photo.',
      );
      return;
    }

    state = state.copyWith(
      isBusy: false,
      singleResult: singleResult,
      clearSheetResult: true,
      step: PassportStep.preview,
    );

    final px = state.config.outputPixelDimensions;
    await ref
        .read(historyControllerProvider.notifier)
        .recordSuccess(
          slug: PassportPhotoService.toolSlug,
          toolName: toolName,
          summary:
              '${state.config.preset.label} • ${px.widthPx}×${px.heightPx} px (${state.config.dpi} DPI)',
          durationMs: singleResult.duration.inMilliseconds,
        );
  }

  Future<void> generatePrintableSheet({required String toolName}) async {
    final baseSingle = state.singleResult?.outputFile;
    if (baseSingle == null || state.isBusy) {
      state = state.copyWith(
        errorMessage: 'Generate the single passport photo first.',
      );
      return;
    }

    state = state.copyWith(isBusy: true, clearError: true, clearFeedback: true);

    final sheetResult = await ref
        .read(passportPhotoServiceProvider)
        .generatePrintableSheet(
          singlePhotoFile: baseSingle,
          config: state.config,
        );

    if (!ref.mounted) return;

    if (!sheetResult.isSuccess) {
      state = state.copyWith(
        isBusy: false,
        errorMessage:
            sheetResult.errorMessage ?? 'Unable to generate printable sheet.',
      );
      return;
    }

    state = state.copyWith(
      isBusy: false,
      sheetResult: sheetResult,
      step: PassportStep.export,
    );

    await ref
        .read(historyControllerProvider.notifier)
        .recordSuccess(
          slug: PassportPhotoService.toolSlug,
          toolName: toolName,
          summary:
              'Sheet ${state.config.sheetConfig.preset.label} • ${state.config.dpi} DPI',
          durationMs: sheetResult.duration.inMilliseconds,
        );
  }

  Future<void> saveFile(String filePath, String suggestedName) async {
    if (state.isExporting) return;
    state = state.copyWith(isExporting: true, clearFeedback: true);
    final outcome = await ref
        .read(imageExportAdapterServiceProvider)
        .saveToGallery(filePath: filePath, suggestedFileName: suggestedName);
    if (!ref.mounted) return;
    state = state.copyWith(
      isExporting: false,
      feedbackMessage: outcome.message,
      feedbackIsError: !outcome.isSuccess,
    );
  }

  Future<void> shareFile(String filePath, String text) async {
    if (state.isExporting) return;
    state = state.copyWith(isExporting: true, clearFeedback: true);
    final outcome = await ref
        .read(imageExportAdapterServiceProvider)
        .shareSingleImage(filePath: filePath, text: text);
    if (!ref.mounted) return;
    state = state.copyWith(
      isExporting: false,
      feedbackMessage: outcome.isSuccess ? null : outcome.message,
      feedbackIsError: !outcome.isSuccess && !outcome.isCancelled,
    );
  }

  void resetAll() {
    state = PassportPhotoState(
      isBgRemovalAvailable: state.isBgRemovalAvailable,
      bgRemovalUnavailableReason: state.bgRemovalUnavailableReason,
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void clearFeedback() {
    state = state.copyWith(clearFeedback: true);
  }

  PassportPhotoConfig _recenterCropForConfig(PassportPhotoConfig cfg) {
    final meta = state.selectedImage?.metadata;
    if (meta == null) return cfg;
    return cfg.copyWith(
      cropRect: NormalizedCropRect.centeredForAspectRatio(
        imageWidth: meta.width.toDouble(),
        imageHeight: meta.height.toDouble(),
        targetRatio: cfg.targetAspectRatio,
      ),
    );
  }
}

final passportPhotoControllerProvider =
    NotifierProvider<PassportPhotoController, PassportPhotoState>(
      PassportPhotoController.new,
    );
