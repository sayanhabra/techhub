import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';

/// Registry marker associating catalog slug `pdf-split` with the offline
/// Phase 10.5 Split PDF workspace.
class SplitPdfExecutor implements BaseToolExecutor {
  const SplitPdfExecutor();

  static const String toolSlug = 'pdf-split';

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.local;
}
