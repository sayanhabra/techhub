import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/tools/domain/tool_capability.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Maps typed [ToolValidationCode] failures into localized user-facing messages.
abstract final class ToolValidationMessageMapper {
  static String resolve(ToolValidationCode code, AppLocalizations l10n) {
    return switch (code) {
      ToolValidationCode.emptyInput => l10n.validationInvalidAmount,
      ToolValidationCode.invalidAmount => l10n.validationInvalidAmount,
      ToolValidationCode.invalidTaxRate => l10n.validationInvalidTaxRate,
      ToolValidationCode.invalidUpiId => l10n.validationInvalidUpiId,
      ToolValidationCode.invalidPayeeName => l10n.validationInvalidPayeeName,
      ToolValidationCode.invalidTransactionNote => l10n.validationInvalidNote,
      ToolValidationCode.invalidWifiSsid => l10n.validationInvalidWifiSsid,
      ToolValidationCode.missingWifiPassword =>
        l10n.validationMissingWifiPassword,
      ToolValidationCode.weakWifiPassword => l10n.validationWeakWifiPassword,
      ToolValidationCode.invalidNoteInput => l10n.validationInvalidNoteInput,
      ToolValidationCode.missingFile => l10n.validationMissingFile,
      ToolValidationCode.invalidFileType => l10n.validationInvalidFileType,
      ToolValidationCode.fileTooLarge => l10n.validationFileTooLarge,
      ToolValidationCode.invalidQuality => l10n.validationGenericExecutionError,
      ToolValidationCode.unreadableImage => l10n.validationUnreadableImage,
      ToolValidationCode.backendOnlyTool ||
      ToolValidationCode.unsupportedTool ||
      ToolValidationCode.executionFailed =>
        l10n.validationGenericExecutionError,
    };
  }
}

/// Copies [text] to clipboard and displays a localized feedback SnackBar.
Future<void> copyToolResult(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(l10n.copiedToClipboard)));
}

/// Live-region validation/execution error banner for tool workspaces.
class ToolInlineError extends StatelessWidget {
  const ToolInlineError({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final errorColor = theme.colorScheme.error;

    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: errorColor.withValues(alpha: 0.1),
          borderRadius: AppRadii.input,
          border: Border.all(color: errorColor.withValues(alpha: 0.4)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TechHubIcon(AppIcons.error, color: errorColor, size: 20),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(color: errorColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Primary execute + secondary reset action bar shared across tool workspaces.
class ToolActionButtons extends StatelessWidget {
  const ToolActionButtons({
    super.key,
    required this.primaryLabel,
    required this.onPrimaryPressed,
    required this.onResetPressed,
    this.primaryIcon,
    this.primarySvgIcon,
    this.resetSvgIcon = AppIcons.refresh,
    this.isLoading = false,
  });

  final String primaryLabel;
  final VoidCallback? onPrimaryPressed;
  final VoidCallback? onResetPressed;
  final IconData? primaryIcon;
  final String? primarySvgIcon;
  final String? resetSvgIcon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final primaryButton = TechHubPrimaryButton(
      label: primaryLabel,
      icon: primaryIcon,
      svgIcon: primarySvgIcon,
      isLoading: isLoading,
      isExpanded: true,
      onPressed: onPrimaryPressed,
    );
    final resetButton = TechHubSecondaryButton(
      label: l10n.resetAction,
      svgIcon: resetSvgIcon,
      isExpanded: true,
      onPressed: isLoading ? null : onResetPressed,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 360) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              primaryButton,
              const SizedBox(height: AppSpacing.xs),
              resetButton,
            ],
          );
        }
        return Row(
          children: [
            Expanded(flex: 2, child: primaryButton),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: resetButton),
          ],
        );
      },
    );
  }
}

/// Consistent key-value metric row inside tool output cards.
class ToolMetricRow extends StatelessWidget {
  const ToolMetricRow({
    super.key,
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: highlight
                  ? theme.textTheme.titleMedium
                  : theme.textTheme.bodyMedium,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style:
                  (highlight
                          ? theme.textTheme.titleLarge
                          : theme.textTheme.bodyLarge)
                      ?.copyWith(
                        fontWeight: highlight
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: highlight
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface,
                      ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Standardized result card with optional copy and share actions.
class ToolResultCard extends StatelessWidget {
  const ToolResultCard({
    super.key,
    required this.child,
    this.onCopy,
    this.onShare,
  });

  final Widget child;
  final VoidCallback? onCopy;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.resultLabel,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              if (onCopy != null)
                TextButton.icon(
                  onPressed: onCopy,
                  icon: const TechHubIcon(AppIcons.copy, size: 18),
                  label: Text(l10n.copyAction),
                ),
              if (onShare != null)
                TextButton.icon(
                  onPressed: onShare,
                  icon: const TechHubIcon(AppIcons.share, size: 18),
                  label: Text(l10n.shareAction),
                ),
            ],
          ),
          const Divider(),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}

/// Offline QR code renderer + Copy payload + Export/Share PNG helper.
class QrCodeResultCard extends StatelessWidget {
  const QrCodeResultCard({
    super.key,
    required this.payload,
    required this.title,
    required this.subtitle,
    required this.payloadLabel,
  });

  final String payload;
  final String title;
  final String subtitle;
  final String payloadLabel;

  Future<void> _shareQrPng(BuildContext context) async {
    File? tempFile;
    try {
      final painter = QrPainter(
        data: payload,
        version: QrVersions.auto,
        gapless: true,
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: Colors.black,
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: Colors.black,
        ),
      );
      final byteData = await painter.toImageData(
        512,
        format: ui.ImageByteFormat.png,
      );
      if (byteData != null) {
        final tempDir = await getTemporaryDirectory();
        tempFile = File(
          '${tempDir.path}${Platform.pathSeparator}techhub_qr_${DateTime.now().millisecondsSinceEpoch}.png',
        );
        await tempFile.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(tempFile.path)],
            text: '$title ($subtitle)',
          ),
        );
        return;
      }
      await SharePlus.instance.share(ShareParams(text: payload));
    } finally {
      if (tempFile != null && await tempFile.exists()) {
        await tempFile.delete();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ToolResultCard(
      onCopy: () => copyToolResult(context, payload),
      onShare: () => _shareQrPng(context),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: AppRadii.card,
            ),
            child: QrImageView(
              data: payload,
              version: QrVersions.auto,
              size: 200,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(subtitle, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '$payloadLabel: $payload',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
