import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';

/// Registry marker associating catalog slug `image-crop` with the offline
/// Phase 11.5 Image Crop & Rotate workspace.
class ImageCropExecutor implements BaseToolExecutor {
  const ImageCropExecutor();

  static const String toolSlug = 'image-crop';

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.local;
}
