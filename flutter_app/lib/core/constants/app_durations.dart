import 'package:flutter/widgets.dart';

/// Centralized animation durations with reduced-motion accessibility helper.
abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 450);

  /// Returns [Duration.zero] when the user has enabled reduced motion.
  static Duration resolve(
    BuildContext context, [
    Duration duration = normal,
  ]) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Duration.zero;
    }
    return duration;
  }
}
