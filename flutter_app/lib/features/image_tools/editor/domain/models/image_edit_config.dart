import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/crop_aspect_ratio_preset.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/image_crop_config.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/normalized_crop_rect.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/editor/domain/enums/image_filter_type.dart';
import 'package:techhub_app/features/image_tools/editor/domain/models/image_adjustment_model.dart';

/// Non-destructive edit configuration applied identically during preview and final export.
///
/// Exact pipeline order:
/// 1. Normalize EXIF orientation (`bakeOrientation`)
/// 2. Rotate clockwise (`rotationTurns * 90°`)
/// 3. Flip horizontally / vertically
/// 4. Crop using normalized [cropRect]
/// 5. Tone & color adjustments (exposure → brightness → contrast → warmth → saturation → grayscale → sepia)
/// 6. Spatial effects (blur → sharpen → vignette)
/// 7. Handle alpha (flatten onto white only for JPEG) and encode once
@immutable
class ImageEditConfig {
  const ImageEditConfig({
    this.filter = ImageFilterType.original,
    this.adjustments = ImageAdjustmentModel.neutral,
    this.rotationTurns = 0,
    this.flipHorizontal = false,
    this.flipVertical = false,
    this.cropRect = NormalizedCropRect.full,
    this.aspectPreset = CropAspectRatioPreset.free,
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

  final ImageFilterType filter;
  final ImageAdjustmentModel adjustments;
  final int rotationTurns;
  final bool flipHorizontal;
  final bool flipVertical;
  final NormalizedCropRect cropRect;
  final CropAspectRatioPreset aspectPreset;
  final ImageFormat outputFormat;
  final int quality;
  final bool stripMetadata;

  bool get hasEdits =>
      !adjustments.isNeutral ||
      (rotationTurns % 4) != 0 ||
      flipHorizontal ||
      flipVertical ||
      !cropRect.isFull;

  /// Converts geometry fields into Phase 11.5's [ImageCropConfig] so
  /// `InteractiveCropCanvas` can be reused directly.
  ImageCropConfig toCropConfig() => ImageCropConfig(
    aspectPreset: aspectPreset,
    rotationTurns: rotationTurns,
    flipHorizontal: flipHorizontal,
    flipVertical: flipVertical,
    cropRect: cropRect,
    outputFormat: outputFormat,
    quality: quality,
    stripMetadata: stripMetadata,
  );

  static bool supportsLossyQuality(ImageFormat format) =>
      format == ImageFormat.jpeg || format == ImageFormat.webp;

  ImageEditConfig copyWith({
    ImageFilterType? filter,
    ImageAdjustmentModel? adjustments,
    int? rotationTurns,
    bool? flipHorizontal,
    bool? flipVertical,
    NormalizedCropRect? cropRect,
    CropAspectRatioPreset? aspectPreset,
    ImageFormat? outputFormat,
    int? quality,
    bool? stripMetadata,
  }) {
    return ImageEditConfig(
      filter: filter ?? this.filter,
      adjustments: adjustments ?? this.adjustments,
      rotationTurns: ((rotationTurns ?? this.rotationTurns) % 4 + 4) % 4,
      flipHorizontal: flipHorizontal ?? this.flipHorizontal,
      flipVertical: flipVertical ?? this.flipVertical,
      cropRect: cropRect ?? this.cropRect,
      aspectPreset: aspectPreset ?? this.aspectPreset,
      outputFormat: outputFormat ?? this.outputFormat,
      quality: (quality ?? this.quality).clamp(minQuality, maxQuality),
      stripMetadata: stripMetadata ?? this.stripMetadata,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ImageEditConfig &&
            other.filter == filter &&
            other.adjustments == adjustments &&
            other.rotationTurns == rotationTurns &&
            other.flipHorizontal == flipHorizontal &&
            other.flipVertical == flipVertical &&
            other.cropRect == cropRect &&
            other.aspectPreset == aspectPreset &&
            other.outputFormat == outputFormat &&
            other.quality == quality &&
            other.stripMetadata == stripMetadata);
  }

  @override
  int get hashCode => Object.hash(
    filter,
    adjustments,
    rotationTurns,
    flipHorizontal,
    flipVertical,
    cropRect,
    aspectPreset,
    outputFormat,
    quality,
    stripMetadata,
  );
}
