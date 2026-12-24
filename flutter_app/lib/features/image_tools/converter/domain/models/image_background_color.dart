import 'package:flutter/material.dart';

/// Preset background colors used when flattening transparent images into
/// formats without alpha support (such as JPEG or BMP).
enum ImageBackgroundColorPreset {
  white('White', Color(0xFFFFFFFF), 255, 255, 255),
  lightGray('Light Gray', Color(0xFFF1F5F9), 241, 245, 249),
  cream('Cream', Color(0xFFFEF3C7), 254, 243, 199),
  softBlue('Soft Blue', Color(0xFFDBEAFE), 219, 234, 254),
  black('Black', Color(0xFF000000), 0, 0, 0);

  const ImageBackgroundColorPreset(
    this.label,
    this.color,
    this.red,
    this.green,
    this.blue,
  );

  final String label;
  final Color color;
  final int red;
  final int green;
  final int blue;

  int get packedRgb => (red << 16) | (green << 8) | blue;

  static ImageBackgroundColorPreset fromPackedRgb(int? value) {
    if (value == null) return ImageBackgroundColorPreset.white;
    for (final preset in values) {
      if (preset.packedRgb == value) return preset;
    }
    return ImageBackgroundColorPreset.white;
  }
}
