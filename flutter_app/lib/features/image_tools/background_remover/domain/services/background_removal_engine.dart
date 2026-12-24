import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/image_tools/background_remover/domain/models/background_removal_model_metadata.dart';
import 'package:techhub_app/features/image_tools/domain/repositories/image_tools_repository.dart';

/// Raw grayscale alpha mask (`0` = background, `255` = foreground) returned by
/// an on-device segmentation engine.
@immutable
class SegmentationMaskResult {
  const SegmentationMaskResult({
    required this.alphaBytes,
    required this.width,
    required this.height,
  });

  final Uint8List alphaBytes;
  final int width;
  final int height;

  bool get isValid => width > 0 && height > 0 && alphaBytes.length == width * height;
}

/// Availability check result reported by a [BackgroundRemovalEngine].
@immutable
class EngineAvailability {
  const EngineAvailability({
    required this.isAvailable,
    this.reason,
  });

  final bool isAvailable;
  final String? reason;
}

/// Pluggable contract for real on-device AI subject segmentation engines.
///
/// Implementations must execute completely locally without uploading user
/// images to external servers.
abstract interface class BackgroundRemovalEngine {
  BackgroundRemovalModelMetadata get metadata;

  Future<EngineAvailability> checkAvailability();

  Future<void> initialize();

  Future<SegmentationMaskResult> segmentSubject({
    required Uint8List orientedImageBytes,
    required ImageCancellationToken token,
  });

  void cancelActiveInference();

  Future<void> dispose();
}

/// Honest default engine used until a verified, commercially licensed
/// on-device segmentation model and runtime dependency are bundled.
///
/// Never fakes segmentation output and never uploads images anywhere.
class UnavailableBackgroundRemovalEngine implements BackgroundRemovalEngine {
  const UnavailableBackgroundRemovalEngine({
    this.reason =
        'No verified on-device segmentation model is bundled in this build yet. '
        'TechHub+ refuses to upload personal photos to third-party servers or '
        'display simulated background removal results.',
  });

  final String reason;

  @override
  BackgroundRemovalModelMetadata get metadata =>
      BackgroundRemovalModelMetadata.unbundled;

  @override
  Future<EngineAvailability> checkAvailability() async {
    return EngineAvailability(isAvailable: false, reason: reason);
  }

  @override
  Future<void> initialize() async {
    throw UnsupportedError(reason);
  }

  @override
  Future<SegmentationMaskResult> segmentSubject({
    required Uint8List orientedImageBytes,
    required ImageCancellationToken token,
  }) async {
    throw UnsupportedError(reason);
  }

  @override
  void cancelActiveInference() {}

  @override
  Future<void> dispose() async {}
}
