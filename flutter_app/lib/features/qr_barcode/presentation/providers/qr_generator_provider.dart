import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_content_encoder_service.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_generator_executor.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/qr_barcode_history_item.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/qr_content_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/qr_customization_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_barcode_error_code.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_content_type.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_customization_enums.dart';
import 'package:techhub_app/features/qr_barcode/domain/repositories/qr_barcode_repository.dart';
import 'package:techhub_app/features/qr_barcode/presentation/providers/qr_barcode_history_provider.dart';
import 'package:techhub_app/features/qr_barcode/presentation/providers/qr_barcode_providers.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';

/// Immutable UI & lifecycle state for the Unified QR Generator.
@immutable
class QrGeneratorState {
  const QrGeneratorState({
    this.selectedType = QrContentType.websiteUrl,
    this.generatedContent,
    this.livePreviewPayload,
    this.payloadByteCount = 0,
    this.customization = const QrCustomizationEntity(),
    this.eventStart,
    this.eventEnd,
    this.wifiSecurity = 'wpa',
    this.wifiHidden = false,
    this.obscureWifiPassword = true,
    this.socialPlatform = '',
    this.showValidationErrors = false,
    this.errorMessage,
    this.isGenerating = false,
    this.isExporting = false,
  });

  /// All 12 content types exposed inside the unified QR Generator.
  static const List<QrContentType> supportedTypes = [
    QrContentType.plainText,
    QrContentType.websiteUrl,
    QrContentType.wifi,
    QrContentType.vCard,
    QrContentType.upiPayment,
    QrContentType.businessInfo,
    QrContentType.phone,
    QrContentType.email,
    QrContentType.sms,
    QrContentType.geoLocation,
    QrContentType.socialProfile,
    QrContentType.calendarEvent,
  ];

  final QrContentType selectedType;
  final QrContentEntity? generatedContent;
  final String? livePreviewPayload;
  final int payloadByteCount;
  final QrCustomizationEntity customization;
  final DateTime? eventStart;
  final DateTime? eventEnd;
  final String wifiSecurity;
  final bool wifiHidden;
  final bool obscureWifiPassword;
  final String socialPlatform;
  final bool showValidationErrors;
  final String? errorMessage;
  final bool isGenerating;
  final bool isExporting;

  String? get activePayload =>
      generatedContent?.encodedContent ?? livePreviewPayload;

  bool get exceedsCapacity =>
      payloadByteCount > QrContentEncoderService.maxPayloadBytes;

  bool get isSensitiveType =>
      selectedType == QrContentType.wifi ||
      selectedType == QrContentType.upiPayment;

  QrGeneratorState copyWith({
    QrContentType? selectedType,
    QrContentEntity? generatedContent,
    bool clearGenerated = false,
    String? livePreviewPayload,
    bool clearLivePreview = false,
    int? payloadByteCount,
    QrCustomizationEntity? customization,
    DateTime? eventStart,
    bool clearEventStart = false,
    DateTime? eventEnd,
    bool clearEventEnd = false,
    String? wifiSecurity,
    bool? wifiHidden,
    bool? obscureWifiPassword,
    String? socialPlatform,
    bool? showValidationErrors,
    String? errorMessage,
    bool clearError = false,
    bool? isGenerating,
    bool? isExporting,
  }) {
    return QrGeneratorState(
      selectedType: selectedType ?? this.selectedType,
      generatedContent: clearGenerated
          ? null
          : (generatedContent ?? this.generatedContent),
      livePreviewPayload: clearLivePreview
          ? null
          : (livePreviewPayload ?? this.livePreviewPayload),
      payloadByteCount: payloadByteCount ?? this.payloadByteCount,
      customization: customization ?? this.customization,
      eventStart: clearEventStart ? null : (eventStart ?? this.eventStart),
      eventEnd: clearEventEnd ? null : (eventEnd ?? this.eventEnd),
      wifiSecurity: wifiSecurity ?? this.wifiSecurity,
      wifiHidden: wifiHidden ?? this.wifiHidden,
      obscureWifiPassword: obscureWifiPassword ?? this.obscureWifiPassword,
      socialPlatform: socialPlatform ?? this.socialPlatform,
      showValidationErrors: showValidationErrors ?? this.showValidationErrors,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isGenerating: isGenerating ?? this.isGenerating,
      isExporting: isExporting ?? this.isExporting,
    );
  }
}

