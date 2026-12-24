import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';

/// Registry marker associating catalog slug `passport-photo` with the offline
/// Phase 11.8 Passport Size Photo Maker workspace.
class PassportPhotoExecutor implements BaseToolExecutor {
  const PassportPhotoExecutor();

  static const String toolSlug = 'passport-photo';

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.local;
}
