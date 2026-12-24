import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';

/// Capability-driven conversion matrix derived directly from [ImageFormat].
///
/// Only genuinely decodable/encodable formats are exposed — unsupported
/// formats (such as HEIC/HEIF) are never offered as conversion outputs.
abstract final class ImageConversionMatrix {
  /// All formats the offline engine can genuinely decode as input.
  ///
  /// Static GIF is accepted as input; animated GIFs are explicitly rejected
  /// by validation (`allowAnimated: false`).
  static List<ImageFormat> get supportedInputFormats =>
      ImageFormat.supportedInputFormats;

  /// All formats offered as conversion output targets.
  ///
  /// Excludes GIF from output targets to prevent misleading users into
  /// expecting animated GIF encoding or lossy GIF optimization.
  static List<ImageFormat> get supportedOutputFormats => List.unmodifiable(
    ImageFormat.supportedOutputFormats.where((f) => f != ImageFormat.gif),
  );

  /// Whether converting from [source] to [target] is genuinely supported offline.
  static bool canConvert({
    required ImageFormat source,
    required ImageFormat target,
  }) {
    return source.canDecode &&
        target.canEncode &&
        supportedOutputFormats.contains(target);
  }

  /// Whether converting from [source] to [target] can lose alpha transparency.
  static bool mayLoseTransparency({
    required ImageFormat source,
    required ImageFormat target,
    bool? hasDetectedAlpha,
  }) {
    if (target.supportsTransparency) return false;
    if (hasDetectedAlpha != null) return hasDetectedAlpha;
    return source.supportsTransparency;
  }

  /// Whether [target] supports an adjustable lossy quality slider.
  static bool supportsLossyQuality(ImageFormat target) {
    return target == ImageFormat.jpeg || target == ImageFormat.webp;
  }

  /// Valid target formats available for converting [source].
  static List<ImageFormat> targetsFor(ImageFormat source) {
    if (!source.canDecode) return const [];
    return supportedOutputFormats;
  }
}
