import 'package:flutter/widgets.dart';

/// Upload limits mirrored from `GET /api/v1/ai/vision/features`.
@immutable
class VisionUploadConstraints {
  const VisionUploadConstraints({
    this.allowedMimeTypes = const ['image/jpeg', 'image/png', 'image/webp'],
    this.maxUploadBytes = 10 * 1024 * 1024,
    this.maxImageDimension = 4096,
    this.stripMetadataOnUpload = true,
  });

  final List<String> allowedMimeTypes;
  final int maxUploadBytes;
  final int maxImageDimension;
  final bool stripMetadataOnUpload;

  factory VisionUploadConstraints.fromJson(Map<String, dynamic> json) {
    final mimes = json['allowed_mime_types'];
    return VisionUploadConstraints(
      allowedMimeTypes: mimes is List
          ? mimes.whereType<String>().toList(growable: false)
          : const ['image/jpeg', 'image/png', 'image/webp'],
      maxUploadBytes: json['max_upload_bytes'] as int? ?? 10 * 1024 * 1024,
      maxImageDimension: json['max_image_dimension'] as int? ?? 4096,
      stripMetadataOnUpload:
          json['strip_metadata_on_upload'] as bool? ?? true,
    );
  }
}

/// Server-reported catalog metadata (never dictates providers to Flutter).
@immutable
class VisionRemoteCatalog {
  const VisionRemoteCatalog({
    required this.uploadConstraints,
    required this.creditsByToolId,
    required this.enabledToolIds,
  });

  final VisionUploadConstraints uploadConstraints;
  final Map<String, int> creditsByToolId;
  final Set<String> enabledToolIds;
}
