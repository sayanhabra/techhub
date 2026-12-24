import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_smart_action_service.dart';
import 'package:techhub_app/features/qr_barcode/data/services/qr_smart_payload_parser.dart';
import 'package:techhub_app/features/qr_barcode/domain/entities/scan_result_entity.dart';
import 'package:techhub_app/features/qr_barcode/domain/enums/qr_content_type.dart';
import 'package:techhub_app/features/qr_barcode/presentation/providers/qr_scanner_provider.dart';
import 'package:techhub_app/features/qr_barcode/presentation/utils/qr_scanner_strings.dart';
import 'package:techhub_app/features/qr_barcode/presentation/widgets/qr_business_utility_forms.dart';

/// Displays a scanned QR/barcode result with parsed fields, security warnings,
/// raw value inspection, and explicit user-triggered external actions.
class QrScanResultSheet extends ConsumerStatefulWidget {
  const QrScanResultSheet({
    super.key,
    required this.result,
    required this.allResults,
    required this.strings,
    required this.onSelectResult,
    required this.onToggleFavorite,
    required this.onDismiss,
  });

  final ScanResultEntity result;
  final List<ScanResultEntity> allResults;
  final QrScannerStrings strings;
  final ValueChanged<ScanResultEntity> onSelectResult;
  final VoidCallback onToggleFavorite;
  final VoidCallback onDismiss;

  @override
  ConsumerState<QrScanResultSheet> createState() => _QrScanResultSheetState();
}

