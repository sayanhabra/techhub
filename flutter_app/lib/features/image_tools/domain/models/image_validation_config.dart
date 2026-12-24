import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';

/// Configurable safety limits and format rules for [ImageValidationService].
@immutable
class ImageValidationConfig {
  const ImageValidationConfig({
    this.maxFileSizeBytes = defaultMaxFileSizeBytes,
    this.maxWidthPx = defaultMaxWidthPx,
    this.maxHeightPx = defaultMaxHeightPx,
    this.maxTotalPixels = defaultMaxTotalPixels,
    this.minDimensionPx = 1,
    this.allowAnimated = false,
    this.allowedInputFormats,
    this.requiredOutputFormat,
  });

  /// Default maximum input size: 30 MB (safe for mobile decoding without OOM).
  static const int defaultMaxFileSizeBytes = 30 * 1024 * 1024;

  /// Default maximum single edge length in pixels.
  static const int defaultMaxWidthPx = 12000;
  static const int defaultMaxHeightPx = 12000;

  /// Default maximum total pixel count (~50 MP, ~200 MB raw RGBA buffer).
  static const int defaultMaxTotalPixels = 50000000;

  final int maxFileSizeBytes;
  final int maxWidthPx;
  final int maxHeightPx;
  final int maxTotalPixels;
  final int minDimensionPx;

  /// When `false`, multi-frame animated images are rejected explicitly rather
  /// than silently flattened into a single frame.
  final bool allowAnimated;

  /// Optional override limiting accepted input formats; defaults to all
  /// [ImageFormat.supportedInputFormats].
  final Set<ImageFormat>? allowedInputFormats;

  /// Optional target output format checked for encoding support.
  final ImageFormat? requiredOutputFormat;

  Set<ImageFormat> get effectiveAllowedInputFormats =>
      allowedInputFormats ?? ImageFormat.supportedInputFormats.toSet();

  ImageValidationConfig copyWith({
    int? maxFileSizeBytes,
    int? maxWidthPx,
    int? maxHeightPx,
    int? maxTotalPixels,
    int? minDimensionPx,
    bool? allowAnimated,
    Set<ImageFormat>? allowedInputFormats,
    ImageFormat? requiredOutputFormat,
    bool clearRequiredOutputFormat = false,
  }) {
    return ImageValidationConfig(
      maxFileSizeBytes: maxFileSizeBytes ?? this.maxFileSizeBytes,
      maxWidthPx: maxWidthPx ?? this.maxWidthPx,
      maxHeightPx: maxHeightPx ?? this.maxHeightPx,
      maxTotalPixels: maxTotalPixels ?? this.maxTotalPixels,
      minDimensionPx: minDimensionPx ?? this.minDimensionPx,
      allowAnimated: allowAnimated ?? this.allowAnimated,
      allowedInputFormats: allowedInputFormats ?? this.allowedInputFormats,
      requiredOutputFormat: clearRequiredOutputFormat
          ? null
          : (requiredOutputFormat ?? this.requiredOutputFormat),
    );
  }
}
