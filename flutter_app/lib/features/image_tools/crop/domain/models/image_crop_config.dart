import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/crop_aspect_ratio_preset.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/normalized_crop_rect.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';

/// Immutable configuration for Crop, Rotate & Flip operations.
///
/// Transformation order (applied consistently in preview & isolate worker):
/// 1. Normalize EXIF orientation (`bakeOrientation`)
/// 2. Rotate clockwise by `rotationTurns * 90°`
/// 3. Flip horizontally / vertically in the rotated coordinate space
/// 4. Crop using [cropRect] (`0..1` normalized)
/// 5. Handle transparency (flatten onto white only for JPEG) and encode once
@immutable
class ImageCropConfig {
  const ImageCropConfig({
    this.aspectPreset = CropAspectRatioPreset.free,
    this.customRatioWidth,
    this.customRatioHeight,
    this.rotationTurns = 0,
    this.flipHorizontal = false,
    this.flipVertical = false,
    this.cropRect = NormalizedCropRect.full,
    this.outputFormat = ImageFormat.jpeg,
    this.quality = 90,
    this.stripMetadata = false,
  });

  static const int minQuality = 10;
  static const int maxQuality = 100;

  static const List<ImageFormat> supportedOutputFormats = [
    ImageFormat.jpeg,
    ImageFormat.png,
    ImageFormat.webp,
  ];

  final CropAspectRatioPreset aspectPreset;
  final double? customRatioWidth;
  final double? customRatioHeight;

  /// Number of clockwise 90° steps (`0..3`).
  final int rotationTurns;

  final bool flipHorizontal;
  final bool flipVertical;
  final NormalizedCropRect cropRect;
  final ImageFormat outputFormat;
  final int quality;
  final bool stripMetadata;

  int get rotationDegreesCw => (rotationTurns % 4) * 90;

  bool get swapsDimensions => (rotationTurns % 2) == 1;

  bool get hasTransformations =>
      (rotationTurns % 4) != 0 ||
      flipHorizontal ||
      flipVertical ||
      !cropRect.isFull;

  /// Returns transformed `(width, height)` after orientation-normalized rotation.
  ({int width, int height}) transformedDimensions(int origW, int origH) {
    return swapsDimensions
        ? (width: origH, height: origW)
        : (width: origW, height: origH);
  }

  double? resolvedAspectRatio(int origW, int origH) {
    final t = transformedDimensions(origW, origH);
    final origRatio = t.height > 0 ? t.width / t.height : null;
    return aspectPreset.resolveRatio(
      originalRatio: origRatio,
      customWidth: customRatioWidth,
      customHeight: customRatioHeight,
    );
  }

  static bool supportsLossyQuality(ImageFormat format) =>
      format == ImageFormat.jpeg || format == ImageFormat.webp;

  ImageCropConfig copyWith({
    CropAspectRatioPreset? aspectPreset,
    double? customRatioWidth,
    bool clearCustomRatioWidth = false,
    double? customRatioHeight,
    bool clearCustomRatioHeight = false,
    int? rotationTurns,
    bool? flipHorizontal,
    bool? flipVertical,
    NormalizedCropRect? cropRect,
    ImageFormat? outputFormat,
    int? quality,
    bool? stripMetadata,
  }) {
    return ImageCropConfig(
      aspectPreset: aspectPreset ?? this.aspectPreset,
      customRatioWidth: clearCustomRatioWidth
          ? null
          : (customRatioWidth ?? this.customRatioWidth),
      customRatioHeight: clearCustomRatioHeight
          ? null
          : (customRatioHeight ?? this.customRatioHeight),
      rotationTurns: ((rotationTurns ?? this.rotationTurns) % 4 + 4) % 4,
      flipHorizontal: flipHorizontal ?? this.flipHorizontal,
      flipVertical: flipVertical ?? this.flipVertical,
      cropRect: cropRect ?? this.cropRect,
      outputFormat: outputFormat ?? this.outputFormat,
      quality: (quality ?? this.quality).clamp(minQuality, maxQuality),
      stripMetadata: stripMetadata ?? this.stripMetadata,
    );
  }
}
