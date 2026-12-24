import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';

/// Shared compression quality presets reusable across image tools.
enum ImageQualityPreset {
  smallest(
    label: 'Smallest',
    description: 'Strongest compression for quick sharing',
    defaultQuality: 50,
  ),
  balanced(
    label: 'Balanced',
    description: 'Good balance of file size and sharpness',
    defaultQuality: 78,
  ),
  high(
    label: 'High',
    description: 'Crisp detail with moderate compression',
    defaultQuality: 90,
  ),
  custom(
    label: 'Custom',
    description: 'Pick an exact quality level',
    defaultQuality: 80,
  );

  const ImageQualityPreset({
    required this.label,
    required this.description,
    required this.defaultQuality,
  });

  final String label;
  final String description;
  final int defaultQuality;

  /// Resolves a format-aware recommended quality in `1..100`.
  int recommendedQualityFor(ImageFormat format, {int customQuality = 80}) {
    if (this == ImageQualityPreset.custom) {
      return customQuality.clamp(1, 100);
    }
    return switch (this) {
      ImageQualityPreset.smallest => switch (format) {
        ImageFormat.webp => 55,
        ImageFormat.png => 35,
        _ => 50,
      },
      ImageQualityPreset.balanced => switch (format) {
        ImageFormat.webp => 76,
        ImageFormat.png => 65,
        _ => 78,
      },
      ImageQualityPreset.high => switch (format) {
        ImageFormat.webp => 88,
        ImageFormat.png => 90,
        _ => 90,
      },
      ImageQualityPreset.custom => customQuality.clamp(1, 100),
    };
  }
}
