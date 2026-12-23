import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tool_execution_controllers.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Interactive UI for the offline `upi-qr-generator` tool.
class UpiQrWorkspace extends ConsumerStatefulWidget {
  const UpiQrWorkspace({super.key, required this.toolName});

  final String toolName;

  @override
  ConsumerState<UpiQrWorkspace> createState() => _UpiQrWorkspaceState();
}

class _UpiQrWorkspaceState extends ConsumerState<UpiQrWorkspace> {
  final TextEditingController _upiController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _upiController.dispose();
    _nameController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amountText = _amountController.text.trim();
    final double? parsedAmount = amountText.isEmpty
        ? null
        : (double.tryParse(amountText) ?? -1);

    await ref
        .read(upiQrControllerProvider.notifier)
        .generate(
          payeeUpiId: _upiController.text,
          payeeName: _nameController.text,
          amount: parsedAmount,
          note: _noteController.text,
          toolName: widget.toolName,
        );
  }

  void _reset() {
    _upiController.clear();
    _nameController.clear();
    _amountController.clear();
    _noteController.clear();
    ref.read(upiQrControllerProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final runState = ref.watch(upiQrControllerProvider);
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
              TechHubTextField(
                controller: _upiController,
                label: l10n.upiIdLabel,
                hintText: l10n.upiIdHint,
                prefixIcon: Icons.alternate_email_rounded,
                prefixSvgIcon: AppIcons.email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              TechHubTextField(
                controller: _nameController,
                label: l10n.upiPayeeNameLabel,
                hintText: l10n.upiPayeeNameHint,
                prefixIcon: Icons.person_outline_rounded,
                prefixSvgIcon: AppIcons.user,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              TechHubTextField(
                controller: _amountController,
                label: l10n.upiOptionalAmountLabel,
                hintText: '500',
                prefixIcon: Icons.currency_rupee_rounded,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              TechHubTextField(
                controller: _noteController,
                label: l10n.upiOptionalNoteLabel,
                prefixIcon: Icons.note_outlined,
                prefixSvgIcon: AppIcons.digitalNotes,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: AppSpacing.lg),
              ToolActionButtons(
                primaryLabel: l10n.generateQrAction,
                primaryIcon: Icons.qr_code_2_rounded,
                primarySvgIcon: AppIcons.upiQr,
                isLoading: runState.isRunning,
                onPrimaryPressed: runState.isRunning ? null : _submit,
                onResetPressed: _reset,
              ),
            ],
          ),
        ),
        if (output != null) ...[
          const SizedBox(height: AppSpacing.md),
          QrCodeResultCard(
            payload: output.payload,
            title: output.title,
            subtitle: output.subtitle,
            payloadLabel: l10n.upiUriLabel,
          ),
        ],
      ],
    );
  }
}
