import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/qr_barcode/data/services/barcode_generator_executor.dart';
import 'package:techhub_app/features/qr_barcode/data/services/barcode_generator_service.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/barcode_content_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/qr_barcode_history_item.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/qr_customization_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/barcode_format.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_barcode_error_code.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_content_type.dart';
import 'package:techhub_app/features/qr_barcode/presentation/providers/qr_barcode_history_provider.dart';
import 'package:techhub_app/features/qr_barcode/presentation/providers/qr_barcode_providers.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';

/// Immutable UI & generation state for the unified Barcode Generator.
@immutable
class BarcodeGeneratorState {
  const BarcodeGeneratorState({
    this.format = BarcodeFormatType.code128,
    this.rawInput = '',
    this.resolvedValue,
    this.generatedCheckDigit,
    this.generatedEntity,
    this.previewSvg,
    this.options = const BarcodeRenderOptions(),
    this.validationError,
    this.isGenerating = false,
    this.isExporting = false,
  });

  final BarcodeFormatType format;
  final String rawInput;
  final String? resolvedValue;
  final String? generatedCheckDigit;
  final BarcodeContentEntity? generatedEntity;
  final String? previewSvg;
  final BarcodeRenderOptions options;
  final String? validationError;
  final bool isGenerating;
  final bool isExporting;

  bool get hasLowContrast =>
      QrCustomizationEntity.computeContrastRatio(
        options.foregroundColor,
        options.backgroundColor,
      ) <
      3.0;

  BarcodeGeneratorState copyWith({
    BarcodeFormatType? format,
    String? rawInput,
    String? resolvedValue,
    bool clearResolved = false,
    String? generatedCheckDigit,
    bool clearCheckDigit = false,
    BarcodeContentEntity? generatedEntity,
    bool clearEntity = false,
    String? previewSvg,
    bool clearPreview = false,
    BarcodeRenderOptions? options,
    String? validationError,
    bool clearError = false,
    bool? isGenerating,
    bool? isExporting,
  }) {
    return BarcodeGeneratorState(
      format: format ?? this.format,
      rawInput: rawInput ?? this.rawInput,
      resolvedValue: clearResolved
          ? null
          : (resolvedValue ?? this.resolvedValue),
      generatedCheckDigit: clearCheckDigit
          ? null
          : (generatedCheckDigit ?? this.generatedCheckDigit),
      generatedEntity: clearEntity
          ? null
          : (generatedEntity ?? this.generatedEntity),
      previewSvg: clearPreview ? null : (previewSvg ?? this.previewSvg),
      options: options ?? this.options,
      validationError: clearError
          ? null
          : (validationError ?? this.validationError),
      isGenerating: isGenerating ?? this.isGenerating,
      isExporting: isExporting ?? this.isExporting,
    );
  }
}

/// Riverpod controller orchestrating strict format validation, optional check
/// digit reporting, live SVG preview, PNG export, sharing, and history.
class BarcodeGeneratorController extends Notifier<BarcodeGeneratorState> {
  @override
  BarcodeGeneratorState build() => const BarcodeGeneratorState();

  void selectFormat(BarcodeFormatType format) {
    if (state.format == format) return;
    state = BarcodeGeneratorState(
      format: format,
      options: state.options,
    );
  }

  Future<void> updateInput(String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      state = state.copyWith(
        rawInput: value,
        clearResolved: true,
        clearCheckDigit: true,
        clearEntity: true,
        clearPreview: true,
        clearError: true,
      );
      return;
    }

    final validator = ref.read(barcodeValidatorServiceProvider);
    final err = validator.validate(format: state.format, value: trimmed);
    if (err != null) {
      state = state.copyWith(
        rawInput: value,
        clearResolved: true,
        clearCheckDigit: true,
        clearEntity: true,
        clearPreview: true,
        validationError: err.userMessage,
      );
      return;
    }

    final resolved = validator.resolveCheckDigit(
      format: state.format,
      value: trimmed,
    );
    final entity = BarcodeContentEntity(
      id: 'preview_${state.format.name}',
      format: state.format,
      value: resolved.resolvedValue,
      title: '${state.format.label}: ${resolved.resolvedValue}',
      createdAt: DateTime.now().toUtc(),
      metadata: {
        'raw_input': trimmed,
        if (resolved.generatedCheckDigit != null)
          'check_digit': resolved.generatedCheckDigit!,
      },
    );

