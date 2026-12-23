import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';

/// Registry marker associating the catalog slug `image-to-pdf` with the
/// offline Phase 10.2 Images to PDF workspace.
class ImagesToPdfExecutor implements BaseToolExecutor {
  const ImagesToPdfExecutor();

  static const String toolSlug = 'image-to-pdf';

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.local;
}
