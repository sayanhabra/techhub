import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';

/// Compression presets for the Phase 11.2 Image Compressor.
///
/// Quality values are sensible starting points only and do not guarantee a
/// specific file-size reduction ratio (results depend on image content/format).
enum ImageCompressorPreset {
  low(
    label: 'Low compression',
    subtitle: 'High quality, larger file',
    jpegQuality: 88,
    webpQuality: 88,
  ),
  balanced(
    label: 'Balanced',
    subtitle: 'Good balance of quality and size',
    jpegQuality: 76,
    webpQuality: 76,
  ),
  high(
    label: 'High compression',
    subtitle: 'Smaller file, softer fine detail',
    jpegQuality: 52,
    webpQuality: 52,
  ),
  custom(
    label: 'Custom',
    subtitle: 'Choose exact quality and resize limits',
    jpegQuality: 76,
    webpQuality: 76,
  );

  const ImageCompressorPreset({
    required this.label,
    required this.subtitle,
    required this.jpegQuality,
    required this.webpQuality,
  });

  final String label;
  final String subtitle;
  final int jpegQuality;
  final int webpQuality;

  /// Resolves the recommended lossy quality (`10..100`) for [format].
  int qualityForFormat(ImageFormat format, {int customQuality = 76}) {
    if (this == ImageCompressorPreset.custom) {
      return customQuality.clamp(10, 100);
    }
    return switch (format) {
      ImageFormat.webp => webpQuality,
      ImageFormat.jpeg => jpegQuality,
      _ => customQuality.clamp(10, 100),
    };
  }
}
