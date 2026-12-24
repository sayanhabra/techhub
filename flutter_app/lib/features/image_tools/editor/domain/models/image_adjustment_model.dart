import 'package:flutter/foundation.dart';

/// Numeric pixel adjustment parameters with safe bounded ranges.
@immutable
class ImageAdjustmentModel {
  const ImageAdjustmentModel({
    this.brightness = 0.0,
    this.contrast = 0.0,
    this.saturation = 0.0,
    this.exposure = 0.0,
    this.warmth = 0.0,
    this.blur = 0,
    this.sharpen = 0.0,
    this.vignette = 0.0,
    this.grayscale = false,
    this.sepia = false,
  });

  static const ImageAdjustmentModel neutral = ImageAdjustmentModel();

  static const double minSigned = -1.0;
  static const double maxSigned = 1.0;
  static const int minBlur = 0;
  static const int maxBlur = 10;
  static const double minEffect = 0.0;
  static const double maxEffect = 1.0;

  /// Additive brightness offset (`-1.0..1.0`).
  final double brightness;

  /// Linear contrast pivot multiplier around mid-gray (`-1.0..1.0`).
  final double contrast;

  /// Saturation blend toward/away from luma (`-1.0..1.0`).
  final double saturation;

  /// Exposure EV adjustment mapped via `2^exposure` (`-1.0..1.0`).
  final double exposure;

  /// Warmth/temperature shift between blue and red channels (`-1.0..1.0`).
  final double warmth;

  /// Gaussian blur radius in pixels (`0..10`).
  final int blur;

  /// Unsharp-mask sharpen strength (`0.0..1.0`).
  final double sharpen;

  /// Radial corner darkening intensity (`0.0..1.0`).
  final double vignette;

  final bool grayscale;
  final bool sepia;

  bool get isNeutral =>
      brightness == 0.0 &&
      contrast == 0.0 &&
      saturation == 0.0 &&
      exposure == 0.0 &&
      warmth == 0.0 &&
      blur == 0 &&
      sharpen == 0.0 &&
      vignette == 0.0 &&
      !grayscale &&
      !sepia;

  bool get hasColorAdjustments =>
      brightness != 0.0 ||
      contrast != 0.0 ||
      saturation != 0.0 ||
      exposure != 0.0 ||
      warmth != 0.0 ||
      grayscale ||
      sepia;

  bool get isValid =>
      !brightness.isNaN &&
      !contrast.isNaN &&
      !saturation.isNaN &&
      !exposure.isNaN &&
      !warmth.isNaN &&
      !sharpen.isNaN &&
      !vignette.isNaN &&
      brightness >= minSigned &&
      brightness <= maxSigned &&
      contrast >= minSigned &&
      contrast <= maxSigned &&
      saturation >= minSigned &&
      saturation <= maxSigned &&
      exposure >= minSigned &&
      exposure <= maxSigned &&
      warmth >= minSigned &&
      warmth <= maxSigned &&
      blur >= minBlur &&
      blur <= maxBlur &&
      sharpen >= minEffect &&
      sharpen <= maxEffect &&
      vignette >= minEffect &&
      vignette <= maxEffect;

  ImageAdjustmentModel copyWith({
    double? brightness,
    double? contrast,
    double? saturation,
    double? exposure,
    double? warmth,
    int? blur,
    double? sharpen,
    double? vignette,
    bool? grayscale,
    bool? sepia,
  }) {
    return ImageAdjustmentModel(
      brightness: (brightness ?? this.brightness).clamp(minSigned, maxSigned),
      contrast: (contrast ?? this.contrast).clamp(minSigned, maxSigned),
      saturation: (saturation ?? this.saturation).clamp(minSigned, maxSigned),
      exposure: (exposure ?? this.exposure).clamp(minSigned, maxSigned),
      warmth: (warmth ?? this.warmth).clamp(minSigned, maxSigned),
      blur: (blur ?? this.blur).clamp(minBlur, maxBlur),
      sharpen: (sharpen ?? this.sharpen).clamp(minEffect, maxEffect),
      vignette: (vignette ?? this.vignette).clamp(minEffect, maxEffect),
      grayscale: grayscale ?? this.grayscale,
      sepia: sepia ?? this.sepia,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ImageAdjustmentModel &&
            other.brightness == brightness &&
            other.contrast == contrast &&
            other.saturation == saturation &&
            other.exposure == exposure &&
            other.warmth == warmth &&
            other.blur == blur &&
            other.sharpen == sharpen &&
            other.vignette == vignette &&
            other.grayscale == grayscale &&
            other.sepia == sepia);
  }

  @override
  int get hashCode => Object.hash(
    brightness,
    contrast,
    saturation,
    exposure,
    warmth,
    blur,
    sharpen,
    vignette,
    grayscale,
    sepia,
  );
}
