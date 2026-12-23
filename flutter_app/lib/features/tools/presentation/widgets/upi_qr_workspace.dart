import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tool_execution_controllers.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Interactive UI for the offline `upi-qr-generator` tool supporting
/// VPA/payee/amount/note/reference validation, QR style customization, PNG save,
/// PNG share, URI copy, and honest non-payment disclaimer.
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
  final TextEditingController _refController = TextEditingController();
  QrRenderConfig _qrConfig = const QrRenderConfig();

  @override
  void dispose() {
    _upiController.dispose();
    _nameController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    _refController.dispose();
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
          transactionRef: _refController.text,
          toolName: widget.toolName,
        );
  }

  void _reset() {
    _upiController.clear();
    _nameController.clear();
    _amountController.clear();
    _noteController.clear();
    _refController.clear();
    setState(() => _qrConfig = const QrRenderConfig());
    ref.read(upiQrControllerProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final runState = ref.watch(upiQrControllerProvider);
    final output = runState.output;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TechHubCard(
          backgroundColor: colors.surfaceVariant,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              TechHubIcon(
                AppIcons.information,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  l10n.upiDisclaimerNotice,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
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
              // TextField #0: UPI ID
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
              // TextField #1: Payee Name
              TechHubTextField(
                controller: _nameController,
                label: l10n.upiPayeeNameLabel,
                hintText: l10n.upiPayeeNameHint,
                prefixIcon: Icons.person_outline_rounded,
                prefixSvgIcon: AppIcons.user,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              // TextField #2: Optional Amount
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
              // TextField #3: Optional Note
              TechHubTextField(
                controller: _noteController,
                label: l10n.upiOptionalNoteLabel,
                prefixIcon: Icons.note_outlined,
                prefixSvgIcon: AppIcons.digitalNotes,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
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
                  TechHubTextField(
                    controller: _refController,
                    label: l10n.upiRefLabel,
                    hintText: l10n.upiRefHint,
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  QrStyleOptionsPanel(
                    config: _qrConfig,
                    onChanged: (next) => setState(() => _qrConfig = next),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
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
            subtitle: output.transactionRef != null
                ? '${output.subtitle} • Ref: ${output.transactionRef}'
                : output.subtitle,
            payloadLabel: l10n.upiUriLabel,
            config: _qrConfig,
            saveFilePrefix: 'techhub_upi_qr',
          ),
        ],
      ],
    );
  }
}
