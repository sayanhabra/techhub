import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_barcode_scanner_service.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_smart_action_service.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/qr_barcode_history_item.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/scan_result_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/barcode_format.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_barcode_error_code.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_content_type.dart';
import 'package:techhub_app/features/qr_barcode/presentation/providers/qr_barcode_history_provider.dart';
import 'package:techhub_app/features/qr_barcode/presentation/providers/qr_barcode_providers.dart';

/// Explicit scanner lifecycle phases.
enum QrScannerPhase {
  idle,
  checkingAvailability,
  cameraUnavailable,
  permissionDenied,
  permissionPermanentlyDenied,
  scanning,
  paused,
  analyzingGallery,
  noCodeDetected,
  error,
}

@immutable
class QrScannerState {
  const QrScannerState({
    this.phase = QrScannerPhase.idle,
    this.availability = const ScannerAvailability(isAvailable: false),
    this.flashlightEnabled = false,
    this.useFrontCamera = false,
    this.isPausedByLifecycle = false,
    this.detectedResults = const [],
    this.selectedResult,
    this.errorMessage,
    this.lastScannedRawValue,
    this.lastScannedAt,
  });

  static const Duration duplicateCooldown = Duration(seconds: 3);
  static const int maxGalleryImageBytes = 20 * 1024 * 1024; // 20 MB

  final QrScannerPhase phase;
  final ScannerAvailability availability;
  final bool flashlightEnabled;
  final bool useFrontCamera;
  final bool isPausedByLifecycle;
  final List<ScanResultEntity> detectedResults;
  final ScanResultEntity? selectedResult;
  final String? errorMessage;
  final String? lastScannedRawValue;
  final DateTime? lastScannedAt;

  bool get isBusy =>
      phase == QrScannerPhase.checkingAvailability ||
      phase == QrScannerPhase.analyzingGallery;

  QrScannerState copyWith({
    QrScannerPhase? phase,
    ScannerAvailability? availability,
    bool? flashlightEnabled,
    bool? useFrontCamera,
    bool? isPausedByLifecycle,
    List<ScanResultEntity>? detectedResults,
    ScanResultEntity? selectedResult,
    bool clearSelectedResult = false,
    String? errorMessage,
    bool clearError = false,
    String? lastScannedRawValue,
    DateTime? lastScannedAt,
  }) {
    return QrScannerState(
      phase: phase ?? this.phase,
      availability: availability ?? this.availability,
      flashlightEnabled: flashlightEnabled ?? this.flashlightEnabled,
      useFrontCamera: useFrontCamera ?? this.useFrontCamera,
      isPausedByLifecycle: isPausedByLifecycle ?? this.isPausedByLifecycle,
      detectedResults: detectedResults ?? this.detectedResults,
      selectedResult: clearSelectedResult
          ? null
          : (selectedResult ?? this.selectedResult),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastScannedRawValue: lastScannedRawValue ?? this.lastScannedRawValue,
      lastScannedAt: lastScannedAt ?? this.lastScannedAt,
    );
  }
}

final qrSmartActionServiceProvider = Provider<QrSmartActionService>((ref) {
  return const QrSmartActionService();
});

/// Controller orchestrating camera availability, lifecycle-aware pause/resume,
/// duplicate suppression, gallery decoding, and Phase 12.7-ready history handoff.
class QrScannerController extends Notifier<QrScannerState> {
  @override
  QrScannerState build() => const QrScannerState();

  /// Checks real hardware/plugin availability ONLY when the user opens the scanner.
  Future<void> initialize() async {
    state = state.copyWith(
      phase: QrScannerPhase.checkingAvailability,
      clearError: true,
    );
    try {
      final scanner = ref.read(qrBarcodeScannerServiceProvider);
      final availability = await scanner.checkAvailability();
      if (!ref.mounted) return;
      state = state.copyWith(
        availability: availability,
        phase: availability.supportsLiveCamera
            ? QrScannerPhase.scanning
            : QrScannerPhase.cameraUnavailable,
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        phase: QrScannerPhase.error,
        errorMessage: error.toString(),
      );
    }
  }

  void onLifecycleChanged(AppLifecycleState lifecycle) {
    if (lifecycle == AppLifecycleState.inactive ||
        lifecycle == AppLifecycleState.paused ||
        lifecycle == AppLifecycleState.detached) {
      if (state.phase == QrScannerPhase.scanning) {
        state = state.copyWith(
          phase: QrScannerPhase.paused,
          isPausedByLifecycle: true,
          flashlightEnabled: false,
        );
      }
    } else if (lifecycle == AppLifecycleState.resumed) {
      if (state.isPausedByLifecycle && state.availability.supportsLiveCamera) {
        state = state.copyWith(
          phase: QrScannerPhase.scanning,
          isPausedByLifecycle: false,
        );
      }
    }
  }

  void pauseScanning() {
    if (state.phase != QrScannerPhase.scanning) return;
    state = state.copyWith(
      phase: QrScannerPhase.paused,
      isPausedByLifecycle: false,
    );
  }

  void resumeScanning() {
    if (!state.availability.supportsLiveCamera) return;
    state = state.copyWith(
      phase: QrScannerPhase.scanning,
      isPausedByLifecycle: false,
      clearError: true,
    );
  }

  void toggleFlashlight() {
    if (!state.availability.supportsFlashlight) return;
    state = state.copyWith(flashlightEnabled: !state.flashlightEnabled);
  }

