import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/tools/domain/tool_execution_result.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tool_execution_controllers.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Interactive UI for the offline `gst-calculator` tool with Exclusive, Inclusive,
/// Reverse GST modes, CGST+SGST vs IGST supply types, fixed-point precision,
/// rounding modes, calculation breakdown, and recent session history.
class GstCalculatorWorkspace extends ConsumerStatefulWidget {
  const GstCalculatorWorkspace({super.key, required this.toolName});

  final String toolName;

  @override
  ConsumerState<GstCalculatorWorkspace> createState() =>
      _GstCalculatorWorkspaceState();
}

class _GstCalculatorWorkspaceState
    extends ConsumerState<GstCalculatorWorkspace> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _rateController = TextEditingController(
    text: '18',
  );
  GstCalculationMode _mode = GstCalculationMode.exclusive;
  GstSupplyType _supplyType = GstSupplyType.intraState;
  GstRoundingMode _roundingMode = GstRoundingMode.halfUp;
  int _decimalPlaces = 2;

  static const List<double> _presetRates = [0, 5, 12, 18, 28];

  @override
  void dispose() {
    _amountController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amountText = _amountController.text.trim();
    final rateText = _rateController.text.trim();
    final amount = double.tryParse(amountText.replaceAll(',', '')) ?? -1;
    final rate = double.tryParse(rateText.replaceAll(',', '')) ?? -1;

    await ref
        .read(gstCalculatorControllerProvider.notifier)
        .calculate(
          amount: amount,
          ratePercent: rate,
          amountText: amountText,
          rateText: rateText,
          mode: _mode,
          supplyType: _supplyType,
          roundingMode: _roundingMode,
          decimalPlaces: _decimalPlaces,
          toolName: widget.toolName,
        );
  }

  void _reset() {
    _amountController.clear();
    _rateController.text = '18';
    setState(() {
      _mode = GstCalculationMode.exclusive;
      _supplyType = GstSupplyType.intraState;
      _roundingMode = GstRoundingMode.halfUp;
      _decimalPlaces = 2;
    });
    ref.read(gstCalculatorControllerProvider.notifier).reset();
  }

  String _fmt(double value, int decimals) =>
      '₹${value.toStringAsFixed(decimals)}';

  String _rateDisplay(double rate) =>
      rate.truncateToDouble() == rate ? '${rate.toInt()}%' : '$rate%';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final runState = ref.watch(gstCalculatorControllerProvider);
    final output = runState.output;
    final history = ref.watch(gstSessionHistoryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (runState.errorCode != null) ...[
          ToolInlineError(
            message: ToolValidationMessageMapper.resolve(
              runState.errorCode!,
              l10n,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.toolBasicOptionsTitle,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  ChoiceChip(
                    label: Text(l10n.gstExclusiveMode),
                    selected: _mode == GstCalculationMode.exclusive,
                    onSelected: (_) =>
                        setState(() => _mode = GstCalculationMode.exclusive),
                  ),
                  ChoiceChip(
                    label: Text(l10n.gstInclusiveMode),
                    selected: _mode == GstCalculationMode.inclusive,
                    onSelected: (_) =>
                        setState(() => _mode = GstCalculationMode.inclusive),
                  ),
                  ChoiceChip(
                    label: Text(l10n.gstReverseMode),
                    selected: _mode == GstCalculationMode.reverse,
                    onSelected: (_) =>
                        setState(() => _mode = GstCalculationMode.reverse),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              // TextField #0: Amount
              TechHubTextField(
                controller: _amountController,
                label: l10n.gstAmountLabel,
                hintText: '1000',
                prefixIcon: Icons.currency_rupee_rounded,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              // TextField #1: Rate %
              TechHubTextField(
                controller: _rateController,
                label: l10n.gstRateLabel,
                hintText: '18',
                prefixIcon: Icons.percent_rounded,
                prefixSvgIcon: AppIcons.percentageCalculator,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final rate in _presetRates)
                    ChoiceChip(
                      label: Text('${rate.toInt()}%'),
                      selected:
                          double.tryParse(_rateController.text.trim()) == rate,
                      onSelected: (_) {
                        setState(() {
                          _rateController.text = rate.toInt().toString();
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.gstSupplyTypeLabel,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  ChoiceChip(
                    label: Text(l10n.gstIntraStateLabel),
                    selected: _supplyType == GstSupplyType.intraState,
                    onSelected: (_) =>
                        setState(() => _supplyType = GstSupplyType.intraState),
                  ),
                  ChoiceChip(
                    label: Text(l10n.gstInterStateLabel),
                    selected: _supplyType == GstSupplyType.interState,
                    onSelected: (_) =>
                        setState(() => _supplyType = GstSupplyType.interState),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
                title: Text(
                  l10n.toolAdvancedOptionsTitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l10n.gstPrecisionLabel,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: [
                      for (final decimals in const [0, 2, 4])
                        ChoiceChip(
                          label: Text('$decimals'),
                          selected: _decimalPlaces == decimals,
                          onSelected: (_) =>
                              setState(() => _decimalPlaces = decimals),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l10n.gstRoundingModeLabel,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      ChoiceChip(
                        label: Text(l10n.gstRoundingHalfUp),
                        selected: _roundingMode == GstRoundingMode.halfUp,
                        onSelected: (_) => setState(
                          () => _roundingMode = GstRoundingMode.halfUp,
                        ),
                      ),
                      ChoiceChip(
                        label: Text(l10n.gstRoundingCeil),
                        selected: _roundingMode == GstRoundingMode.ceil,
                        onSelected: (_) => setState(
                          () => _roundingMode = GstRoundingMode.ceil,
                        ),
                      ),
                      ChoiceChip(
                        label: Text(l10n.gstRoundingFloor),
                        selected: _roundingMode == GstRoundingMode.floor,
                        onSelected: (_) => setState(
                          () => _roundingMode = GstRoundingMode.floor,
                        ),
                      ),
                      ChoiceChip(
                        label: Text(l10n.gstRoundingNearestRupee),
                        selected: _roundingMode == GstRoundingMode.nearestRupee,
                        onSelected: (_) => setState(
                          () => _roundingMode = GstRoundingMode.nearestRupee,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ToolActionButtons(
                primaryLabel: l10n.calculateAction,
                primaryIcon: Icons.calculate_outlined,
                primarySvgIcon: AppIcons.gstCalculator,
                isLoading: runState.isRunning,
                onPrimaryPressed: runState.isRunning ? null : _submit,
                onResetPressed: _reset,
              ),
            ],
          ),
        ),
        if (output != null) ...[
          const SizedBox(height: AppSpacing.md),
          ToolResultCard(
            onCopy: () => copyToolResult(context, _formatSummary(l10n, output)),
            onShare: () => SharePlus.instance.share(
              ShareParams(text: _formatSummary(l10n, output)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (output.mode != GstCalculationMode.exclusive)
                  ToolMetricRow(
                    label: l10n.gstEnteredAmountLabel,
                    value: _fmt(output.enteredAmount, output.decimalPlaces),
                  ),
                ToolMetricRow(
                  label: l10n.gstRateLabel,
                  value: _rateDisplay(output.ratePercent),
                ),
                ToolMetricRow(
                  label: l10n.gstBasePriceLabel,
                  value: _fmt(output.baseAmount, output.decimalPlaces),
                ),
                const Divider(),
                if (output.supplyType == GstSupplyType.intraState) ...[
                  ToolMetricRow(
                    label:
                        '${l10n.gstCgstLabel} (${_rateDisplay(output.ratePercent / 2)})',
                    value: _fmt(output.cgstAmount, output.decimalPlaces),
                  ),
                  ToolMetricRow(
                    label:
                        '${l10n.gstSgstLabel} (${_rateDisplay(output.ratePercent / 2)})',
                    value: _fmt(output.sgstAmount, output.decimalPlaces),
                  ),
                  ToolMetricRow(
                    label: l10n.gstIgstLabel,
                    value: _fmt(0, output.decimalPlaces),
                  ),
                ] else ...[
                  ToolMetricRow(
                    label:
                        '${l10n.gstIgstLabel} (${_rateDisplay(output.ratePercent)})',
                    value: _fmt(output.igstAmount, output.decimalPlaces),
                  ),
                ],
                ToolMetricRow(
                  label: l10n.gstTotalTaxLabel,
                  value: _fmt(output.gstAmount, output.decimalPlaces),
                ),
                if (output.roundingDifference.abs() > 0.00001)
                  ToolMetricRow(
                    label: l10n.gstRoundingDiffLabel,
                    value:
                        '${output.roundingDifference >= 0 ? '+' : ''}${output.roundingDifference.toStringAsFixed(output.decimalPlaces)}',
                  ),
                const Divider(),
                ToolMetricRow(
                  label: l10n.gstTotalPriceLabel,
                  value: _fmt(
                    output.totalAmount,
                    output.roundingMode == GstRoundingMode.nearestRupee
                        ? 0
                        : output.decimalPlaces,
                  ),
                  highlight: true,
                ),
                if (output.formulaSteps.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${l10n.gstFormulaLabel}: ${output.formulaSteps}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        ],
        if (history.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          TechHubCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.gstHistoryTitle,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          ref.read(gstSessionHistoryProvider.notifier).clear(),
                      child: Text(l10n.clearHistoryAction),
                    ),
                  ],
                ),
                for (final item in history.take(5)) ...[
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${_rateDisplay(item.ratePercent)} • ${item.supplyType == GstSupplyType.interState ? l10n.gstIgstLabel : '${l10n.gstCgstLabel}+${l10n.gstSgstLabel}'}',
                            style: theme.textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          '${_fmt(item.baseAmount, item.decimalPlaces)} → ${_fmt(item.totalAmount, item.decimalPlaces)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  String _formatSummary(AppLocalizations l10n, GstCalculatorOutput output) {
    final d = output.decimalPlaces;
    final split = output.supplyType == GstSupplyType.interState
        ? '${l10n.gstIgstLabel}: ${_fmt(output.igstAmount, d)}'
        : '${l10n.gstCgstLabel}: ${_fmt(output.cgstAmount, d)} | ${l10n.gstSgstLabel}: ${_fmt(output.sgstAmount, d)}';
    return '${l10n.gstEnteredAmountLabel}: ${_fmt(output.enteredAmount, d)}\n'
        '${l10n.gstBasePriceLabel}: ${_fmt(output.baseAmount, d)}\n'
        '$split\n'
        '${l10n.gstTotalTaxLabel} (${_rateDisplay(output.ratePercent)}): ${_fmt(output.gstAmount, d)}\n'
        '${l10n.gstTotalPriceLabel}: ${_fmt(output.totalAmount, d)}';
  }
}
