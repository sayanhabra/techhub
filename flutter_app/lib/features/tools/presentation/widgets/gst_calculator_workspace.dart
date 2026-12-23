import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/tools/domain/tool_input.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tool_execution_controllers.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Interactive UI for the offline `gst-calculator` tool.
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

  static const List<double> _presetRates = [0, 5, 12, 18, 28];

  @override
  void dispose() {
    _amountController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amountController.text.trim()) ?? -1;
    final rate = double.tryParse(_rateController.text.trim()) ?? -1;
    await ref
        .read(gstCalculatorControllerProvider.notifier)
        .calculate(
          amount: amount,
          ratePercent: rate,
          mode: _mode,
          toolName: widget.toolName,
        );
  }

  void _reset() {
    _amountController.clear();
    _rateController.text = '18';
    setState(() => _mode = GstCalculationMode.exclusive);
    ref.read(gstCalculatorControllerProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final runState = ref.watch(gstCalculatorControllerProvider);
    final output = runState.output;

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
              SegmentedButton<GstCalculationMode>(
                segments: [
                  ButtonSegment(
                    value: GstCalculationMode.exclusive,
                    label: Text(l10n.gstExclusiveMode),
                  ),
                  ButtonSegment(
                    value: GstCalculationMode.inclusive,
                    label: Text(l10n.gstInclusiveMode),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (selection) =>
                    setState(() => _mode = selection.first),
              ),
              const SizedBox(height: AppSpacing.md),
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
              const SizedBox(height: AppSpacing.lg),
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
              children: [
                ToolMetricRow(
                  label: l10n.gstBasePriceLabel,
                  value: '₹${output.baseAmount.toStringAsFixed(2)}',
                ),
                const Divider(),
                ToolMetricRow(
                  label: l10n.gstCgstLabel,
                  value: '₹${output.cgstAmount.toStringAsFixed(2)}',
                ),
                ToolMetricRow(
                  label: l10n.gstSgstLabel,
                  value: '₹${output.sgstAmount.toStringAsFixed(2)}',
                ),
                ToolMetricRow(
                  label: l10n.gstTotalTaxLabel,
                  value: '₹${output.gstAmount.toStringAsFixed(2)}',
                ),
                const Divider(),
                ToolMetricRow(
                  label: l10n.gstTotalPriceLabel,
                  value: '₹${output.totalAmount.toStringAsFixed(2)}',
                  highlight: true,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  String _formatSummary(AppLocalizations l10n, dynamic output) {
    return '${l10n.gstBasePriceLabel}: ₹${output.baseAmount.toStringAsFixed(2)}\n'
        '${l10n.gstTotalTaxLabel} (${output.ratePercent}%): ₹${output.gstAmount.toStringAsFixed(2)}\n'
        '${l10n.gstTotalPriceLabel}: ₹${output.totalAmount.toStringAsFixed(2)}';
  }
}
