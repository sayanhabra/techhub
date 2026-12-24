import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';

/// Shared immutable processing configuration passed to image operations.
@immutable
class ImageProcessingConfig {
  const ImageProcessingConfig({
    required this.inputPath,
    required this.outputFormat,
    this.quality = 80,
    this.targetWidth,
    this.targetHeight,
    this.maintainAspectRatio = true,
    this.outputDirectory,
    this.options = const {},
  });

  final String inputPath;
  final ImageFormat outputFormat;

  /// Encoding quality (`1..100`). Meaning depends on [outputFormat].
  final int quality;

  final int? targetWidth;
  final int? targetHeight;
  final bool maintainAspectRatio;

  /// Optional override directory; when null, the service uses the managed output directory.
  final String? outputDirectory;

  /// Operation-specific extensible parameters (must contain only isolate-safe primitives).
  final Map<String, Object?> options;

  ImageProcessingConfig copyWith({
    String? inputPath,
    ImageFormat? outputFormat,
    int? quality,
    int? targetWidth,
    bool clearTargetWidth = false,
    int? targetHeight,
    bool clearTargetHeight = false,
    bool? maintainAspectRatio,
    String? outputDirectory,
    bool clearOutputDirectory = false,
    Map<String, Object?>? options,
  }) {
    return ImageProcessingConfig(
      inputPath: inputPath ?? this.inputPath,
      outputFormat: outputFormat ?? this.outputFormat,
      quality: quality ?? this.quality,
      targetWidth: clearTargetWidth ? null : (targetWidth ?? this.targetWidth),
      targetHeight: clearTargetHeight
          ? null
          : (targetHeight ?? this.targetHeight),
      maintainAspectRatio: maintainAspectRatio ?? this.maintainAspectRatio,
      outputDirectory: clearOutputDirectory
          ? null
          : (outputDirectory ?? this.outputDirectory),
      options: options ?? this.options,
    );
  }

  Map<String, dynamic> toJson() => {
    'input_path': inputPath,
    'output_format': outputFormat.name,
    'quality': quality,
    if (targetWidth != null) 'target_width': targetWidth,
    if (targetHeight != null) 'target_height': targetHeight,
    'maintain_aspect_ratio': maintainAspectRatio,
    if (outputDirectory != null) 'output_directory': outputDirectory,
    'options': options,
  };

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ImageProcessingConfig &&
            other.inputPath == inputPath &&
            other.outputFormat == outputFormat &&
            other.quality == quality &&
            other.targetWidth == targetWidth &&
            other.targetHeight == targetHeight &&
            other.maintainAspectRatio == maintainAspectRatio &&
            other.outputDirectory == outputDirectory &&
            mapEquals(other.options, options));
  }

  @override
  int get hashCode => Object.hash(
    inputPath,
    outputFormat,
    quality,
    targetWidth,
    targetHeight,
    maintainAspectRatio,
    outputDirectory,
    Object.hashAllUnordered(
      options.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}
