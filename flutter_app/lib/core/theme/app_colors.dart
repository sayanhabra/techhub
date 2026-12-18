import 'package:flutter/material.dart';

/// Official TechHub+ brand and semantic color palette.
abstract final class AppColors {
  // Brand tokens
  static const Color primary = Color(0xFF243B80);
  static const Color primaryLight = Color(0xFF4263EB);
  static const Color primaryDark = Color(0xFF172554);
  static const Color secondary = Color(0xFF14B8A6);
  static const Color accent = Color(0xFFF59E0B);

  // Semantic tokens
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFDC2626);

  // Light surface & text tokens
  static const Color lightBackground = Color(0xFFF5F7FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEEF2FA);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightBorder = Color(0xFFDCE3F0);

  // Dark surface & text tokens
  static const Color darkBackground = Color(0xFF101522);
  static const Color darkSurface = Color(0xFF1A2233);
  static const Color darkSurfaceVariant = Color(0xFF232D42);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkBorder = Color(0xFF2D3952);
}

/// Custom semantic palette exposed via [ThemeData.extension].
@immutable
class TechHubPalette extends ThemeExtension<TechHubPalette> {
  const TechHubPalette({
    required this.primaryLight,
    required this.primaryDark,
    required this.accent,
    required this.success,
    required this.warning,
    required this.surfaceVariant,
    required this.border,
    required this.textSecondary,
  });

  final Color primaryLight;
  final Color primaryDark;
  final Color accent;
  final Color success;
  final Color warning;
  final Color surfaceVariant;
  final Color border;
  final Color textSecondary;

  static const TechHubPalette light = TechHubPalette(
    primaryLight: AppColors.primaryLight,
    primaryDark: AppColors.primaryDark,
    accent: AppColors.accent,
    success: AppColors.success,
    warning: AppColors.warning,
    surfaceVariant: AppColors.lightSurfaceVariant,
    border: AppColors.lightBorder,
    textSecondary: AppColors.lightTextSecondary,
  );

  static const TechHubPalette dark = TechHubPalette(
    primaryLight: AppColors.primaryLight,
    primaryDark: AppColors.primaryDark,
    accent: AppColors.accent,
    success: AppColors.success,
    warning: AppColors.warning,
    surfaceVariant: AppColors.darkSurfaceVariant,
    border: AppColors.darkBorder,
    textSecondary: AppColors.darkTextSecondary,
  );

  @override
  TechHubPalette copyWith({
    Color? primaryLight,
    Color? primaryDark,
    Color? accent,
    Color? success,
    Color? warning,
    Color? surfaceVariant,
    Color? border,
    Color? textSecondary,
  }) {
    return TechHubPalette(
      primaryLight: primaryLight ?? this.primaryLight,
      primaryDark: primaryDark ?? this.primaryDark,
      accent: accent ?? this.accent,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      border: border ?? this.border,
      textSecondary: textSecondary ?? this.textSecondary,
    );
  }

  @override
  TechHubPalette lerp(covariant TechHubPalette? other, double t) {
    if (other is! TechHubPalette) return this;
    return TechHubPalette(
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      border: Color.lerp(border, other.border, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
    );
  }
}

extension TechHubThemeContext on BuildContext {
  TechHubPalette get techHubColors =>
      Theme.of(this).extension<TechHubPalette>() ?? TechHubPalette.light;
}
