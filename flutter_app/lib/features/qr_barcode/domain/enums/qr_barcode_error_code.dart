import 'package:flutter/foundation.dart';

/// Structured error codes shared across all Phase 12 QR & Barcode operations.
enum QrBarcodeErrorCode {
  emptyInput,
  invalidUrl,
  invalidWifiCredentials,
  invalidPhoneNumber,
  invalidEmailAddress,
  invalidCoordinates,
  invalidDateRange,
  invalidUpiPayload,
  invalidContactInfo,
  payloadTooLarge,
  invalidBarcodeValue,
  invalidBarcodeCheckDigit,
  invalidBarcodeLength,
  unsupportedFormat,
  scannerUnavailable,
  barcodeRendererUnavailable,
  permissionDenied,
  exportFailed,
  shareFailed,
  storageFailed,
  cancelled,
}

/// Safe domain exception separating user-facing messages from internal details.
@immutable
class QrBarcodeException implements Exception {
  const QrBarcodeException({
    required this.code,
    required this.userMessage,
    this.technicalDetail,
  });

  final QrBarcodeErrorCode code;
  final String userMessage;
  final String? technicalDetail;

  @override
  String toString() => 'QrBarcodeException(${code.name}): $userMessage';
}
