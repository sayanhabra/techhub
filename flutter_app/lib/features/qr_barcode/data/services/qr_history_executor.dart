import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';

/// Registry entry binding the `qr-history` slug to [QrBarcodeHistoryScreen].
class QrHistoryExecutor implements ToolExecutor<ToolInput, ToolOutput> {
  const QrHistoryExecutor();

  static const String toolSlug = 'qr-history';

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
      detail: 'Use QrBarcodeHistoryScreen to browse QR & barcode history.',
    );
  }
}
