/// Compression quality presets balancing output file size and fidelity.
enum CompressionPreset {
  low(
    'Low Compression',
    'High Quality',
    'Minimal quality reduction (up to 300 DPI). Preserves crisp vectors, fonts, and fine photo detail.',
  ),
  medium(
    'Medium Compression',
    'Recommended',
    'Balanced reduction (150 DPI, medium JPEG image optimization). Keeps text and vectors sharp.',
  ),
  high(
    'High Compression',
    'Smallest File',
    'Strongest downsampling (96 DPI, stronger JPEG compression). Embedded photos may look softer.',
  );

  const CompressionPreset(this.title, this.badgeLabel, this.description);

  final String title;
  final String badgeLabel;
  final String description;
}

/// Target maximum resolution (DPI) applied to embedded opaque images when oversized.
enum PdfCompressDpiPreset {
  dpi72(72, '72 DPI'),
  dpi96(96, '96 DPI'),
  dpi150(150, '150 DPI'),
  dpi200(200, '200 DPI'),
  dpi300(300, '300 DPI');

  const PdfCompressDpiPreset(this.dpi, this.label);

  final int dpi;
  final String label;
}

/// JPEG recompression quality factor applied to eligible embedded images.
enum PdfCompressJpegQuality {
  low(55, 'Low'),
  medium(75, 'Medium'),
  high(90, 'High');

  const PdfCompressJpegQuality(this.qualityValue, this.label);

  final int qualityValue;
  final String label;
}

/// Color-space handling for recompressed embedded images.
enum PdfCompressColorMode {
  preserveOriginal('Preserve Original'),
  grayscale('Grayscale Images');

  const PdfCompressColorMode(this.label);

  final String label;
}