/// Riverpod controller orchestrating validation, encoding, capacity checks,
/// live preview, PNG export, sharing, and privacy-safe history for `qr-generator`.
class QrGeneratorController extends Notifier<QrGeneratorState> {
  @override
  QrGeneratorState build() => const QrGeneratorState();

  void selectType(QrContentType type) {
    if (!QrGeneratorState.supportedTypes.contains(type)) return;
    state = QrGeneratorState(
      selectedType: type,
      customization: state.customization,
    );
  }

  void setEventStart(DateTime start) {
    state = state.copyWith(eventStart: start, clearError: true);
  }

  void setEventEnd(DateTime end) {
    state = state.copyWith(eventEnd: end, clearError: true);
  }

  void setWifiSecurity(String security) {
    state = state.copyWith(
      wifiSecurity: security,
      clearError: true,
      clearGenerated: true,
      clearLivePreview: true,
    );
  }

  void setWifiHidden(bool hidden) {
    state = state.copyWith(wifiHidden: hidden, clearError: true);
  }

  void toggleObscureWifiPassword() {
    state = state.copyWith(obscureWifiPassword: !state.obscureWifiPassword);
  }

  void setSocialPlatform(String platform) {
    state = state.copyWith(socialPlatform: platform);
  }

  // --- Phase 12.4 Design Studio customization methods ---
  void updateCustomization(QrCustomizationEntity customization) {
    state = state.copyWith(customization: customization);
  }

  void applyColorPreset(QrColorPalettePreset preset) {
    state = state.copyWith(
      customization: state.customization.copyWith(
        foregroundColor: preset.foregroundColor,
        backgroundColor: preset.backgroundColor,
        eyeColor: preset.eyeColor,
        clearEyeColor: preset.eyeColor == null,
      ),
    );
  }

  void setForegroundColor(Color color) {
    state = state.copyWith(
      customization: state.customization.copyWith(foregroundColor: color),
    );
  }

  void setBackgroundColor(Color color) {
    state = state.copyWith(
      customization: state.customization.copyWith(backgroundColor: color),
    );
  }

  void setEyeColor(Color? color) {
    state = state.copyWith(
      customization: color == null
          ? state.customization.copyWith(clearEyeColor: true)
          : state.customization.copyWith(eyeColor: color),
    );
  }

  void setTransparentBackground(bool enabled) {
    state = state.copyWith(
      customization: state.customization.copyWith(
        transparentBackground: enabled,
      ),
    );
  }

  void setPatternStyle(QrPatternStyle style) {
    state = state.copyWith(
      customization: state.customization.copyWith(patternStyle: style),
    );
  }

  void setEyeShape(QrEyeShapeStyle shape) {
    state = state.copyWith(
      customization: state.customization.copyWith(eyeShape: shape),
    );
  }

  void setErrorCorrection(QrErrorCorrectionOption level) {
    state = state.copyWith(
      customization: state.customization.copyWith(errorCorrectionLevel: level),
    );
  }

  void setOutputDimension(int dimensionPx) {
    state = state.copyWith(
      customization: state.customization.copyWith(
        outputDimensionPx: dimensionPx,
      ),
    );
  }

  void setMargin(int marginPx) {
    state = state.copyWith(
      customization: state.customization.copyWith(marginPx: marginPx),
    );
  }

  void setExportFormat(QrExportFormat format) {
    state = state.copyWith(
      customization: state.customization.copyWith(exportFormat: format),
    );
  }

  void setLogoPath(String? path) {
    state = state.copyWith(
      customization: (path == null || path.trim().isEmpty)
          ? state.customization.copyWith(clearLogoPath: true)
          : state.customization.copyWith(logoPath: path.trim()),
    );
  }

  void setLogoSizeRatio(double ratio) {
    state = state.copyWith(
      customization: state.customization.copyWith(logoSizeRatio: ratio),
    );
  }

  void setLogoBackgroundPadding(bool enabled) {
    state = state.copyWith(
      customization: state.customization.copyWith(
        logoBackgroundPadding: enabled,
      ),
    );
  }

  /// Resets visual customization to defaults without clearing form data.
  void resetDesign() {
    state = state.copyWith(customization: const QrCustomizationEntity());
  }

