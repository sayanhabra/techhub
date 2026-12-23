import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/domain/tool_executor.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';

/// Fixed-point Indian GST tax calculator mapped to `gst-calculator`.
///
/// Uses scaled [BigInt] decimal arithmetic (`10^-8` internal scale) to avoid
/// binary floating-point rounding drift for inclusive, exclusive, and reverse
/// GST calculations across CGST+SGST and IGST supply modes.
class GstCalculatorExecutor
    implements ToolExecutor<GstCalculatorInput, GstCalculatorOutput> {
  const GstCalculatorExecutor();

  static const String toolSlug = 'gst-calculator';
  static final BigInt _internalScale = BigInt.from(100000000); // 10^8
  static final BigInt _hundred = BigInt.from(100);

  @override
  String get slug => toolSlug;

  @override
  ToolCapabilityKind get capabilityKind => ToolCapabilityKind.local;

  @override
  ToolValidationCode? validate(GstCalculatorInput input) {
    final amountScaled = _resolveAmountScaled(input);
    final maxAmountScaled = BigInt.from(1000000000000) * _internalScale;
    if (amountScaled == null ||
        amountScaled <= BigInt.zero ||
        amountScaled > maxAmountScaled) {
      return ToolValidationCode.invalidAmount;
    }

    final rateScaled = _resolveRateScaled(input);
    final maxRateScaled = BigInt.from(100) * _internalScale;
    if (rateScaled == null ||
        rateScaled < BigInt.zero ||
        rateScaled > maxRateScaled) {
      return ToolValidationCode.invalidTaxRate;
    }

    if (input.decimalPlaces < 0 || input.decimalPlaces > 4) {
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

    final amountScaled = _resolveAmountScaled(input)!;
    final rateScaled = _resolveRateScaled(input)!;
    final decimals = input.decimalPlaces;

    final BigInt rawBase;
    final BigInt rawGst;
    final BigInt rawTotal;

    if (input.mode == GstCalculationMode.exclusive) {
      rawBase = amountScaled;
      // GST = amount * rate / 100
      rawGst = (amountScaled * rateScaled) ~/ (_hundred * _internalScale);
      rawTotal = rawBase + rawGst;
    } else {
      // Inclusive and Reverse GST extract taxable value from final total:
      // Taxable = Total / (1 + rate / 100) = Total * 100*scale / (100*scale + rateScaled)
      rawTotal = amountScaled;
      final denom = (_hundred * _internalScale) + rateScaled;
      rawBase = _divRoundHalfUp(
        amountScaled * _hundred * _internalScale,
        denom,
      );
      rawGst = rawTotal - rawBase;
    }

    final precision = input.roundingMode == GstRoundingMode.nearestRupee
        ? decimals
        : decimals;

    final roundedBase = _roundScaled(rawBase, precision, input.roundingMode);
    final roundedGst = _roundScaled(rawGst, precision, input.roundingMode);

    final BigInt unroundedFinal = input.mode == GstCalculationMode.exclusive
        ? roundedBase + roundedGst
        : _roundScaled(rawTotal, precision, input.roundingMode);

    final BigInt roundedTotal;
    final BigInt roundingDiffScaled;
    if (input.roundingMode == GstRoundingMode.nearestRupee) {
      roundedTotal = _roundScaled(rawTotal, 0, GstRoundingMode.halfUp);
      roundingDiffScaled = roundedTotal - unroundedFinal;
    } else {
      roundedTotal = unroundedFinal;
      roundingDiffScaled = BigInt.zero;
    }

    // Reconcile GST when inclusive rounding leaves 1-unit boundary difference.
    final effectiveGst = input.mode == GstCalculationMode.exclusive
        ? roundedGst
        : _roundScaled(rawTotal - roundedBase, precision, input.roundingMode);

    final BigInt cgstScaled;
    final BigInt sgstScaled;
    final BigInt igstScaled;
    if (input.supplyType == GstSupplyType.interState) {
      cgstScaled = BigInt.zero;
      sgstScaled = BigInt.zero;
      igstScaled = effectiveGst;
    } else {
      cgstScaled = _roundScaled(
        effectiveGst ~/ BigInt.two,
        precision,
        input.roundingMode,
      );
      sgstScaled = effectiveGst - cgstScaled;
      igstScaled = BigInt.zero;
    }

    final originalVal = _toDouble(amountScaled);
    final baseVal = _toDouble(roundedBase);
    final gstVal = _toDouble(effectiveGst);
    final cgstVal = _toDouble(cgstScaled);
    final sgstVal = _toDouble(sgstScaled);
    final igstVal = _toDouble(igstScaled);
    final totalVal = _toDouble(roundedTotal);
    final rateVal = _toDouble(rateScaled);
    final roundingDiffVal = _toDouble(roundingDiffScaled);

    final rateDisplay = rateVal.toStringAsFixed(
      rateVal.truncateToDouble() == rateVal ? 0 : 2,
    );
    final formula = switch (input.mode) {
      GstCalculationMode.exclusive =>
        'GST = ${baseVal.toStringAsFixed(decimals)} × $rateDisplay% = ${gstVal.toStringAsFixed(decimals)}; '
            'Total = ${baseVal.toStringAsFixed(decimals)} + ${gstVal.toStringAsFixed(decimals)}',
      GstCalculationMode.inclusive || GstCalculationMode.reverse =>
        'Taxable = ${originalVal.toStringAsFixed(decimals)} ÷ (1 + $rateDisplay/100) = ${baseVal.toStringAsFixed(decimals)}; '
            'GST = ${originalVal.toStringAsFixed(decimals)} - ${baseVal.toStringAsFixed(decimals)}',
    };

    sw.stop();

    return ToolExecutionSuccess(
      output: GstCalculatorOutput(
        baseAmount: baseVal,
        gstAmount: gstVal,
        cgstAmount: cgstVal,
        sgstAmount: sgstVal,
        igstAmount: igstVal,
        totalAmount: totalVal,
        ratePercent: rateVal,
        mode: input.mode,
        originalAmount: originalVal,
        supplyType: input.supplyType,
        roundingMode: input.roundingMode,
        decimalPlaces: decimals,
        roundingDifference: roundingDiffVal,
        formulaSteps: formula,
      ),
      summary: 'GST $rateDisplay% • ₹${totalVal.toStringAsFixed(decimals)}',
      executedAt: DateTime.now().toUtc(),
      durationMs: sw.elapsedMilliseconds,
    );
  }

  static BigInt? _resolveAmountScaled(GstCalculatorInput input) {
    final text = input.amountText?.trim();
    if (text != null && text.isNotEmpty) {
      return parseScaledDecimal(text);
    }
    if (!input.amount.isFinite) return null;
    return parseScaledDecimal(input.amount.toString());
  }

  static BigInt? _resolveRateScaled(GstCalculatorInput input) {
    final text = input.rateText?.trim();
    if (text != null && text.isNotEmpty) {
      return parseScaledDecimal(text);
    }
    if (!input.ratePercent.isFinite) return null;
    return parseScaledDecimal(input.ratePercent.toString());
  }

  /// Parses decimal numeric strings into fixed-point [BigInt] at `10^8` scale.
  static BigInt? parseScaledDecimal(String raw) {
    final clean = raw.trim().replaceAll(',', '');
    if (clean.isEmpty) return null;
    final match = RegExp(r'^([+-])?(\d*)(?:\.(\d*))?$').firstMatch(clean);
    if (match == null) return null;
    final sign = match.group(1);
    if (sign == '-') return BigInt.from(-1);
    final intPartStr = match.group(2) ?? '';
    final fracPartStr = match.group(3) ?? '';
    if (intPartStr.isEmpty && fracPartStr.isEmpty) return null;

    final intPart = intPartStr.isEmpty ? BigInt.zero : BigInt.parse(intPartStr);
    final paddedFrac = fracPartStr.padRight(8, '0').substring(0, 8);
    final fracPart = BigInt.parse(paddedFrac);
    return (intPart * _internalScale) + fracPart;
  }

  static BigInt _divRoundHalfUp(BigInt numerator, BigInt denominator) {
    final quotient = numerator ~/ denominator;
    final remainder = numerator % denominator;
    if ((remainder * BigInt.two) >= denominator) {
      return quotient + BigInt.one;
    }
    return quotient;
  }

  static BigInt _roundScaled(BigInt value, int decimals, GstRoundingMode mode) {
    final shiftExponent = 8 - decimals;
    if (shiftExponent <= 0) return value;
    final factor = BigInt.from(10).pow(shiftExponent);
    final quotient = value ~/ factor;
    final remainder = value % factor;

    final roundedQuotient = switch (mode) {
      GstRoundingMode.halfUp || GstRoundingMode.nearestRupee =>
        (remainder * BigInt.two) >= factor ? quotient + BigInt.one : quotient,
      GstRoundingMode.ceil =>
        remainder > BigInt.zero ? quotient + BigInt.one : quotient,
      GstRoundingMode.floor => quotient,
    };
    return roundedQuotient * factor;
  }

  static double _toDouble(BigInt scaled) {
    return scaled / _internalScale;
  }
}
