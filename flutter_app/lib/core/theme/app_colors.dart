import 'package:flutter/material.dart';

/// Official TechHub+ brand and semantic color palette.
abstract final class AppColors {
  // Brand tokens (preserved)
  static const Color primary = Color(0xFF243B80);
  static const Color primaryLight = Color(0xFF4263EB);
  static const Color primaryDark = Color(0xFF172554);
  static const Color secondary = Color(0xFF14B8A6);
  static const Color accent = Color(0xFFF59E0B);

  // Semantic tokens (light & dark tuned)
  static const Color success = Color(0xFF16A34A);
  static const Color successDark = Color(0xFF4ADE80);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFD97706);
  static const Color warningDark = Color(0xFFFBBF24);
  static const Color error = Color(0xFFDC2626);
  static const Color errorDark = Color(0xFFF87171);
  static const Color info = Color(0xFF0284C7);
  static const Color infoDark = Color(0xFF38BDF8);

  // Light surface & text tokens
  static const Color lightBackground = Color(0xFFF5F7FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightElevatedSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEEF2FA);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextMuted = Color(0xFF64748B);
  static const Color lightBorder = Color(0xFFDCE3F0);
  static const Color lightBorderStrong = Color(0xFFB8C4DB);
  static const Color lightDisabled = Color(0xFF94A3B8);

  // Dark surface & text tokens
  static const Color darkBackground = Color(0xFF101522);
  static const Color darkSurface = Color(0xFF1A2233);
  static const Color darkElevatedSurface = Color(0xFF202A3E);
  static const Color darkSurfaceVariant = Color(0xFF232D42);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkTextMuted = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF2D3952);
  static const Color darkBorderStrong = Color(0xFF425270);
  static const Color darkDisabled = Color(0xFF64748B);

  // Overlays
  static const Color lightOverlay = Color(0x140F172A);
  static const Color darkOverlay = Color(0x3D000000);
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
    this.info = AppColors.info,
    this.textMuted = AppColors.lightTextMuted,
    this.elevatedSurface = AppColors.lightElevatedSurface,
    this.borderStrong = AppColors.lightBorderStrong,
    this.disabled = AppColors.lightDisabled,
    this.overlay = AppColors.lightOverlay,
  });

  final Color primaryLight;
  final Color primaryDark;
  final Color accent;
  final Color success;
  final Color warning;
  final Color surfaceVariant;
  final Color border;
  final Color textSecondary;
  final Color info;
  final Color textMuted;
  final Color elevatedSurface;
  final Color borderStrong;
  final Color disabled;
  final Color overlay;

  static const TechHubPalette light = TechHubPalette(
    primaryLight: AppColors.primaryLight,
    primaryDark: AppColors.primaryDark,
    accent: AppColors.accent,
    success: AppColors.success,
    warning: AppColors.warningLight,
    surfaceVariant: AppColors.lightSurfaceVariant,
    border: AppColors.lightBorder,
    textSecondary: AppColors.lightTextSecondary,
    info: AppColors.info,
    textMuted: AppColors.lightTextMuted,
    elevatedSurface: AppColors.lightElevatedSurface,
    borderStrong: AppColors.lightBorderStrong,
    disabled: AppColors.lightDisabled,
    overlay: AppColors.lightOverlay,
  );

  static const TechHubPalette dark = TechHubPalette(
    primaryLight: AppColors.primaryLight,
    primaryDark: AppColors.primaryDark,
    accent: AppColors.accent,
    success: AppColors.successDark,
    warning: AppColors.warningDark,
    surfaceVariant: AppColors.darkSurfaceVariant,
    border: AppColors.darkBorder,
    textSecondary: AppColors.darkTextSecondary,
    info: AppColors.infoDark,
    textMuted: AppColors.darkTextMuted,
    elevatedSurface: AppColors.darkElevatedSurface,
    borderStrong: AppColors.darkBorderStrong,
    disabled: AppColors.darkDisabled,
    overlay: AppColors.darkOverlay,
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
    Color? info,
    Color? textMuted,
    Color? elevatedSurface,
    Color? borderStrong,
    Color? disabled,
    Color? overlay,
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
      info: info ?? this.info,
      textMuted: textMuted ?? this.textMuted,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      borderStrong: borderStrong ?? this.borderStrong,
      disabled: disabled ?? this.disabled,
      overlay: overlay ?? this.overlay,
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
      info: Color.lerp(info, other.info, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      elevatedSurface: Color.lerp(elevatedSurface, other.elevatedSurface, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      disabled: Color.lerp(disabled, other.disabled, t)!,
      overlay: Color.lerp(overlay, other.overlay, t)!,
    );
  }
}

extension TechHubThemeContext on BuildContext {
  TechHubPalette get techHubColors =>
      Theme.of(this).extension<TechHubPalette>() ?? TechHubPalette.light;
}
