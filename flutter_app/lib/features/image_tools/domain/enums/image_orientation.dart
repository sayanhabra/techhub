/// Visual orientation derived from decoded image dimensions.
enum ImageOrientation {
  portrait('Portrait'),
  landscape('Landscape'),
  square('Square');

  const ImageOrientation(this.label);

  final String label;

  static ImageOrientation fromDimensions(int width, int height) {
    if (width <= 0 || height <= 0 || width == height) {
      return ImageOrientation.square;
    }
    return width > height
        ? ImageOrientation.landscape
        : ImageOrientation.portrait;
  }

  static ImageOrientation fromName(String? raw) {
    if (raw == null || raw.isEmpty) return ImageOrientation.square;
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return ImageOrientation.square;
  }
}

/// Standard EXIF orientation tag values (`1..8`).
enum ExifOrientation {
  normal(1, 'Normal (0°)', 0, false),
  flipHorizontal(2, 'Flipped horizontally', 0, true),
  rotate180(3, 'Rotated 180°', 180, false),
  flipVertical(4, 'Flipped vertically', 180, true),
  transpose(5, 'Transposed (90° CW + flip)', 90, true),
  rotate90Cw(6, 'Rotated 90° clockwise', 90, false),
  transverse(7, 'Transversed (270° CW + flip)', 270, true),
  rotate270Cw(8, 'Rotated 90° counter-clockwise', 270, false);

  const ExifOrientation(
    this.value,
    this.description,
    this.rotationDegreesCw,
    this.isMirrored,
  );

  final int value;
  final String description;
  final int rotationDegreesCw;
  final bool isMirrored;

  /// Whether normalizing this EXIF orientation swaps image width and height.
  bool get swapsDimensions => value >= 5 && value <= 8;

  bool get needsNormalization => this != ExifOrientation.normal;

  static ExifOrientation? fromValue(int? raw) {
    if (raw == null) return null;
    for (final orientation in values) {
      if (orientation.value == raw) return orientation;
    }
    return null;
  }
}
