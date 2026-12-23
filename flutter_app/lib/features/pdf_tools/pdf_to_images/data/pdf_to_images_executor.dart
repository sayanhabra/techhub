import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';

/// Registry marker associating catalog slug `pdf-to-image` with the offline
/// Phase 10.3 PDF to Images workspace.
class PdfToImagesExecutor implements BaseToolExecutor {
  const PdfToImagesExecutor();

  static const String toolSlug = 'pdf-to-image';

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.local;
}
