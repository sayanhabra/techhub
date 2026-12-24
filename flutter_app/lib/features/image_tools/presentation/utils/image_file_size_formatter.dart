/// Human-readable file size and percentage formatting helpers for image tools.
abstract final class ImageFileSizeFormatter {
  static String formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) {
      return '${kb.toStringAsFixed(kb >= 100 ? 0 : 1)} KB';
    }
    final mb = kb / 1024;
    if (mb < 1024) {
      return '${mb.toStringAsFixed(mb >= 100 ? 1 : 2)} MB';
    }
    return '${(mb / 1024).toStringAsFixed(2)} GB';
  }

  /// Formats a signed byte delta such as `-420 KB` or `+12.5 KB`.
  static String formatDelta(int savedBytes) {
    if (savedBytes == 0) return '0 B';
    final prefix = savedBytes > 0 ? '-' : '+';
    return '$prefix${formatBytes(savedBytes.abs())}';
  }

  /// Formats a reduction percentage in human-readable form (e.g. `62.4%`).
  static String formatPercentage(double percentage, {int decimals = 1}) {
    if (percentage.isNaN || percentage.isInfinite) return '0%';
    return '${percentage.toStringAsFixed(decimals)}%';
  }

  /// Calculates percentage savings: `((original - output) / original) * 100`.
  /// Returns `0` when [originalBytes] is non-positive.
  static double calculateSavingsPercentage({
    required int originalBytes,
    required int outputBytes,
  }) {
    if (originalBytes <= 0) return 0;
    return ((originalBytes - outputBytes) / originalBytes) * 100;
  }

  /// Calculates bounded progress percentage (`0.0..100.0`).
  static double calculateProgressPercentage({
    required int completed,
    required int total,
  }) {
    if (total <= 0) return 0;
    return ((completed / total) * 100).clamp(0.0, 100.0);
  }
}
