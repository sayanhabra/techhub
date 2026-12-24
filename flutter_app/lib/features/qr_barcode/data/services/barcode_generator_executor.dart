import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';

/// Registry entry binding the `barcode-generator` slug to [BarcodeGeneratorScreen].
class BarcodeGeneratorExecutor implements ToolExecutor<ToolInput, ToolOutput> {
  const BarcodeGeneratorExecutor();

  static const String toolSlug = 'barcode-generator';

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
      detail: 'Use BarcodeGeneratorScreen for interactive barcode generation.',
    );
  }
}
