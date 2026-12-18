import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';

/// Non-generic base contract stored inside [ToolRegistry].
abstract interface class BaseToolExecutor {
  /// Exact catalog slug from backend `ToolOut.slug`.
  String get slug;

  /// Whether execution is purely local or part of a hybrid tool.
  ToolCapabilityKind get capabilityKind;
}

/// Typed contract implemented by every on-device utility executor.
abstract interface class ToolExecutor<
  TInput extends ToolInput,
  TOutput extends ToolOutput
>
    implements BaseToolExecutor {
  /// Validates user inputs before local execution. Returns `null` when valid.
  ToolValidationCode? validate(TInput input);

  /// Executes the tool locally without requiring network or authentication.
  Future<ToolExecutionResult<TOutput>> execute(TInput input);
}
