import 'package:flutter/material.dart';

/// Centralized reusable gradient tokens for TechHub+ hero and feature surfaces.
abstract final class AppGradients {
  static const LinearGradient brandPrimary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF243B80), Color(0xFF4263EB)],
  );

  static const LinearGradient documentLab = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1D4ED8), Color(0xFF4338CA)],
  );

  static const LinearGradient writingLab = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7C3AED), Color(0xFFDB2777)],
  );

  static const LinearGradient visionStudio = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0F766E), Color(0xFF2563EB)],
  );

  static const LinearGradient productivityLab = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6D28D9), Color(0xFF4F46E5)],
  );

  static const LinearGradient dailyVibe = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEA580C), Color(0xFFF43F5E)],
  );
}
