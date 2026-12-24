/// Compression quality presets balancing output file size and fidelity.
enum CompressionPreset {
  low(
    'Low Compression',
    'High Quality',
    'Best quality, larger output. Conservative 200 DPI image downsampling and high JPEG quality.',
  ),
  medium(
    'Medium Compression',
    'Recommended',
    'Balanced quality and size. Moderate 120 DPI downsampling and JPEG optimization.',
  ),
  high(
    'High Compression',
    'Smallest File',
    'Smaller output, lower image quality. Aggressive 72 DPI downsampling and lower JPEG quality.',
  ),
  custom(
    'Custom Target Size',
    'Maximum Size',
    'Choose your maximum output size. The engine uses bounded retries and reports if the target is not achievable.',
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
  dpi120(120, '120 DPI'),
  dpi150(150, '150 DPI'),
  dpi200(200, '200 DPI'),
  dpi300(300, '300 DPI');

  const PdfCompressDpiPreset(this.dpi, this.label);

  final int dpi;
  final String label;
}

/// JPEG recompression quality factor applied to eligible embedded images.
enum PdfCompressJpegQuality {
  low(40, 'Low'),
  minimum(25, 'Minimum'),
  medium(65, 'Medium'),
  high(85, 'High');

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
