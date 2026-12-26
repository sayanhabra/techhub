import 'package:techhub_app/features/ai_vision_studio/domain/models/vision_catalog_state.dart';

/// Client-side upload pre-check helper mirroring server security rules.
///
/// Server-side MIME, dimension, and size validation remain authoritative.
class VisionStudioService {
  const VisionStudioService();

  bool isSupportedMimeType(
    String mimeType, {
    VisionUploadConstraints constraints = const VisionUploadConstraints(),
  }) {
    return constraints.allowedMimeTypes.contains(mimeType.trim().toLowerCase());
  }

  bool isWithinSizeLimit(
    int byteLength, {
    VisionUploadConstraints constraints = const VisionUploadConstraints(),
  }) {
    return byteLength > 0 && byteLength <= constraints.maxUploadBytes;
  }
}
