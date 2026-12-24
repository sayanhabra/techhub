import 'package:flutter/material.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';

/// Background replacement modes after subject segmentation.
enum BackgroundReplacementMode {
  transparent('Transparent'),
  white('White'),
  customColor('Custom color'),
  backgroundImage('Image');

  const BackgroundReplacementMode(this.label);

  final String label;

  bool get producesAlpha => this == BackgroundReplacementMode.transparent;
}

/// Immutable configuration for background compositing and export.
@immutable
class BackgroundRemovalConfig {
  const BackgroundRemovalConfig({
    this.mode = BackgroundReplacementMode.transparent,
    this.customColor = const Color(0xFFFFFFFF),
    this.backgroundImagePath,
    this.edgeSmoothingRadius = 1,
    this.outputFormat = ImageFormat.png,
    this.quality = 90,
  });

  static const int minEdgeSmoothing = 0;
  static const int maxEdgeSmoothing = 3;
  static const int minQuality = 10;
  static const int maxQuality = 100;

  static const List<Color> presetColors = [
    Color(0xFFFFFFFF),
    Color(0xFFF1F5F9),
    Color(0xFFDBEAFE),
    Color(0xFFDCFCE7),
    Color(0xFFFEF3C7),
    Color(0xFFFEE2E2),
    Color(0xFF1E293B),
    Color(0xFF000000),
  ];

  static const List<ImageFormat> supportedOutputFormats = [
    ImageFormat.png,
    ImageFormat.webp,
    ImageFormat.jpeg,
  ];

  final BackgroundReplacementMode mode;
  final Color customColor;
  final String? backgroundImagePath;

  /// Optional alpha-mask blur radius (`0..3`) for softer subject edges.
  final int edgeSmoothingRadius;

  final ImageFormat outputFormat;
  final int quality;

  /// Whether transparent mode conflicts with a non-alpha export format (JPEG).
  bool get hasTransparencyFormatConflict =>
      mode == BackgroundReplacementMode.transparent &&
      !outputFormat.supportsTransparency;

  BackgroundRemovalConfig copyWith({
    BackgroundReplacementMode? mode,
    Color? customColor,
    String? backgroundImagePath,
    bool clearBackgroundImagePath = false,
    int? edgeSmoothingRadius,
    ImageFormat? outputFormat,
    int? quality,
  }) {
    return BackgroundRemovalConfig(
      mode: mode ?? this.mode,
      customColor: customColor ?? this.customColor,
      backgroundImagePath: clearBackgroundImagePath
          ? null
          : (backgroundImagePath ?? this.backgroundImagePath),
      edgeSmoothingRadius: (edgeSmoothingRadius ?? this.edgeSmoothingRadius)
          .clamp(minEdgeSmoothing, maxEdgeSmoothing),
      outputFormat: outputFormat ?? this.outputFormat,
      quality: (quality ?? this.quality).clamp(minQuality, maxQuality),
    );
  }
}
