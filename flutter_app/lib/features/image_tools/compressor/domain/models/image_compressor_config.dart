import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/compressor/domain/models/image_compression_preset.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_config.dart';

/// Supported output format options exposed by the Image Compressor UI.
enum CompressorOutputFormatOption {
  keepOriginal('Original'),
  jpeg('JPEG'),
  png('PNG'),
  webp('WebP');

  const CompressorOutputFormatOption(this.label);

  final String label;

  ImageFormat? toImageFormat() => switch (this) {
    keepOriginal => null,
    jpeg => ImageFormat.jpeg,
    png => ImageFormat.png,
    webp => ImageFormat.webp,
  };

  /// Resolves the actual encoded [ImageFormat] given a source [sourceFormat].
  ImageFormat resolveFor(ImageFormat sourceFormat) {
    return toImageFormat() ??
        (sourceFormat.canEncode ? sourceFormat : ImageFormat.jpeg);
  }
}

/// Immutable configuration for compressing one or more images offline.
@immutable
class ImageCompressorConfig {
  const ImageCompressorConfig({
    this.preset = ImageCompressorPreset.balanced,
    this.outputFormat = CompressorOutputFormatOption.keepOriginal,
    this.quality = 76,
    this.maxWidth,
    this.maxHeight,
    this.maintainAspectRatio = true,
    this.stripMetadata = true,
  });

  static const int minQuality = 10;
  static const int maxQuality = 100;
  static const int maxResizeDimensionPx = 12000;

  final ImageCompressorPreset preset;
  final CompressorOutputFormatOption outputFormat;

  /// Lossy encoder quality (`10..100`) used for JPEG and WebP only.
  final int quality;

  /// Optional maximum output width in pixels (only shrinks when larger).
  final int? maxWidth;

  /// Optional maximum output height in pixels (only shrinks when larger).
  final int? maxHeight;

  final bool maintainAspectRatio;
  final bool stripMetadata;

  int effectiveQualityFor(ImageFormat targetFormat) {
    return preset.qualityForFormat(targetFormat, customQuality: quality);
  }

  /// Whether the target format genuinely supports an adjustable lossy quality slider.
  static bool supportsLossyQuality(ImageFormat format) =>
      format == ImageFormat.jpeg || format == ImageFormat.webp;

  ImageCompressorConfig copyWith({
    ImageCompressorPreset? preset,
    CompressorOutputFormatOption? outputFormat,
    int? quality,
    int? maxWidth,
    bool clearMaxWidth = false,
    int? maxHeight,
    bool clearMaxHeight = false,
    bool? maintainAspectRatio,
    bool? stripMetadata,
  }) {
    return ImageCompressorConfig(
      preset: preset ?? this.preset,
      outputFormat: outputFormat ?? this.outputFormat,
      quality: (quality ?? this.quality).clamp(minQuality, maxQuality),
      maxWidth: clearMaxWidth ? null : (maxWidth ?? this.maxWidth),
      maxHeight: clearMaxHeight ? null : (maxHeight ?? this.maxHeight),
      maintainAspectRatio: maintainAspectRatio ?? this.maintainAspectRatio,
      stripMetadata: stripMetadata ?? this.stripMetadata,
    );
  }

  /// Converts to Phase 11.1's shared [ImageProcessingConfig] for a specific input file.
  ImageProcessingConfig toProcessingConfig({
    required String inputPath,
    required ImageFormat sourceFormat,
    String? outputDirectory,
  }) {
    final resolvedFormat = outputFormat.resolveFor(sourceFormat);
    final effectiveQuality = effectiveQualityFor(resolvedFormat);
    return ImageProcessingConfig(
      inputPath: inputPath,
      outputFormat: resolvedFormat,
      quality: effectiveQuality,
      targetWidth: maxWidth,
      targetHeight: maxHeight,
      maintainAspectRatio: maintainAspectRatio,
      outputDirectory: outputDirectory,
      options: {
        'preset': preset.name,
        'strip_metadata': stripMetadata,
        'only_downscale': true,
      },
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ImageCompressorConfig &&
            other.preset == preset &&
            other.outputFormat == outputFormat &&
            other.quality == quality &&
            other.maxWidth == maxWidth &&
            other.maxHeight == maxHeight &&
            other.maintainAspectRatio == maintainAspectRatio &&
            other.stripMetadata == stripMetadata);
  }

  @override
  int get hashCode => Object.hash(
    preset,
    outputFormat,
    quality,
    maxWidth,
    maxHeight,
    maintainAspectRatio,
    stripMetadata,
  );
}
