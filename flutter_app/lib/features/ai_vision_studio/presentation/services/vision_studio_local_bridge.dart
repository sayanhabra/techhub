/// Reuses existing on-device `image_tools` implementations (0 AI credits)
/// instead of duplicating background removal or deterministic enhancement logic.
abstract final class VisionStudioLocalBridge {
  static const String backgroundRemoverSlug = 'background-remover';
  static const String imageEditorSlug = 'image-editor';
  static const bool generativeProviderConfigured = false;

  /// Clearly documents that local adjustments are deterministic, not AI upscaling.
  static const String localEnhancerDisclaimer =
      'Local adjustments (brightness, contrast, color, sharpness) run on-device '
      'with zero AI credits and do not use generative AI.';
}
