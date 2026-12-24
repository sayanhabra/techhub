import 'dart:typed_data';

import 'package:techhub_app/features/qr_barcode/domain/entities/barcode_content_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/qr_content_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/qr_customization_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/scan_result_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/barcode_format.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_barcode_error_code.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_content_type.dart';
import 'package:techhub_app/features/tools/data/image_export_service.dart';

/// Input payload descriptor for encoding any supported [QrContentType].
class QrEncodeRequest {
  const QrEncodeRequest({
    required this.type,
    required this.fields,
    this.title,
  });

  final QrContentType type;
  final Map<String, String> fields;
  final String? title;
}

/// Unified repository contract for Phase 12 QR & Barcode tools.
abstract interface class QrBarcodeRepository {
  /// Validates [request] and returns a domain exception on failure, or `null`.
  QrBarcodeException? validateQrRequest(QrEncodeRequest request);

  /// Encodes [request] into a reusable [QrContentEntity] (never fakes success).
  Future<QrContentEntity> encodeQrContent(QrEncodeRequest request);

  /// Validates a barcode [value] strictly for [format] including check digits.
  QrBarcodeException? validateBarcodeValue({
    required BarcodeFormatType format,
    required String value,
  });

  /// Creates a validated [BarcodeContentEntity] if valid.
  BarcodeContentEntity buildBarcodeEntity({
    required BarcodeFormatType format,
    required String value,
    String? title,
  });

  /// Renders a QR payload to PNG bytes offline using `package:qr_flutter`.
  Future<Uint8List> renderQrPngBytes({
    required String payload,
    QrCustomizationEntity customization = const QrCustomizationEntity(),
  });

  /// Renders a QR payload in the format configured by [customization] (PNG or JPEG).
  Future<Uint8List> renderQrBytes({
    required String payload,
    QrCustomizationEntity customization = const QrCustomizationEntity(),
  });

  /// Saves rendered QR PNG bytes to the device gallery via existing [ImageExportService].
  Future<ImageSaveResult> saveQrToGallery({
    required Uint8List pngBytes,
    required String suggestedFileName,
  });

  /// Saves rendered QR bytes (PNG/JPEG) to the device gallery.
  Future<ImageSaveResult> saveQrFileToGallery({
    required Uint8List bytes,
    required String suggestedFileName,
    required String extension,
  });

  /// Shares rendered QR PNG bytes via existing [ImageExportService] (`share_plus`).
  Future<ImageShareResult> shareQrImage({
    required Uint8List pngBytes,
    required String suggestedFileName,
    String? text,
  });

  /// Shares rendered QR bytes (PNG/JPEG) via existing [ImageExportService].
  Future<ImageShareResult> shareQrFile({
    required Uint8List bytes,
    required String suggestedFileName,
    required String extension,
    String? text,
  });

  /// Classifies a scanned raw value into a [QrContentType].
  QrContentType classifyScannedPayload(String rawValue);

  /// Scan history management backed by local persistence.
  Future<List<ScanResultEntity>> getScanHistory();

  Future<void> saveScanResult(ScanResultEntity result);

  Future<void> toggleScanFavorite(String scanId);

  Future<void> deleteScanResult(String scanId);

  Future<void> clearScanHistory();
}