  void switchCamera() {
    if (!state.availability.supportsCameraSwitch) return;
    state = state.copyWith(useFrontCamera: !state.useFrontCamera);
  }

  Future<bool> openAppSettings() {
    return ref.read(qrBarcodeScannerServiceProvider).openAppSettings();
  }

  /// Accepts a genuine decoded result while enforcing duplicate cooldown.
  Future<bool> handleDecodedResult(ScanResultEntity result) async {
    final now = DateTime.now().toUtc();
    if (state.lastScannedRawValue == result.rawValue &&
        state.lastScannedAt != null &&
        now.difference(state.lastScannedAt!) <
            QrScannerState.duplicateCooldown) {
      return false;
    }

    state = state.copyWith(
      selectedResult: result,
      detectedResults: [result],
      lastScannedRawValue: result.rawValue,
      lastScannedAt: now,
      phase: state.availability.supportsLiveCamera
          ? QrScannerPhase.paused
          : state.phase,
    );

    // Persist non-sensitive scanned items in unified history (never Wi-Fi/UPI).
    await _persistUnifiedScan(result);
    return true;
  }

  Future<void> _persistUnifiedScan(ScanResultEntity result) async {
    if (result.detectedContentType == QrContentType.wifi ||
        result.detectedContentType == QrContentType.upiPayment) {
      return;
    }
    final fmtLower = result.detectedFormat.toLowerCase();
    final isBarcode =
        fmtLower.contains('ean') ||
        fmtLower.contains('upc') ||
        fmtLower.contains('code') ||
        fmtLower.contains('itf') ||
        fmtLower.contains('codabar');
    BarcodeFormatType? mappedBarcode;
    if (isBarcode) {
      for (final f in BarcodeFormatType.values) {
        if (f.label.toLowerCase() == fmtLower) {
          mappedBarcode = f;
          break;
        }
      }
    }
    await ref
        .read(qrBarcodeHistoryControllerProvider.notifier)
        .addItem(
          QrBarcodeHistoryItem(
            id: result.id,
            itemKind: QrBarcodeHistoryKind.scanned,
            isBarcode: isBarcode,
            contentType: result.detectedContentType,
            content: result.rawValue,
            barcodeFormat: mappedBarcode,
            detectedFormatLabel: result.detectedFormat,
            createdAt: result.scannedAt,
            isFavorite: result.isFavorite,
          ),
        );
  }

  /// Decodes QR/barcodes from a locally picked gallery image (never uploaded).
  Future<void> scanGalleryImage(String imagePath) async {
    final trimmed = imagePath.trim();
    if (trimmed.isEmpty) return;

    state = state.copyWith(
      phase: QrScannerPhase.analyzingGallery,
      clearError: true,
      clearSelectedResult: true,
      detectedResults: const [],
    );

    try {
      final file = File(trimmed);
      if (!await file.exists()) {
        if (!ref.mounted) return;
        state = state.copyWith(
          phase: QrScannerPhase.error,
          errorMessage: 'Selected image file no longer exists.',
        );
        return;
      }

      final length = await file.length();
      if (length <= 0) {
        if (!ref.mounted) return;
        state = state.copyWith(
          phase: QrScannerPhase.error,
          errorMessage: 'Selected image file is empty or invalid.',
        );
        return;
      }

      if (length > QrScannerState.maxGalleryImageBytes) {
        if (!ref.mounted) return;
        state = state.copyWith(
          phase: QrScannerPhase.error,
          errorMessage:
              'Selected image exceeds the 20 MB offline decoding limit.',
        );
        return;
      }

      final scanner = ref.read(qrBarcodeScannerServiceProvider);
      final results = await scanner.scanMultipleFromImageFile(trimmed);
      if (!ref.mounted) return;

      if (results.isEmpty) {
        state = state.copyWith(
          phase: QrScannerPhase.noCodeDetected,
          detectedResults: const [],
        );
        return;
      }

      state = state.copyWith(
        detectedResults: results,
        selectedResult: results.first,
        phase: state.availability.supportsLiveCamera
            ? QrScannerPhase.paused
            : QrScannerPhase.idle,
      );

      final first = results.first;
      await _persistUnifiedScan(first);
    } on QrBarcodeException catch (err) {
      if (!ref.mounted) return;
      state = state.copyWith(
        phase: err.code == QrBarcodeErrorCode.scannerUnavailable
            ? QrScannerPhase.cameraUnavailable
            : QrScannerPhase.error,
        errorMessage: err.userMessage,
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        phase: QrScannerPhase.error,
        errorMessage: 'Unable to decode selected image: $error',
      );
    }
  }

  void selectDetectedResult(ScanResultEntity result) {
    state = state.copyWith(selectedResult: result);
  }

  void clearSelectedResult() {
    state = state.copyWith(clearSelectedResult: true);
  }

  Future<void> toggleFavoriteSelected() async {
    final selected = state.selectedResult;
    if (selected == null) return;
    final toggled = selected.copyWith(isFavorite: !selected.isFavorite);
    state = state.copyWith(selectedResult: toggled);
    await ref
        .read(qrBarcodeHistoryControllerProvider.notifier)
        .toggleFavorite(selected.id);
  }
}

final qrScannerControllerProvider =
    NotifierProvider<QrScannerController, QrScannerState>(
      QrScannerController.new,
    );
