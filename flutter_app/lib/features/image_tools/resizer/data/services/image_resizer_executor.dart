import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';

/// Registry marker associating catalog slug `image-resizer` with the offline
/// Phase 11.3 Image Resizer workspace.
class ImageResizerExecutor implements BaseToolExecutor {
  const ImageResizerExecutor();

  static const String toolSlug = 'image-resizer';

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.local;
}
