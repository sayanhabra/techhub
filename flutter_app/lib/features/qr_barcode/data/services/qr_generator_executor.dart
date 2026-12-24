import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';

/// Registry marker associating catalog slug `qr-generator` with the unified
/// Phase 12.2 Advanced QR Generator workspace.
class QrGeneratorExecutor implements BaseToolExecutor {
  const QrGeneratorExecutor();

  static const String toolSlug = 'qr-generator';

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.local;
}
