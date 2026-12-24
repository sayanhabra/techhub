import 'package:techhub_app/features/image_tools/editor/domain/models/image_adjustment_model.dart';

/// Real preset filters implemented strictly using [ImageAdjustmentModel] values.
enum ImageFilterType {
  original(
    label: 'Original',
    adjustments: ImageAdjustmentModel.neutral,
  ),
  blackAndWhite(
    label: 'Black & White',
    adjustments: ImageAdjustmentModel(
      contrast: 0.12,
      grayscale: true,
    ),
  ),
  vintage(
    label: 'Vintage',
    adjustments: ImageAdjustmentModel(
      brightness: 0.04,
      contrast: -0.08,
      saturation: -0.22,
      warmth: 0.25,
      sepia: true,
      vignette: 0.35,
    ),
  ),
  warm(
    label: 'Warm',
    adjustments: ImageAdjustmentModel(
      brightness: 0.05,
      saturation: 0.12,
      warmth: 0.35,
    ),
  ),
  cool(
    label: 'Cool',
    adjustments: ImageAdjustmentModel(
      contrast: 0.08,
      saturation: -0.05,
      warmth: -0.35,
    ),
  ),
  vivid(
    label: 'Vivid',
    adjustments: ImageAdjustmentModel(
      contrast: 0.18,
      saturation: 0.42,
      sharpen: 0.2,
    ),
  ),
  soft(
    label: 'Soft',
    adjustments: ImageAdjustmentModel(
      brightness: 0.1,
      contrast: -0.15,
      saturation: -0.12,
      blur: 1,
    ),
  ),
  dramatic(
    label: 'Dramatic',
    adjustments: ImageAdjustmentModel(
      exposure: -0.12,
      contrast: 0.35,
      saturation: -0.18,
      sharpen: 0.25,
      vignette: 0.55,
    ),
  );

  const ImageFilterType({
    required this.label,
    required this.adjustments,
  });

  final String label;
  final ImageAdjustmentModel adjustments;
}