    try {
      final svg = await ref
          .read(barcodeGeneratorServiceProvider)
          .renderToSvg(entity, options: state.options);
      if (!ref.mounted) return;
      state = state.copyWith(
        rawInput: value,
        resolvedValue: resolved.resolvedValue,
        generatedCheckDigit: resolved.generatedCheckDigit,
        clearCheckDigit: resolved.generatedCheckDigit == null,
        generatedEntity: entity,
        previewSvg: svg,
        clearError: true,
      );
    } on QrBarcodeException catch (renderErr) {
      if (!ref.mounted) return;
      state = state.copyWith(
        rawInput: value,
        clearPreview: true,
        clearEntity: true,
        validationError: renderErr.userMessage,
      );
    }
  }

  Future<void> updateOptions(BarcodeRenderOptions options) async {
    state = state.copyWith(options: options);
    final entity = state.generatedEntity;
    if (entity == null) return;
    try {
      final svg = await ref
          .read(barcodeGeneratorServiceProvider)
          .renderToSvg(entity, options: options);
      if (!ref.mounted) return;
      state = state.copyWith(previewSvg: svg, clearError: true);
    } on QrBarcodeException catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(validationError: err.userMessage);
    }
  }

  Future<void> generate({required String toolName}) async {
    if (state.isGenerating) return;
    final trimmed = state.rawInput.trim();
    state = state.copyWith(isGenerating: true, clearError: true);

    try {
      final validator = ref.read(barcodeValidatorServiceProvider);
      final err = validator.validate(format: state.format, value: trimmed);
      if (err != null) {
        state = state.copyWith(
          isGenerating: false,
          clearEntity: true,
          clearPreview: true,
          validationError: err.userMessage,
        );
        return;
      }

      final resolved = validator.resolveCheckDigit(
        format: state.format,
        value: trimmed,
      );
      final entity = validator.buildEntity(
        format: state.format,
        value: resolved.resolvedValue,
      );
      final enriched = entity.copyWith(
        metadata: {
          'raw_input': trimmed,
          if (resolved.generatedCheckDigit != null)
            'check_digit': resolved.generatedCheckDigit!,
        },
      );

      final svg = await ref
          .read(barcodeGeneratorServiceProvider)
          .renderToSvg(enriched, options: state.options);
      if (!ref.mounted) return;

      state = state.copyWith(
        isGenerating: false,
        resolvedValue: resolved.resolvedValue,
        generatedCheckDigit: resolved.generatedCheckDigit,
        clearCheckDigit: resolved.generatedCheckDigit == null,
        generatedEntity: enriched,
        previewSvg: svg,
        clearError: true,
      );

      // Record metadata-only summary and unified barcode history item.
      await ref
          .read(historyControllerProvider.notifier)
          .recordSuccess(
            slug: BarcodeGeneratorExecutor.toolSlug,
            toolName: toolName,
            summary: '${state.format.label} barcode generated',
          );
      await ref
          .read(qrBarcodeHistoryControllerProvider.notifier)
          .addItem(
            QrBarcodeHistoryItem(
              id: enriched.id,
              itemKind: QrBarcodeHistoryKind.generated,
              isBarcode: true,
              contentType: QrContentType.plainText,
              content: enriched.value,
              barcodeFormat: enriched.format,
              detectedFormatLabel: enriched.format.label,
              title: enriched.title,
              createdAt: enriched.createdAt,
            ),
          );
    } on QrBarcodeException catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isGenerating: false,
        clearEntity: true,
        clearPreview: true,
        validationError: err.userMessage,
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isGenerating: false,
        validationError: 'Unable to generate barcode.',
      );
    }
  }

  Future<ImageSaveResult> saveAsPng() async {
    final entity = state.generatedEntity;
    if (entity == null || state.isExporting) {
      return const ImageSaveFailure(type: ImageSaveErrorType.missingFile);
    }
    state = state.copyWith(isExporting: true);
    try {
      final pngBytes = await ref
          .read(barcodeGeneratorServiceProvider)
          .renderToPngBytes(entity, options: state.options);
      return await ref
          .read(qrBarcodeRepositoryProvider)
          .saveQrFileToGallery(
            bytes: pngBytes,
            suggestedFileName: 'techhub_barcode_${state.format.name}',
            extension: 'png',
          );
    } catch (error) {
      return ImageSaveFailure(
        type: ImageSaveErrorType.saveFailed,
        detail: error.toString(),
      );
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isExporting: false);
      }
    }
  }

  Future<ImageShareResult> shareAsPng() async {
    final entity = state.generatedEntity;
    if (entity == null || state.isExporting) {
      return const ImageShareFailure(detail: 'Generate a barcode first.');
    }
    state = state.copyWith(isExporting: true);
    try {
      final pngBytes = await ref
          .read(barcodeGeneratorServiceProvider)
          .renderToPngBytes(entity, options: state.options);
      return await ref
          .read(qrBarcodeRepositoryProvider)
          .shareQrFile(
            bytes: pngBytes,
            suggestedFileName: 'techhub_barcode_${state.format.name}',
            extension: 'png',
            text: entity.value,
          );
    } catch (error) {
      return ImageShareFailure(detail: error.toString());
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isExporting: false);
      }
    }
  }

  void reset() {
    state = BarcodeGeneratorState(
      format: state.format,
      options: state.options,
    );
  }
}

final barcodeGeneratorControllerProvider =
    NotifierProvider<BarcodeGeneratorController, BarcodeGeneratorState>(
      BarcodeGeneratorController.new,
    );
