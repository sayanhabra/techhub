import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';

/// Registry marker associating catalog slug `pdf-compress` with the offline
/// Phase 10.6 Compress PDF workspace.
class CompressPdfExecutor implements BaseToolExecutor {
  const CompressPdfExecutor();

  static const String toolSlug = 'pdf-compress';

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.local;
}
