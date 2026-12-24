/// Crop aspect ratio presets supported by the Phase 11.5 Image Crop & Rotate tool.
enum CropAspectRatioPreset {
  free('Free', null),
  original('Original', null),
  square('1:1', 1.0),
  ratio3x4('3:4', 3 / 4),
  ratio4x3('4:3', 4 / 3),
  ratio9x16('9:16', 9 / 16),
  ratio16x9('16:9', 16 / 9),
  ratio2x3('2:3', 2 / 3),
  ratio3x2('3:2', 3 / 2),
  custom('Custom', null);

  const CropAspectRatioPreset(this.label, this.fixedRatio);

  final String label;
  final double? fixedRatio;

  /// Resolves the target width/height ratio (`null` means unconstrained free-form).
  double? resolveRatio({
    double? originalRatio,
    double? customWidth,
    double? customHeight,
  }) {
    return switch (this) {
      free => null,
      original =>
        (originalRatio != null && originalRatio > 0) ? originalRatio : null,
      custom =>
        (customWidth != null &&
                customHeight != null &&
                customWidth > 0 &&
                customHeight > 0)
            ? customWidth / customHeight
            : null,
      _ => fixedRatio,
    };
  }
}
