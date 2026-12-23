import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';

/// Registry marker associating catalog slug `pdf-merge` with the offline
/// Phase 10.4 Merge PDF workspace.
class MergePdfExecutor implements BaseToolExecutor {
  const MergePdfExecutor();

  static const String toolSlug = 'pdf-merge';

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.local;
}
