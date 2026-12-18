import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';

/// Offline GST inclusive/exclusive tax calculator mapped to `gst-calculator`.
class GstCalculatorExecutor
    implements ToolExecutor<GstCalculatorInput, GstCalculatorOutput> {
  const GstCalculatorExecutor();

  static const String toolSlug = 'gst-calculator';

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.local;

  @override
  ToolValidationCode? validate(GstCalculatorInput input) {
    if (!input.amount.isFinite || input.amount <= 0 || input.amount > 1e12) {
      return ToolValidationCode.invalidAmount;
    }
    if (!input.ratePercent.isFinite ||
        input.ratePercent < 0 ||
        input.ratePercent > 100) {
      return ToolValidationCode.invalidTaxRate;
    }
    return null;
  }

  @override
  Future<ToolExecutionResult<GstCalculatorOutput>> execute(
    GstCalculatorInput input,
  ) async {
    final sw = Stopwatch()..start();
    final validationError = validate(input);
    if (validationError != null) {
      return ToolExecutionFailure(code: validationError);
    }

    final double baseAmount;
    final double gstAmount;
    final double totalAmount;

    if (input.mode == GstCalculationMode.exclusive) {
      baseAmount = _round2(input.amount);
      gstAmount = _round2(input.amount * (input.ratePercent / 100));
      totalAmount = _round2(baseAmount + gstAmount);
    } else {
      totalAmount = _round2(input.amount);
      baseAmount = _round2(input.amount / (1 + (input.ratePercent / 100)));
      gstAmount = _round2(totalAmount - baseAmount);
    }

    final cgst = _round2(gstAmount / 2);
    final sgst = _round2(gstAmount - cgst);
    sw.stop();

    return ToolExecutionSuccess(
      output: GstCalculatorOutput(
        baseAmount: baseAmount,
        gstAmount: gstAmount,
        cgstAmount: cgst,
        sgstAmount: sgst,
        totalAmount: totalAmount,
        ratePercent: input.ratePercent,
        mode: input.mode,
      ),
      summary:
          'GST ${input.ratePercent.toStringAsFixed(input.ratePercent.truncateToDouble() == input.ratePercent ? 0 : 2)}% • ₹${totalAmount.toStringAsFixed(2)}',
      executedAt: DateTime.now().toUtc(),
      durationMs: sw.elapsedMilliseconds,
    );
  }

  static double _round2(double value) => (value * 100).roundToDouble() / 100;
}
