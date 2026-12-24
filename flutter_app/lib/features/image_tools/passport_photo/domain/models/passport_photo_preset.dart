/// Measurement unit for custom passport photo and sheet sizes.
enum PhysicalUnit {
  millimeters('mm'),
  inches('in'),
  pixels('px');

  const PhysicalUnit(this.shortLabel);

  final String shortLabel;
}

/// Configurable passport photo size presets.
///
/// Dimensions are reference sizes only — official requirements may vary by
/// authority and should always be verified before submission.
enum PassportPhotoPreset {
  india(
    label: 'India passport',
    subtitle: '35 × 45 mm reference',
    width: 35,
    height: 45,
    unit: PhysicalUnit.millimeters,
  ),
  usa(
    label: 'US passport',
    subtitle: '2 × 2 inches reference',
    width: 2,
    height: 2,
    unit: PhysicalUnit.inches,
  ),
  customMm(
    label: 'Custom (mm)',
    subtitle: 'Enter width & height in millimetres',
    width: 35,
    height: 45,
    unit: PhysicalUnit.millimeters,
  ),
  customInches(
    label: 'Custom (in)',
    subtitle: 'Enter width & height in inches',
    width: 2,
    height: 2,
    unit: PhysicalUnit.inches,
  ),
  customPixels(
    label: 'Custom (px)',
    subtitle: 'Enter exact pixel dimensions',
    width: 600,
    height: 600,
    unit: PhysicalUnit.pixels,
  );

  const PassportPhotoPreset({
    required this.label,
    required this.subtitle,
    required this.width,
    required this.height,
    required this.unit,
  });

  final String label;
  final String subtitle;
  final double width;
  final double height;
  final PhysicalUnit unit;

  bool get isCustom =>
      this == customMm || this == customInches || this == customPixels;

  /// Converts physical width/height at [dpi] to rounded pixel dimensions.
  static ({int widthPx, int heightPx}) calculatePixels({
    required double width,
    required double height,
    required PhysicalUnit unit,
    required int dpi,
  }) {
    if (width <= 0 || height <= 0 || dpi <= 0) {
      return (widthPx: 0, heightPx: 0);
    }
    return switch (unit) {
      PhysicalUnit.millimeters => (
        widthPx: (width * dpi / 25.4).round(),
        heightPx: (height * dpi / 25.4).round(),
      ),
      PhysicalUnit.inches => (
        widthPx: (width * dpi).round(),
        heightPx: (height * dpi).round(),
      ),
      PhysicalUnit.pixels => (
        widthPx: width.round(),
        heightPx: height.round(),
      ),
    };
  }
}
