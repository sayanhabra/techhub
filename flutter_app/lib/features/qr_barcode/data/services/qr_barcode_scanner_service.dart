import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/scan_result_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_barcode_error_code.dart';

/// Availability and hardware capability flags for QR/barcode scanning.
@immutable
class ScannerAvailability {
  const ScannerAvailability({
    required this.isAvailable,
    this.supportsLiveCamera = false,
    this.supportsGalleryScan = false,
    this.supportsFlashlight = false,
    this.supportsCameraSwitch = false,
    this.supportsOpenSettings = false,
    this.reason,
  });

  final bool isAvailable;
  final bool supportsLiveCamera;
  final bool supportsGalleryScan;
  final bool supportsFlashlight;
  final bool supportsCameraSwitch;
  final bool supportsOpenSettings;
  final String? reason;
}

/// Reusable contract for QR & barcode scanning (live camera & gallery image).
///
/// Implementations must return genuine decoded results — never fake outputs.
abstract interface class QrBarcodeScannerService {
  Future<ScannerAvailability> checkAvailability();

  Future<ScanResultEntity?> scanFromImageFile(String imagePath);

  /// Returns all QR/barcodes detected inside [imagePath] (empty if none found).
  Future<List<ScanResultEntity>> scanMultipleFromImageFile(String imagePath);

  /// Opens the platform app-settings screen when supported by a permission plugin.
  Future<bool> openAppSettings();

  Future<void> dispose();
}

/// Honest default scanner service used because no camera/decoder scanner
/// plugin (e.g., `mobile_scanner`) or permission plugin (`permission_handler`)
/// is currently installed in `pubspec.yaml`.
class UnavailableQrBarcodeScannerService implements QrBarcodeScannerService {
  const UnavailableQrBarcodeScannerService({
    this.reason =
        'No QR/barcode scanning plugin (such as `mobile_scanner`) or '
        'permission plugin (`permission_handler`) is currently installed in '
        'this project. Live camera and gallery QR decoding will activate once '
        'the scanner dependencies and Android CAMERA permission are added.',
  });

  final String reason;

  @override
  Future<ScannerAvailability> checkAvailability() async {
    return ScannerAvailability(
      isAvailable: false,
      supportsLiveCamera: false,
      supportsGalleryScan: false,
      supportsFlashlight: false,
      supportsCameraSwitch: false,
      supportsOpenSettings: false,
      reason: reason,
    );
  }

  @override
  Future<ScanResultEntity?> scanFromImageFile(String imagePath) async {
    throw QrBarcodeException(
      code: QrBarcodeErrorCode.scannerUnavailable,
      userMessage: reason,
    );
  }

  @override
  Future<List<ScanResultEntity>> scanMultipleFromImageFile(
    String imagePath,
  ) async {
    throw QrBarcodeException(
      code: QrBarcodeErrorCode.scannerUnavailable,
      userMessage: reason,
    );
  }

  @override
  Future<bool> openAppSettings() async => false;

  @override
  Future<void> dispose() async {}
}
