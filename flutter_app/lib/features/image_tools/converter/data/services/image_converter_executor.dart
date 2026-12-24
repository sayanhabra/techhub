import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';

/// Registry marker associating catalog slug `image-converter` with the offline
/// Phase 11.4 Image Converter workspace.
class ImageConverterExecutor implements BaseToolExecutor {
  const ImageConverterExecutor();

  static const String toolSlug = 'image-converter';

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.local;
}
