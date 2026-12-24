/// Supported 1D barcode symbologies aligned with `package:barcode`.
enum BarcodeFormatType {
  code128(
    label: 'Code 128',
    description: 'High-density alphanumeric (ASCII 0–127)',
    minLength: 1,
    maxLength: 80,
    numericOnly: false,
    hasCheckDigit: true,
  ),
  code39(
    label: 'Code 39',
    description: 'Uppercase letters, digits & - . space \$ / + %',
    minLength: 1,
    maxLength: 43,
    numericOnly: false,
    hasCheckDigit: false,
  ),
  ean13(
    label: 'EAN-13',
    description: '12 or 13 digits (retail international)',
    minLength: 12,
    maxLength: 13,
    numericOnly: true,
    hasCheckDigit: true,
  ),
  ean8(
    label: 'EAN-8',
    description: '7 or 8 digits (compact retail)',
    minLength: 7,
    maxLength: 8,
    numericOnly: true,
    hasCheckDigit: true,
  ),
  upcA(
    label: 'UPC-A',
    description: '11 or 12 digits (North American retail)',
    minLength: 11,
    maxLength: 12,
    numericOnly: true,
    hasCheckDigit: true,
  ),
  upcE(
    label: 'UPC-E',
    description: '6, 7, or 8 digits (compressed UPC-A)',
    minLength: 6,
    maxLength: 8,
    numericOnly: true,
    hasCheckDigit: true,
  ),
  itf(
    label: 'ITF',
    description: 'Interleaved 2 of 5 (even number of digits)',
    minLength: 2,
    maxLength: 64,
    numericOnly: true,
    hasCheckDigit: false,
  ),
  codabar(
    label: 'Codabar',
    description: 'Digits & - \$ : / . + (optional A–D start/stop)',
    minLength: 1,
    maxLength: 48,
    numericOnly: false,
    hasCheckDigit: false,
  );

  const BarcodeFormatType({
    required this.label,
    required this.description,
    required this.minLength,
    required this.maxLength,
    required this.numericOnly,
    required this.hasCheckDigit,
  });

  final String label;
  final String description;
  final int minLength;
  final int maxLength;
  final bool numericOnly;
  final bool hasCheckDigit;

  static BarcodeFormatType? fromName(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return null;
  }
}
