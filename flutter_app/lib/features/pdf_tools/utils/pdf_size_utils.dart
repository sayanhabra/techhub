/// Size formatting and threshold validation helpers for PDF files.
abstract final class PdfSizeUtils {
  /// Safety limit (250 MB) preventing OOM crashes on mobile devices.
  static const int defaultMaxInputBytes = 250 * 1024 * 1024;

  static String formatBytes(int bytes) {
    if (bytes < 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) {
      return '${kb.toStringAsFixed(1)} KB';
    }
    final mb = kb / 1024;
    if (mb < 1024) {
      return '${mb.toStringAsFixed(2)} MB';
    }
    return '${(mb / 1024).toStringAsFixed(2)} GB';
  }

  static bool isWithinSizeLimit(
    int bytes, {
    int maxBytes = defaultMaxInputBytes,
  }) => bytes > 0 && bytes <= maxBytes;

  static double megabytes(int bytes) => bytes / (1024 * 1024);
}
