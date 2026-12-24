import 'package:techhub_app/features/qr_barcode/domain/entities/barcode_content_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/barcode_format.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_barcode_error_code.dart';
import 'package:techhub_app/features/qr_barcode/utils/qr_barcode_validators.dart';

/// Pure-Dart validation service for all supported 1D barcode symbologies.
class BarcodeValidatorService {
  const BarcodeValidatorService();

  QrBarcodeException? validate({
    required BarcodeFormatType format,
    required String value,
  }) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return const QrBarcodeException(
        code: QrBarcodeErrorCode.emptyInput,
        userMessage: 'Enter a barcode value.',
      );
    }

    if (trimmed.length < format.minLength || trimmed.length > format.maxLength) {
      return QrBarcodeException(
        code: QrBarcodeErrorCode.invalidBarcodeLength,
        userMessage:
            '${format.label} requires between ${format.minLength} and ${format.maxLength} characters.',
      );
    }

    if (format.numericOnly && !QrBarcodeValidators.isDigitsOnly(trimmed)) {
      return QrBarcodeException(
        code: QrBarcodeErrorCode.invalidBarcodeValue,
        userMessage: '${format.label} accepts digits (0–9) only.',
      );
    }

    switch (format) {
      case BarcodeFormatType.code128:
        if (!QrBarcodeValidators.isValidAscii128(trimmed)) {
          return const QrBarcodeException(
            code: QrBarcodeErrorCode.invalidBarcodeValue,
            userMessage: 'Code 128 supports standard ASCII characters only.',
          );
        }

      case BarcodeFormatType.code39:
        if (!QrBarcodeValidators.isValidCode39(trimmed)) {
          return const QrBarcodeException(
            code: QrBarcodeErrorCode.invalidBarcodeValue,
            userMessage:
                'Code 39 accepts uppercase A–Z, 0–9, space, and - . \$ / + %.',
          );
        }

      case BarcodeFormatType.ean13:
        if (trimmed.length == 13 &&
            !QrBarcodeValidators.hasValidGs1CheckDigit(trimmed)) {
          return const QrBarcodeException(
            code: QrBarcodeErrorCode.invalidBarcodeCheckDigit,
            userMessage: 'EAN-13 check digit (13th digit) is invalid.',
          );
        }

      case BarcodeFormatType.ean8:
        if (trimmed.length == 8 &&
            !QrBarcodeValidators.hasValidGs1CheckDigit(trimmed)) {
          return const QrBarcodeException(
            code: QrBarcodeErrorCode.invalidBarcodeCheckDigit,
            userMessage: 'EAN-8 check digit (8th digit) is invalid.',
          );
        }

      case BarcodeFormatType.upcA:
        if (trimmed.length == 12 &&
            !QrBarcodeValidators.hasValidGs1CheckDigit(trimmed)) {
          return const QrBarcodeException(
            code: QrBarcodeErrorCode.invalidBarcodeCheckDigit,
            userMessage: 'UPC-A check digit (12th digit) is invalid.',
          );
        }

      case BarcodeFormatType.upcE:
        if (trimmed.length == 8 &&
            trimmed[0] != '0' &&
            trimmed[0] != '1') {
          return const QrBarcodeException(
            code: QrBarcodeErrorCode.invalidBarcodeValue,
            userMessage: '8-digit UPC-E codes must start with 0 or 1.',
          );
        }

      case BarcodeFormatType.itf:
        if (trimmed.length.isOdd) {
          return const QrBarcodeException(
            code: QrBarcodeErrorCode.invalidBarcodeLength,
            userMessage: 'ITF requires an even number of digits.',
          );
        }

      case BarcodeFormatType.codabar:
        if (!QrBarcodeValidators.isValidCodabar(trimmed)) {
          return const QrBarcodeException(
            code: QrBarcodeErrorCode.invalidBarcodeValue,
            userMessage:
                'Codabar accepts digits, - \$ : / . +, and optional A–D start/stop characters.',
          );
        }
    }
    return null;
  }

  BarcodeContentEntity buildEntity({
    required BarcodeFormatType format,
    required String value,
    String? title,
  }) {
    final err = validate(format: format, value: value);
    if (err != null) throw err;
    final clean = value.trim();
    final now = DateTime.now().toUtc();
    return BarcodeContentEntity(
      id: 'bc_${now.microsecondsSinceEpoch}',
      format: format,
      value: clean,
      title: (title?.trim().isNotEmpty ?? false)
          ? title!.trim()
          : '${format.label}: $clean',
      createdAt: now,
    );
  }

  /// Returns `(resolvedValue, generatedCheckDigit)` when a GS1 check digit is
  /// automatically appended (EAN-13 from 12 digits, EAN-8 from 7 digits,
  /// UPC-A from 11 digits). Returns `(clean, null)` otherwise.
  ///
  /// Never silently fixes an invalid user-supplied check digit.
  ({String resolvedValue, String? generatedCheckDigit}) resolveCheckDigit({
    required BarcodeFormatType format,
    required String value,
  }) {
    final clean = value.trim();
    final needsAppend =
        (format == BarcodeFormatType.ean13 && clean.length == 12) ||
        (format == BarcodeFormatType.ean8 && clean.length == 7) ||
        (format == BarcodeFormatType.upcA && clean.length == 11);
    if (!needsAppend || !QrBarcodeValidators.isDigitsOnly(clean)) {
      return (resolvedValue: clean, generatedCheckDigit: null);
    }
    final digit = QrBarcodeValidators.computeGs1CheckDigit(clean).toString();
    return (resolvedValue: '$clean$digit', generatedCheckDigit: digit);
  }
}
