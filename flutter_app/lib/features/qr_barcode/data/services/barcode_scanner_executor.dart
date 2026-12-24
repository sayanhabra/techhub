import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';

/// Registry entry binding the `barcode-scanner` slug to the unified [QrScannerScreen].
///
/// Reuses the exact same scanner engine and camera session as `qr-scanner`
/// without creating a duplicate scanner screen.
class BarcodeScannerExecutor implements ToolExecutor<ToolInput, ToolOutput> {
  const BarcodeScannerExecutor();

  static const String toolSlug = 'barcode-scanner';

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
      detail: 'Use the unified QrScannerScreen for barcode scanning.',
    );
  }
}
