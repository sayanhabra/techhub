import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/compressor/domain/models/image_compressor_config.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_config.dart';
import 'package:techhub_app/features/image_tools/resizer/domain/models/image_resize_mode.dart';
import 'package:techhub_app/features/image_tools/resizer/domain/models/image_resize_preset.dart';

/// Immutable configuration for single or batch image resizing.
@immutable
class ImageResizerConfig {
  const ImageResizerConfig({
    this.mode = ImageResizeToolMode.customDimensions,
    this.targetWidth,
    this.targetHeight,
    this.percentage = 50,
    this.preset = ImageResizePreset.instagramSquare,
    this.maintainAspectRatio = true,
    this.outputFormat = CompressorOutputFormatOption.keepOriginal,
    this.quality = 88,
    this.stripMetadata = false,
  });

  static const int minDimensionPx = 1;
  static const int maxDimensionPx = 12000;
  static const int maxOutputTotalPixels = 50000000; // 50 MP safety limit
  static const int minQuality = 10;
  static const int maxQuality = 100;
  static const double minPercentage = 5;
  static const double maxPercentage = 400;

  static const List<int> quickPercentages = [25, 50, 75, 100, 150, 200];

  final ImageResizeToolMode mode;
  final int? targetWidth;
  final int? targetHeight;
  final double percentage;
  final ImageResizePreset preset;
  final bool maintainAspectRatio;
  final CompressorOutputFormatOption outputFormat;
  final int quality;
  final bool stripMetadata;

  int? get effectiveWidth => switch (mode) {
    ImageResizeToolMode.customDimensions => targetWidth,
    ImageResizeToolMode.preset => preset.width ?? targetWidth,
    ImageResizeToolMode.percentage => null,
  };

  int? get effectiveHeight => switch (mode) {
    ImageResizeToolMode.customDimensions => targetHeight,
    ImageResizeToolMode.preset => preset.height ?? targetHeight,
    ImageResizeToolMode.percentage => null,
  };

  static bool supportsLossyQuality(ImageFormat format) =>
      ImageCompressorConfig.supportsLossyQuality(format);

  ImageResizerConfig copyWith({
    ImageResizeToolMode? mode,
    int? targetWidth,
    bool clearTargetWidth = false,
    int? targetHeight,
    bool clearTargetHeight = false,
    double? percentage,
    ImageResizePreset? preset,
    bool? maintainAspectRatio,
    CompressorOutputFormatOption? outputFormat,
    int? quality,
    bool? stripMetadata,
  }) {
    return ImageResizerConfig(
      mode: mode ?? this.mode,
      targetWidth: clearTargetWidth ? null : (targetWidth ?? this.targetWidth),
      targetHeight: clearTargetHeight
          ? null
          : (targetHeight ?? this.targetHeight),
      percentage: percentage ?? this.percentage,
      preset: preset ?? this.preset,
      maintainAspectRatio: maintainAspectRatio ?? this.maintainAspectRatio,
      outputFormat: outputFormat ?? this.outputFormat,
      quality: (quality ?? this.quality).clamp(minQuality, maxQuality),
      stripMetadata: stripMetadata ?? this.stripMetadata,
    );
  }

  /// Maps to Phase 11.1's shared [ImageProcessingConfig] for one image file.
  ImageProcessingConfig toProcessingConfig({
    required String inputPath,
    required ImageFormat sourceFormat,
    String? outputDirectory,
  }) {
    final resolvedFormat = outputFormat.resolveFor(sourceFormat);
    return ImageProcessingConfig(
      inputPath: inputPath,
      outputFormat: resolvedFormat,
      quality: quality.clamp(minQuality, maxQuality),
      targetWidth: effectiveWidth,
      targetHeight: effectiveHeight,
      maintainAspectRatio: maintainAspectRatio,
      outputDirectory: outputDirectory,
      options: {
        'resize_mode': mode.name,
        'percentage': percentage,
        'preset': preset.name,
        'strip_metadata': stripMetadata,
      },
    );
  }
}
