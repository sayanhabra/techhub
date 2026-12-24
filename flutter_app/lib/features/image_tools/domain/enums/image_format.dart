/// Shared image format abstraction with explicit capability flags.
///
/// Capabilities reflect what the current offline TechHub+ pure-Dart engine
/// (`package:image`) genuinely supports — HEIC/HEIF is included only so it
/// can be accurately detected and reported as unsupported rather than mislabeled.
enum ImageFormat {
  jpeg(
    label: 'JPEG',
    canonicalExtension: 'jpg',
    extensions: ['jpg', 'jpeg', 'jpe'],
    mimeType: 'image/jpeg',
    canDecode: true,
    canEncode: true,
    supportsMetadata: true,
    supportsAnimation: false,
    supportsTransparency: false,
  ),
  png(
    label: 'PNG',
    canonicalExtension: 'png',
    extensions: ['png'],
    mimeType: 'image/png',
    canDecode: true,
    canEncode: true,
    supportsMetadata: false,
    supportsAnimation: false,
    supportsTransparency: true,
  ),
  webp(
    label: 'WebP',
    canonicalExtension: 'webp',
    extensions: ['webp'],
    mimeType: 'image/webp',
    canDecode: true,
    canEncode: true,
    supportsMetadata: true,
    supportsAnimation: false,
    supportsTransparency: true,
  ),
  gif(
    label: 'GIF',
    canonicalExtension: 'gif',
    extensions: ['gif'],
    mimeType: 'image/gif',
    canDecode: true,
    canEncode: true,
    supportsMetadata: false,
    supportsAnimation: true,
    supportsTransparency: true,
  ),
  bmp(
    label: 'BMP',
    canonicalExtension: 'bmp',
    extensions: ['bmp', 'dib'],
    mimeType: 'image/bmp',
    canDecode: true,
    canEncode: true,
    supportsMetadata: false,
    supportsAnimation: false,
    supportsTransparency: false,
  ),
  heic(
    label: 'HEIC/HEIF',
    canonicalExtension: 'heic',
    extensions: ['heic', 'heif'],
    mimeType: 'image/heic',
    canDecode: false,
    canEncode: false,
    supportsMetadata: false,
    supportsAnimation: false,
    supportsTransparency: false,
  ),
  unknown(
    label: 'Unknown',
    canonicalExtension: '',
    extensions: [],
    mimeType: 'application/octet-stream',
    canDecode: false,
    canEncode: false,
    supportsMetadata: false,
    supportsAnimation: false,
    supportsTransparency: false,
  );

  const ImageFormat({
    required this.label,
    required this.canonicalExtension,
    required this.extensions,
    required this.mimeType,
    required this.canDecode,
    required this.canEncode,
    required this.supportsMetadata,
    required this.supportsAnimation,
    required this.supportsTransparency,
  });

  final String label;
  final String canonicalExtension;
  final List<String> extensions;
  final String mimeType;

  /// Whether this format can be decoded offline by the shared engine.
  final bool canDecode;

  /// Whether this format can be encoded offline by the shared engine.
  final bool canEncode;

  /// Whether EXIF metadata extraction is supported for this format.
  final bool supportsMetadata;

  /// Whether multi-frame animated images exist and are detected for this format.
  ///
  /// Static-image operations must check this and never silently flatten
  /// animated files into a single frame.
  final bool supportsAnimation;

  /// Whether this format supports an alpha/transparency channel.
  final bool supportsTransparency;

  bool get isKnown => this != ImageFormat.unknown;

  bool get isSupportedInput => canDecode;

  bool get isSupportedOutput => canEncode;

  static List<ImageFormat> get supportedInputFormats => List.unmodifiable(
    values.where((f) => f.canDecode),
  );

  static List<ImageFormat> get supportedOutputFormats => List.unmodifiable(
    values.where((f) => f.canEncode),
  );

  static List<ImageFormat> get supportedMetadataFormats => List.unmodifiable(
    values.where((f) => f.supportsMetadata),
  );

  static List<ImageFormat> get animatedFormats => List.unmodifiable(
    values.where((f) => f.supportsAnimation),
  );

  static List<ImageFormat> get transparentFormats => List.unmodifiable(
    values.where((f) => f.supportsTransparency),
  );

  static List<String> get supportedInputExtensions => List.unmodifiable(
    supportedInputFormats.expand((f) => f.extensions),
  );

  /// Resolves a format from a file extension (without relying on it for validation).
  static ImageFormat fromExtension(String rawExtension) {
    final normalized = rawExtension.trim().toLowerCase().replaceFirst(
      RegExp(r'^\.+'),
      '',
    );
    if (normalized.isEmpty) return ImageFormat.unknown;
    for (final format in values) {
      if (format.extensions.contains(normalized)) return format;
    }
    return ImageFormat.unknown;
  }

  /// Resolves a format from a MIME type string.
  static ImageFormat fromMimeType(String? rawMime) {
    final normalized = rawMime?.trim().toLowerCase() ?? '';
    if (normalized.isEmpty) return ImageFormat.unknown;
    if (normalized == 'image/jpg' || normalized == 'image/pjpeg') {
      return ImageFormat.jpeg;
    }
    if (normalized == 'image/heif' || normalized == 'image/heic-sequence') {
      return ImageFormat.heic;
    }
    for (final format in values) {
      if (format.mimeType == normalized) return format;
    }
    return ImageFormat.unknown;
  }

  /// Parses an [ImageFormat] from its enum [name], defaulting to [unknown].
  static ImageFormat fromName(String? raw) {
    if (raw == null || raw.isEmpty) return ImageFormat.unknown;
    final lower = raw.trim().toLowerCase();
    if (lower == 'jpg') return ImageFormat.jpeg;
    if (lower == 'heif') return ImageFormat.heic;
    for (final format in values) {
      if (format.name.toLowerCase() == lower) return format;
    }
    return ImageFormat.unknown;
  }
}
