import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/converter/domain/models/image_background_color.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_config.dart';

/// Immutable configuration for offline image format conversion.
@immutable
class ImageConverterConfig {
  const ImageConverterConfig({
    this.outputFormat = ImageFormat.jpeg,
    this.quality = 88,
    this.backgroundColor = ImageBackgroundColorPreset.white,
    this.stripMetadata = false,
  });

  static const int minQuality = 10;
  static const int maxQuality = 100;

  final ImageFormat outputFormat;
  final int quality;

  /// Background fill color applied when converting alpha images to formats
  /// without transparency (defaults strictly to white).
  final ImageBackgroundColorPreset backgroundColor;

  final bool stripMetadata;

  ImageConverterConfig copyWith({
    ImageFormat? outputFormat,
    int? quality,
    ImageBackgroundColorPreset? backgroundColor,
    bool? stripMetadata,
  }) {
    return ImageConverterConfig(
      outputFormat: outputFormat ?? this.outputFormat,
      quality: (quality ?? this.quality).clamp(minQuality, maxQuality),
      backgroundColor: backgroundColor ?? this.backgroundColor,
      stripMetadata: stripMetadata ?? this.stripMetadata,
    );
  }

  /// Maps to Phase 11.1's shared [ImageProcessingConfig].
  ImageProcessingConfig toProcessingConfig({
    required String inputPath,
    String? outputDirectory,
  }) {
    return ImageProcessingConfig(
      inputPath: inputPath,
      outputFormat: outputFormat,
      quality: quality.clamp(minQuality, maxQuality),
      outputDirectory: outputDirectory,
      options: {
        'bg_rgb': backgroundColor.packedRgb,
        'strip_metadata': stripMetadata,
      },
    );
  }
}
