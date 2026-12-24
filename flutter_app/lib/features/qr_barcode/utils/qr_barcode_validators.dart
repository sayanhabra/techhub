/// Pure-Dart validation helpers for QR content payloads and 1D barcode digits.
abstract final class QrBarcodeValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
  );
  static final RegExp _phoneRegex = RegExp(r'^\+?[0-9\s\-().]{5,25}$');
  static final RegExp _digitsOnlyRegex = RegExp(r'^[0-9]+$');
  static final RegExp _code39Regex = RegExp(r'^[0-9A-Z\-. $/+%]+$');
  static final RegExp _codabarRegex = RegExp(
    r'^[A-Da-d]?[0-9\-$:/.+]+[A-Da-d]?$',
  );

  static bool isValidEmail(String raw) {
    final trimmed = raw.trim();
    return trimmed.isNotEmpty &&
        trimmed.length <= 254 &&
        _emailRegex.hasMatch(trimmed);
  }

  static bool isValidPhone(String raw) {
    final trimmed = raw.trim();
    if (!_phoneRegex.hasMatch(trimmed)) return false;
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 5 && digits.length <= 15;
  }

  static String normalizePhone(String raw) {
    final trimmed = raw.trim();
    final hasPlus = trimmed.startsWith('+');
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    return hasPlus ? '+$digits' : digits;
  }

  /// Normalizes and validates an HTTP/HTTPS URL. Prepends `https://` if missing scheme.
  static Uri? parseNormalizedWebUrl(String raw) {
    var trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (!trimmed.contains('://')) {
      trimmed = 'https://$trimmed';
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return null;
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    if (uri.host.isEmpty || !uri.host.contains('.')) return null;
    return uri;
  }

  static bool isValidLatitude(double? lat) =>
      lat != null && lat.isFinite && lat >= -90.0 && lat <= 90.0;

  static bool isValidLongitude(double? lng) =>
      lng != null && lng.isFinite && lng >= -180.0 && lng <= 180.0;

  static bool isDigitsOnly(String value) => _digitsOnlyRegex.hasMatch(value);

  static bool isValidCode39(String value) => _code39Regex.hasMatch(value);

  static bool isValidCodabar(String value) => _codabarRegex.hasMatch(value);

  static bool isValidAscii128(String value) {
    if (value.isEmpty) return false;
    for (final code in value.codeUnits) {
      if (code < 0 || code > 127) return false;
    }
    return true;
  }

  /// Computes standard GS1 Mod-10 check digit for EAN-13 (12 data digits),
  /// EAN-8 (7 data digits), and UPC-A (11 data digits).
  static int computeGs1CheckDigit(String dataDigits) {
    var sum = 0;
    // Walk right-to-left alternating weights 3, 1, 3, 1...
    for (var i = dataDigits.length - 1, pos = 0; i >= 0; i--, pos++) {
      final digit = dataDigits.codeUnitAt(i) - 0x30;
      sum += pos.isEven ? digit * 3 : digit;
    }
    return (10 - (sum % 10)) % 10;
  }

  static bool hasValidGs1CheckDigit(String fullDigits) {
    if (fullDigits.length < 2 || !isDigitsOnly(fullDigits)) return false;
    final data = fullDigits.substring(0, fullDigits.length - 1);
    final actual = fullDigits.codeUnitAt(fullDigits.length - 1) - 0x30;
    return computeGs1CheckDigit(data) == actual;
  }

  /// Formats a [DateTime] into iCalendar UTC basic format `YYYYMMDDTHHMMSSZ`.
  static String formatIcalUtc(DateTime dateTime) {
    final u = dateTime.toUtc();
    final y = u.year.toString().padLeft(4, '0');
    final m = u.month.toString().padLeft(2, '0');
    final d = u.day.toString().padLeft(2, '0');
    final hh = u.hour.toString().padLeft(2, '0');
    final mm = u.minute.toString().padLeft(2, '0');
    final ss = u.second.toString().padLeft(2, '0');
    return '$y$m${d}T$hh$mm${ss}Z';
  }

  /// Escapes text fields for vCard / iCalendar payloads.
  static String escapeVCardField(String raw) {
    return raw
        .replaceAll(r'\', r'\\')
        .replaceAll('\r\n', r'\n')
        .replaceAll('\n', r'\n')
        .replaceAll(';', r'\;')
        .replaceAll(',', r'\,');
  }
}
