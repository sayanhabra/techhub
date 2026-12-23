import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';

/// Offline NPCI UPI payment QR payload builder mapped to `upi-qr-generator`.
class UpiQrExecutor implements ToolExecutor<UpiQrInput, QrPayloadOutput> {
  const UpiQrExecutor();

  static const String toolSlug = 'upi-qr-generator';
  static final RegExp _upiPattern = RegExp(
    r'^[a-zA-Z0-9.\-_]{2,256}@[a-zA-Z0-9]{2,64}$',
  );
  static final RegExp _refPattern = RegExp(r'^[a-zA-Z0-9._\-]{1,35}$');

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.local;

  @override
  ToolValidationCode? validate(UpiQrInput input) {
    final upiId = input.payeeUpiId.trim();
    if (upiId.isEmpty || !_upiPattern.hasMatch(upiId)) {
      return ToolValidationCode.invalidUpiId;
    }

    final payeeName = input.payeeName.trim();
    if (payeeName.isEmpty || payeeName.length > 100) {
      return ToolValidationCode.invalidPayeeName;
    }

    final amount = input.amount;
    if (amount != null &&
        (!amount.isFinite || amount <= 0 || amount > 1000000)) {
      return ToolValidationCode.invalidAmount;
    }

    final note = input.note?.trim();
    if (note != null && note.length > 80) {
      return ToolValidationCode.invalidTransactionNote;
    }

    final ref = input.transactionRef?.trim();
    if (ref != null && ref.isNotEmpty && !_refPattern.hasMatch(ref)) {
      return ToolValidationCode.invalidTransactionRef;
    }
    return null;
  }

  @override
  Future<ToolExecutionResult<QrPayloadOutput>> execute(UpiQrInput input) async {
    final sw = Stopwatch()..start();
    final validationError = validate(input);
    if (validationError != null) {
      return ToolExecutionFailure(code: validationError);
    }

    final upiId = input.payeeUpiId.trim();
    final payeeName = input.payeeName.trim();
    final note = input.note?.trim();
    final tr = input.transactionRef?.trim();

    final params = <String, String>{
      'pa': upiId,
      'pn': payeeName,
      'cu': 'INR',
      if (input.amount != null) 'am': input.amount!.toStringAsFixed(2),
      if (note != null && note.isNotEmpty) 'tn': note,
      if (tr != null && tr.isNotEmpty) 'tr': tr,
    };

    final uri = Uri(scheme: 'upi', host: 'pay', queryParameters: params);
    sw.stop();

    final amountPart = input.amount != null
        ? ' • ₹${input.amount!.toStringAsFixed(2)}'
        : '';
    return ToolExecutionSuccess(
      output: QrPayloadOutput(
        payload: uri.toString(),
        title: payeeName,
        subtitle: '$upiId$amountPart',
        transactionRef: (tr != null && tr.isNotEmpty) ? tr : null,
      ),
      summary: 'UPI QR generated',
      executedAt: DateTime.now().toUtc(),
      durationMs: sw.elapsedMilliseconds,
    );
  }
}
