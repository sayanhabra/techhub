import 'package:techhub_app/features/tools/data/executors/digital_notes_executor.dart';
import 'package:techhub_app/features/tools/data/executors/upi_qr_executor.dart';
import 'package:techhub_app/features/tools/data/executors/wifi_qr_executor.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';

/// Strips potentially sensitive inputs/outputs before writing history metadata
/// to the local SQLite database.
abstract final class SafeHistorySanitizer {
  static const int maxSummaryLength = 120;

  static String sanitizeSuccessSummary({
    required String slug,
    required String rawSummary,
  }) {
    switch (slug) {
      case UpiQrExecutor.toolSlug:
        // Never persist UPI IDs, amounts, or transaction notes in history logs.
        return 'UPI QR generated';
      case WifiQrExecutor.toolSlug:
        // Preserve only non-sensitive auth protocol label (e.g. WPA/WEP/nopass).
        final match = RegExp(r'\((WPA|WEP|nopass)\)').firstMatch(rawSummary);
        final mode = match?.group(1);
        return mode != null
            ? 'Wi-Fi QR generated ($mode)'
            : 'Wi-Fi QR generated';
      case DigitalNotesExecutor.toolSlug:
        // Never persist note title or note body inside execution logs.
        return 'Local note updated';
      default:
        return _clamp(rawSummary);
    }
  }

  static String sanitizeFailureCode(ToolValidationCode code) {
    return 'Validation error (${code.name})';
  }

  static String _clamp(String value) {
    final normalized = value.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
    if (normalized.length <= maxSummaryLength) return normalized;
    return '${normalized.substring(0, maxSummaryLength - 1)}…';
  }
}
