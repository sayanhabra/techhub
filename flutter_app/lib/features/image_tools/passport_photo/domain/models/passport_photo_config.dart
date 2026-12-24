import 'package:flutter/material.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/normalized_crop_rect.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/passport_photo/domain/models/passport_photo_preset.dart';
import 'package:techhub_app/features/image_tools/passport_photo/domain/models/passport_sheet_config.dart';

/// Background options offered in the Passport Photo Maker.
enum PassportBackgroundOption {
  original('Keep original', null),
  white('White', Color(0xFFFFFFFF)),
  lightBlue('Light blue', Color(0xFFD6ECFA)),
  red('Red', Color(0xFFDC2626)),
  custom('Custom', Color(0xFFE2E8F0)),
  transparent('Transparent', null);

  const PassportBackgroundOption(this.label, this.defaultColor);

  final String label;
  final Color? defaultColor;

  /// Whether this option requires the Phase 11.6 AI background remover engine.
  bool get requiresBackgroundRemoval => this != original;
}

@immutable
class PassportPhotoConfig {
  const PassportPhotoConfig({
    this.preset = PassportPhotoPreset.india,
    this.customWidth = 35,
    this.customHeight = 45,
    this.dpi = 300,
    this.cropRect = NormalizedCropRect.full,
    this.backgroundOption = PassportBackgroundOption.original,
    this.customBackgroundColor = const Color(0xFFFFFFFF),
    this.outputFormat = ImageFormat.jpeg,
    this.quality = 92,
    this.sheetConfig = const PassportSheetConfig(),
  });

  static const List<int> dpiPresets = [150, 300, 600];
  static const int minDpi = 72;
  static const int maxDpi = 1200;
  static const int maxPhotoDimensionPx = 10000;
  static const int maxPhotoTotalPixels = 40000000;

  static const List<Color> customColorSwatches = [
    Color(0xFFFFFFFF),
    Color(0xFFD6ECFA),
    Color(0xFFBFDBFE),
    Color(0xFFDC2626),
    Color(0xFFF1F5F9),
    Color(0xFFE2E8F0),
    Color(0xFFCBD5E1),
  ];

  static const List<ImageFormat> supportedExportFormats = [
    ImageFormat.jpeg,
    ImageFormat.png,
  ];

  final PassportPhotoPreset preset;
  final double customWidth;
  final double customHeight;
  final int dpi;
  final NormalizedCropRect cropRect;
  final PassportBackgroundOption backgroundOption;
  final Color customBackgroundColor;
  final ImageFormat outputFormat;
  final int quality;
  final PassportSheetConfig sheetConfig;

  double get effectivePhysicalWidth =>
      preset.isCustom ? customWidth : preset.width;

  double get effectivePhysicalHeight =>
      preset.isCustom ? customHeight : preset.height;

  PhysicalUnit get effectiveUnit => preset.unit;

  ({int widthPx, int heightPx}) get outputPixelDimensions =>
      PassportPhotoPreset.calculatePixels(
        width: effectivePhysicalWidth,
        height: effectivePhysicalHeight,
        unit: effectiveUnit,
        dpi: dpi,
      );

  double get targetAspectRatio {
    final w = effectivePhysicalWidth;
    final h = effectivePhysicalHeight;
    return (w > 0 && h > 0) ? (w / h) : (35 / 45);
  }

  Color? get resolvedBackgroundColor => switch (backgroundOption) {
    PassportBackgroundOption.white => const Color(0xFFFFFFFF),
    PassportBackgroundOption.lightBlue => const Color(0xFFD6ECFA),
    PassportBackgroundOption.red => const Color(0xFFDC2626),
    PassportBackgroundOption.custom => customBackgroundColor,
    _ => null,
  };

  PassportPhotoConfig copyWith({
    PassportPhotoPreset? preset,
    double? customWidth,
    double? customHeight,
    int? dpi,
    NormalizedCropRect? cropRect,
    PassportBackgroundOption? backgroundOption,
    Color? customBackgroundColor,
    ImageFormat? outputFormat,
    int? quality,
    PassportSheetConfig? sheetConfig,
  }) {
    return PassportPhotoConfig(
      preset: preset ?? this.preset,
      customWidth: customWidth ?? this.customWidth,
      customHeight: customHeight ?? this.customHeight,
      dpi: (dpi ?? this.dpi).clamp(minDpi, maxDpi),
      cropRect: cropRect ?? this.cropRect,
      backgroundOption: backgroundOption ?? this.backgroundOption,
      customBackgroundColor:
          customBackgroundColor ?? this.customBackgroundColor,
      outputFormat: outputFormat ?? this.outputFormat,
      quality: (quality ?? this.quality).clamp(10, 100),
      sheetConfig: sheetConfig ?? this.sheetConfig,
    );
  }
}