  /// Attempts non-blocking live preview encoding as the user edits fields.
  Future<void> updateLivePreview(Map<String, String> fields) async {
    final repo = ref.read(qrBarcodeRepositoryProvider);
    final req = QrEncodeRequest(type: state.selectedType, fields: fields);
    if (repo.validateQrRequest(req) != null) {
      if (state.livePreviewPayload != null || state.payloadByteCount != 0) {
        state = state.copyWith(
          clearLivePreview: true,
          clearGenerated: true,
          payloadByteCount: 0,
        );
      }
      return;
    }

    try {
      final entity = await repo.encodeQrContent(req);
      if (!ref.mounted) return;
      state = state.copyWith(
        livePreviewPayload: entity.encodedContent,
        payloadByteCount: utf8.encode(entity.encodedContent).length,
        clearError: true,
      );
    } on QrBarcodeException catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(
        clearLivePreview: true,
        errorMessage: err.userMessage,
      );
    }
  }

  Future<void> generate({
    required Map<String, String> fields,
    required String toolName,
  }) async {
    if (state.isGenerating) return;
    state = state.copyWith(
      isGenerating: true,
      showValidationErrors: true,
      clearError: true,
    );

    try {
      final repo = ref.read(qrBarcodeRepositoryProvider);
      final req = QrEncodeRequest(type: state.selectedType, fields: fields);
      final entity = await repo.encodeQrContent(req);
      if (!ref.mounted) return;

      final bytesLen = utf8.encode(entity.encodedContent).length;
      state = state.copyWith(
        isGenerating: false,
        generatedContent: entity,
        livePreviewPayload: entity.encodedContent,
        payloadByteCount: bytesLen,
      );

      // Never automatically persist Wi-Fi credentials or UPI payment details.
      if (!state.isSensitiveType) {
        await ref
            .read(historyControllerProvider.notifier)
            .recordSuccess(
              slug: QrGeneratorExecutor.toolSlug,
              toolName: toolName,
              summary: '${state.selectedType.label} QR generated',
            );
        await ref
            .read(qrBarcodeHistoryControllerProvider.notifier)
            .addItem(
              QrBarcodeHistoryItem(
                id: entity.id,
                itemKind: QrBarcodeHistoryKind.generated,
                isBarcode: false,
                contentType: entity.type,
                content: entity.encodedContent,
                detectedFormatLabel: 'QR Code',
                title: entity.title,
                createdAt: entity.createdAt,
              ),
            );
      }
    } on QrBarcodeException catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isGenerating: false,
        clearGenerated: true,
        errorMessage: err.userMessage,
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isGenerating: false,
        clearGenerated: true,
        errorMessage: 'Unable to generate QR code. Please check your input.',
      );
    }
  }

  Future<ImageSaveResult> saveQr() async {
    final payload = state.activePayload;
    if (payload == null || payload.isEmpty || state.isExporting) {
      return const ImageSaveFailure(type: ImageSaveErrorType.missingFile);
    }
    state = state.copyWith(isExporting: true);
    try {
      final repo = ref.read(qrBarcodeRepositoryProvider);
      final format = state.customization.exportFormat;
      final bytes = await repo.renderQrBytes(
        payload: payload,
        customization: state.customization,
      );
      return await repo.saveQrFileToGallery(
        bytes: bytes,
        suggestedFileName: 'techhub_qr_${state.selectedType.name}',
        extension: format.extension,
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

  Future<ImageShareResult> shareQr() async {
    final payload = state.activePayload;
    if (payload == null || payload.isEmpty || state.isExporting) {
      return const ImageShareFailure(detail: 'Generate a QR code first.');
    }
    state = state.copyWith(isExporting: true);
    try {
      final repo = ref.read(qrBarcodeRepositoryProvider);
      final format = state.customization.exportFormat;
      final bytes = await repo.renderQrBytes(
        payload: payload,
        customization: state.customization,
      );
      return await repo.shareQrFile(
        bytes: bytes,
        suggestedFileName: 'techhub_qr_${state.selectedType.name}',
        extension: format.extension,
        text: state.isSensitiveType
            ? '${state.selectedType.label} QR'
            : (state.generatedContent?.title ?? state.selectedType.label),
      );
    } catch (error) {
      return ImageShareFailure(detail: error.toString());
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isExporting: false);
      }
    }
  }

  Future<ImageSaveResult> saveAsPng() => saveQr();

  Future<ImageShareResult> shareAsPng() => shareQr();

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  void reset() {
    state = QrGeneratorState(
      selectedType: state.selectedType,
      customization: state.customization,
    );
  }
}

final qrGeneratorControllerProvider =
    NotifierProvider<QrGeneratorController, QrGeneratorState>(
      QrGeneratorController.new,
    );
