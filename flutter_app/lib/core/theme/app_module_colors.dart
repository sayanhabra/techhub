import 'package:flutter/material.dart';
import 'package:techhub_app/core/theme/app_gradients.dart';

/// Major TechHub+ visual module identifiers.
enum AppModule {
  utilities,
  documentLab,
  writingLab,
  visionStudio,
  productivityLab,
  dailyVibe,
}

/// Strongly typed, theme-aware accent set for a TechHub+ module.
@immutable
class AppModuleAccent {
  const AppModuleAccent({
    required this.primary,
    required this.secondary,
    required this.gradient,
    this.foregroundOnGradient = Colors.white,
  });

  final Color primary;
  final Color secondary;
  final LinearGradient gradient;
  final Color foregroundOnGradient;

  Color softBackground(Brightness brightness) => primary.withValues(
    alpha: brightness == Brightness.dark ? 0.22 : 0.12,
  );

  Color iconBackground(Brightness brightness) => primary.withValues(
    alpha: brightness == Brightness.dark ? 0.24 : 0.14,
  );

  Color border(Brightness brightness) => primary.withValues(
    alpha: brightness == Brightness.dark ? 0.36 : 0.22,
  );
}

/// Centralized lookup for all TechHub+ module-specific visual accents.
abstract final class AppModuleColors {
  static const AppModuleAccent utilities = AppModuleAccent(
    primary: Color(0xFF243B80),
    secondary: Color(0xFF4263EB),
    gradient: AppGradients.brandPrimary,
  );

  static const AppModuleAccent documentLab = AppModuleAccent(
    primary: Color(0xFF1D4ED8),
    secondary: Color(0xFF4338CA),
    gradient: AppGradients.documentLab,
  );

  static const AppModuleAccent writingLab = AppModuleAccent(
    primary: Color(0xFF7C3AED),
    secondary: Color(0xFFDB2777),
    gradient: AppGradients.writingLab,
  );

  static const AppModuleAccent visionStudio = AppModuleAccent(
    primary: Color(0xFF0F766E),
    secondary: Color(0xFF2563EB),
    gradient: AppGradients.visionStudio,
  );

  static const AppModuleAccent productivityLab = AppModuleAccent(
    primary: Color(0xFF6D28D9),
    secondary: Color(0xFF4F46E5),
    gradient: AppGradients.productivityLab,
  );

  static const AppModuleAccent dailyVibe = AppModuleAccent(
    primary: Color(0xFFEA580C),
    secondary: Color(0xFFF43F5E),
    gradient: AppGradients.dailyVibe,
  );

  static AppModuleAccent of(AppModule module) => switch (module) {
    AppModule.utilities => utilities,
    AppModule.documentLab => documentLab,
    AppModule.writingLab => writingLab,
    AppModule.visionStudio => visionStudio,
    AppModule.productivityLab => productivityLab,
    AppModule.dailyVibe => dailyVibe,
  };
}
