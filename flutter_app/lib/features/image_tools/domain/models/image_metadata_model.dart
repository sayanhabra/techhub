import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_orientation.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_dimensions_model.dart';

/// Real extracted metadata for an image file.
@immutable
class ImageMetadataModel {
  const ImageMetadataModel({
    required this.width,
    required this.height,
    required this.fileSizeBytes,
    required this.aspectRatio,
    required this.mimeType,
    required this.supportsTransparency,
    this.hasTransparency,
    this.exifOrientation,
    this.frameCount,
    this.isAnimated = false,
    this.createdAt,
    this.modifiedAt,
  });

  final int width;
  final int height;
  final int fileSizeBytes;
  final double aspectRatio;
  final String mimeType;

  /// Whether the format itself can carry an alpha channel.
  final bool supportsTransparency;

  /// Whether the decoded image actually contains an alpha channel (`null` if unknown).
  final bool? hasTransparency;

  /// Raw EXIF orientation tag (`1..8`) when present and readable.
  final int? exifOrientation;

  /// Number of animation/image frames when detectable (`1` for static images).
  final int? frameCount;

  /// Whether the image contains multiple animated frames.
  final bool isAnimated;

  /// File creation/changed timestamp from filesystem stats when available.
  final DateTime? createdAt;

  /// File modification timestamp from filesystem stats when available.
  final DateTime? modifiedAt;

  ImageDimensionsModel get dimensions =>
      ImageDimensionsModel.fromSize(width: width, height: height);

  ExifOrientation? get parsedExifOrientation =>
      ExifOrientation.fromValue(exifOrientation);

  ImageMetadataModel copyWith({
    int? width,
    int? height,
    int? fileSizeBytes,
    double? aspectRatio,
    String? mimeType,
    bool? supportsTransparency,
    bool? hasTransparency,
    bool clearHasTransparency = false,
    int? exifOrientation,
    bool clearExifOrientation = false,
    int? frameCount,
    bool clearFrameCount = false,
    bool? isAnimated,
    DateTime? createdAt,
    DateTime? modifiedAt,
  }) {
    final nextW = width ?? this.width;
    final nextH = height ?? this.height;
    return ImageMetadataModel(
      width: nextW,
      height: nextH,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      aspectRatio: aspectRatio ?? (nextH > 0 ? nextW / nextH : 0.0),
      mimeType: mimeType ?? this.mimeType,
      supportsTransparency: supportsTransparency ?? this.supportsTransparency,
      hasTransparency: clearHasTransparency
          ? null
          : (hasTransparency ?? this.hasTransparency),
      exifOrientation: clearExifOrientation
          ? null
          : (exifOrientation ?? this.exifOrientation),
      frameCount: clearFrameCount ? null : (frameCount ?? this.frameCount),
      isAnimated: isAnimated ?? this.isAnimated,
      createdAt: createdAt ?? this.createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'width': width,
    'height': height,
    'file_size_bytes': fileSizeBytes,
    'aspect_ratio': aspectRatio,
    'mime_type': mimeType,
    'supports_transparency': supportsTransparency,
    if (hasTransparency != null) 'has_transparency': hasTransparency,
    if (exifOrientation != null) 'exif_orientation': exifOrientation,
    if (frameCount != null) 'frame_count': frameCount,
    'is_animated': isAnimated,
    if (createdAt != null) 'created_at': createdAt!.toUtc().toIso8601String(),
    if (modifiedAt != null)
      'modified_at': modifiedAt!.toUtc().toIso8601String(),
  };

  factory ImageMetadataModel.fromJson(Map<String, dynamic> json) {
    final width = (json['width'] as num?)?.toInt() ?? 0;
    final height = (json['height'] as num?)?.toInt() ?? 0;
    return ImageMetadataModel(
      width: width,
      height: height,
      fileSizeBytes: (json['file_size_bytes'] as num?)?.toInt() ?? 0,
      aspectRatio:
          (json['aspect_ratio'] as num?)?.toDouble() ??
          (height > 0 ? width / height : 0.0),
      mimeType: json['mime_type'] as String? ?? 'application/octet-stream',
      supportsTransparency: json['supports_transparency'] as bool? ?? false,
      hasTransparency: json['has_transparency'] as bool?,
      exifOrientation: (json['exif_orientation'] as num?)?.toInt(),
      frameCount: (json['frame_count'] as num?)?.toInt(),
      isAnimated: json['is_animated'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      modifiedAt: DateTime.tryParse(json['modified_at'] as String? ?? ''),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ImageMetadataModel &&
            other.width == width &&
            other.height == height &&
            other.fileSizeBytes == fileSizeBytes &&
            other.aspectRatio == aspectRatio &&
            other.mimeType == mimeType &&
            other.supportsTransparency == supportsTransparency &&
            other.hasTransparency == hasTransparency &&
            other.exifOrientation == exifOrientation &&
            other.frameCount == frameCount &&
            other.isAnimated == isAnimated &&
            other.createdAt == createdAt &&
            other.modifiedAt == modifiedAt);
  }

  @override
  int get hashCode => Object.hash(
    width,
    height,
    fileSizeBytes,
    aspectRatio,
    mimeType,
    supportsTransparency,
    hasTransparency,
    exifOrientation,
    frameCount,
    isAnimated,
    createdAt,
    modifiedAt,
  );
}
