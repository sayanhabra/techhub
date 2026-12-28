import 'package:flutter/material.dart';

/// Centralized, theme-aware shadow definitions for TechHub+.
///
/// Dark mode intentionally minimizes heavy drop shadows in favor of layered
/// surfaces and subtle borders.
abstract final class AppShadows {
  static const List<BoxShadow> none = [];

  static List<BoxShadow> card(Brightness brightness) {
    if (brightness == Brightness.dark) return none;
    return const [
      BoxShadow(
        color: Color(0x0D0F172A), // 5%
        blurRadius: 12,
        offset: Offset(0, 4),
      ),
    ];
  }

  static List<BoxShadow> cardHover(Brightness brightness) {
    if (brightness == Brightness.dark) return none;
    return const [
      BoxShadow(
        color: Color(0x140F172A), // 8%
        blurRadius: 18,
        offset: Offset(0, 6),
      ),
    ];
  }

  static List<BoxShadow> floating(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ];
    }
    return const [
      BoxShadow(
        color: Color(0x1A0F172A), // 10%
        blurRadius: 16,
        offset: Offset(0, 6),
      ),
    ];
  }

  static List<BoxShadow> dialog(Brightness brightness) {
    return [
      BoxShadow(
        color: brightness == Brightness.dark
            ? const Color(0x4D000000)
            : const Color(0x1F0F172A),
        blurRadius: 24,
        offset: const Offset(0, 12),
      ),
    ];
  }

  static List<BoxShadow> heroGlow(Color accent, Brightness brightness) {
    return [
      BoxShadow(
        color: accent.withValues(alpha: brightness == Brightness.dark ? 0.16 : 0.22),
        blurRadius: 20,
        offset: const Offset(0, 10),
      ),
    ];
  }
}
