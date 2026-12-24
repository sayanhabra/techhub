import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';

/// Registry entry binding the `qr-scanner` catalog slug to [QrScannerScreen].
///
/// The scanner screen checks real plugin availability honestly and performs
/// smart result parsing, history recording, and explicit external actions.
class QrScannerExecutor implements ToolExecutor<ToolInput, ToolOutput> {
  const QrScannerExecutor();

  static const String toolSlug = 'qr-scanner';

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.local;

  @override
  ToolValidationCode? validate(ToolInput input) => null;

  @override
  Future<ToolExecutionResult<ToolOutput>> execute(ToolInput input) async {
    return const ToolExecutionFailure(
      code: ToolValidationCode.unsupportedTool,
      detail: 'Use QrScannerScreen for interactive QR scanning.',
    );
  }
}
