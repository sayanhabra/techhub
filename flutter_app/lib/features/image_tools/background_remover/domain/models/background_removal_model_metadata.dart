import 'package:flutter/foundation.dart';

/// Metadata describing an on-device background segmentation model.
@immutable
class BackgroundRemovalModelMetadata {
  const BackgroundRemovalModelMetadata({
    required this.modelId,
    required this.displayName,
    required this.version,
    required this.licenseName,
    required this.isCommercialUseAllowed,
    required this.sourceDescription,
    required this.requiresInitialDownload,
    required this.isFullyOfflineAfterSetup,
    required this.supportedPlatforms,
    this.approximateSizeLabel,
    this.requiredInputWidth,
    this.requiredInputHeight,
  });

  final String modelId;
  final String displayName;
  final String version;
  final String licenseName;
  final bool isCommercialUseAllowed;
  final String sourceDescription;
  final bool requiresInitialDownload;
  final bool isFullyOfflineAfterSetup;
  final String supportedPlatforms;
  final String? approximateSizeLabel;
  final int? requiredInputWidth;
  final int? requiredInputHeight;

  /// Honest placeholder metadata used when no verified model binary is bundled.
  static const BackgroundRemovalModelMetadata unbundled =
      BackgroundRemovalModelMetadata(
        modelId: 'none',
        displayName: 'No on-device segmentation model bundled',
        version: 'unavailable',
        licenseName: 'N/A',
        isCommercialUseAllowed: false,
        sourceDescription:
            'No verified commercial-safe model binary or ML runtime plugin is currently installed in this build.',
        requiresInitialDownload: false,
        isFullyOfflineAfterSetup: true,
        supportedPlatforms: 'None enabled in this build',
      );
}