class _QrScanResultSheetState extends ConsumerState<QrScanResultSheet> {
  bool _showWifiPassword = false;

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: isError ? theme.colorScheme.error : null,
          content: Text(
            message,
            style: isError
                ? TextStyle(color: theme.colorScheme.onError)
                : null,
          ),
        ),
      );
  }

  Future<void> _launch(Uri uri, {Uri? fallback}) async {
    final actions = ref.read(qrSmartActionServiceProvider);
    var outcome = await actions.launchExternalUri(uri);
    if (outcome == QrActionOutcome.unavailable && fallback != null) {
      outcome = await actions.launchExternalUri(fallback);
    }
    if (!mounted) return;
    if (outcome == QrActionOutcome.unavailable) {
      _showSnack(widget.strings.actionUnavailable, isError: true);
    } else if (outcome == QrActionOutcome.failed) {
      _showSnack(widget.strings.actionFailed, isError: true);
    }
  }

  Future<void> _confirmAndLaunchUpi(Uri upiUri) async {
    final s = widget.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.upiConfirmTitle),
        content: Text(s.upiConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.continueAction),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _launch(upiUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final s = widget.strings;
    final parsed = QrSmartPayloadParser.parse(widget.result);
    final actions = ref.read(qrSmartActionServiceProvider);

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.scanResultTitle,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              IconButton(
                onPressed: widget.onToggleFavorite,
                icon: Icon(
                  widget.result.isFavorite
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: widget.result.isFavorite
                      ? colors.warning
                      : colors.textSecondary,
                ),
              ),
              IconButton(
                onPressed: widget.onDismiss,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              Chip(
                label: Text(
                  parsed.isBarcode
                      ? s.barcodeLabel
                      : s.typeLabel(parsed.contentType),
                ),
              ),
              Chip(
                label: Text(widget.result.detectedFormat),
              ),
            ],
          ),
          if (widget.allResults.length > 1) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              s.multipleResultsLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (var i = 0; i < widget.allResults.length; i++)
                  ChoiceChip(
                    label: Text('#${i + 1}'),
                    selected: widget.allResults[i].id == widget.result.id,
                    onSelected: (_) =>
                        widget.onSelectResult(widget.allResults[i]),
                  ),
              ],
            ),
          ],
          if (parsed.contentType == QrContentType.upiPayment) ...[
            const SizedBox(height: AppSpacing.sm),
            QrNoticeBanner(
              icon: Icons.verified_user_outlined,
              message: s.upiWarning,
              isWarning: true,
            ),
          ] else if (parsed.contentType == QrContentType.websiteUrl ||
              parsed.contentType == QrContentType.socialProfile) ...[
            const SizedBox(height: AppSpacing.sm),
            QrNoticeBanner(
              icon: Icons.warning_amber_rounded,
              message: s.linkWarning,
              isWarning: true,
            ),
          ] else if (parsed.contentType == QrContentType.wifi) ...[
            const SizedBox(height: AppSpacing.sm),
            QrNoticeBanner(
              icon: Icons.lock_outline_rounded,
              message: s.wifiPasswordNote,
            ),
          ],
          if (parsed.fields.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              s.parsedDetailsLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: colors.surfaceVariant.withValues(alpha: 0.6),
                borderRadius: AppRadii.input,
                border: Border.all(color: colors.border),
              ),
              child: Column(
                children: [
                  for (final entry in parsed.fields.entries)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 96,
                            child: Text(
                              entry.key,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            child: SelectableText(
                              entry.key == 'Password' && !_showWifiPassword
                                  ? '••••••••'
                                  : entry.value,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          if (entry.key == 'Password')
                            IconButton(
                              constraints: const BoxConstraints(),
                              padding: EdgeInsets.zero,
                              onPressed: () {
                                setState(
                                  () => _showWifiPassword = !_showWifiPassword,
                                );
                              },
                              icon: Icon(
                                _showWifiPassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 18,
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Text(
            s.rawContentLabel,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              borderRadius: AppRadii.input,
              border: Border.all(color: colors.border),
            ),
            child: SelectableText(
              parsed.rawValue,
              style: theme.textTheme.bodySmall,
            ),
          ),
          if (parsed.contentType == QrContentType.vCard ||
              parsed.contentType == QrContentType.businessInfo) ...[
            const SizedBox(height: AppSpacing.sm),
            QrNoticeBanner(
              icon: Icons.contacts_outlined,
              message: s.contactCopyNote,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              FilledButton.icon(
                onPressed: () async {
                  await actions.copyText(parsed.rawValue);
                  _showSnack(s.copiedFeedback);
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: Text(s.copyAction),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  final out = await actions.shareText(parsed.rawValue);
                  if (out == QrActionOutcome.failed) {
                    _showSnack(s.actionFailed, isError: true);
                  }
                },
                icon: const Icon(Icons.share_rounded, size: 18),
                label: Text(s.shareAction),
              ),
              if (parsed.webUri != null &&
                  parsed.contentType != QrContentType.geoLocation)
                OutlinedButton.icon(
                  onPressed: () => _launch(parsed.webUri!),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: Text(s.openUrlAction),
                ),
              if (parsed.phoneUri != null)
                OutlinedButton.icon(
                  onPressed: () => _launch(parsed.phoneUri!),
                  icon: const Icon(Icons.call_outlined, size: 18),
                  label: Text(s.dialAction),
                ),
              if (parsed.emailUri != null)
                OutlinedButton.icon(
                  onPressed: () => _launch(parsed.emailUri!),
                  icon: const Icon(Icons.email_outlined, size: 18),
                  label: Text(s.emailAction),
                ),
              if (parsed.smsUri != null)
                OutlinedButton.icon(
                  onPressed: () => _launch(parsed.smsUri!),
                  icon: const Icon(Icons.sms_outlined, size: 18),
                  label: Text(s.smsAction),
                ),
              if (parsed.mapUri != null)
                OutlinedButton.icon(
                  onPressed: () => _launch(
                    parsed.mapUri!,
                    fallback: parsed.webUri,
                  ),
                  icon: const Icon(Icons.map_outlined, size: 18),
                  label: Text(s.openMapAction),
                ),
              if (parsed.upiUri != null)
                FilledButton.tonalIcon(
                  onPressed: () => _confirmAndLaunchUpi(parsed.upiUri!),
                  icon: const Icon(Icons.account_balance_wallet_outlined, size: 18),
                  label: Text(s.openUpiAction),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
