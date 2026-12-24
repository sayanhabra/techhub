import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';

/// Registry marker associating catalog slug `background-remover` with the
/// Phase 11.6 Background Remover workspace (honestly reports unavailable when
/// no verified segmentation model is bundled).
class BackgroundRemoverExecutor implements BaseToolExecutor {
  const BackgroundRemoverExecutor();

  static const String toolSlug = 'background-remover';

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.local;
}
