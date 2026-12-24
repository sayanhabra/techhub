import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';

/// Registry marker associating catalog slug `image-editor` with the offline
/// Phase 11.7 Image Editor workspace.
class ImageEditorExecutor implements BaseToolExecutor {
  const ImageEditorExecutor();

  static const String toolSlug = 'image-editor';

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.local;
}
