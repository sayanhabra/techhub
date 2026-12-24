import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compress_pdf_result_model.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/presentation/widgets/compression_comparison_card.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Displays size comparison metrics alongside Open, Share, Discard (when larger),
/// and Compress Another PDF actions.
class CompressionResultCard extends StatelessWidget {
  const CompressionResultCard({
    super.key,
    required this.result,
    required this.isSharing,
    this.isSaving = false,
    required this.onOpenPreview,
    required this.onShare,
    this.onSave,
    required this.onDiscardLarger,
    required this.onCompressAnother,
  });

  final CompressPdfResultModel result;
  final bool isSharing;
  final bool isSaving;
  final VoidCallback onOpenPreview;
  final VoidCallback onShare;
  final VoidCallback? onSave;
  final VoidCallback onDiscardLarger;
  final VoidCallback onCompressAnother;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final l10n = AppLocalizations.of(context);
    final isLarger = result.isLargerOrUnchanged;

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TechHubIcon(
                isLarger ? AppIcons.warning : AppIcons.success,
                size: 22,
                color: isLarger ? colors.accent : colors.success,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  isLarger
                      ? result.isStrictlyLarger
                            ? 'Output Is Larger Than Original'
                            : 'Original File Already Optimal'
                      : 'PDF Compressed Successfully',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          if (isLarger) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'This PDF is already tightly compressed (for example, mostly text or pre-optimized images). Retaining your original file is recommended.',
              style: theme.textTheme.bodySmall?.copyWith(color: colors.accent),
            ),
          ],
          if (result.targetNotAchievedMessage != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.compressionTargetNotAchievedMessage,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.accent),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          CompressionComparisonCard(result: result),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Output: ${result.outputFileName} (in app documents compress_pdf/). Original PDF was not modified.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (isLarger) ...[
            TechHubPrimaryButton(
              label: 'Discard Larger Output (Keep Original)',
              svgIcon: AppIcons.delete,
              isExpanded: true,
              onPressed: isSharing ? null : onDiscardLarger,
            ),
            const SizedBox(height: AppSpacing.sm),
            TechHubSecondaryButton(
              label: 'Open Output PDF Anyway',
              svgIcon: AppIcons.externalLink,
              isExpanded: true,
              onPressed: onOpenPreview,
            ),
            const SizedBox(height: AppSpacing.xs),
            OutlinedButton.icon(
              onPressed: isSharing ? null : onShare,
              icon: const TechHubIcon(AppIcons.share, size: 18),
              label: Text(isSharing ? 'Sharing...' : 'Share Output Anyway'),
            ),
            const SizedBox(height: AppSpacing.xs),
            TechHubSecondaryButton(
              label: isSaving ? 'Saving...' : 'Save PDF',
              svgIcon: AppIcons.download,
              isExpanded: true,
              onPressed: isSaving ? null : onSave,
            ),
          ] else ...[
            TechHubPrimaryButton(
              label: 'Open Compressed PDF',
              svgIcon: AppIcons.externalLink,
              isExpanded: true,
              onPressed: onOpenPreview,
            ),
            const SizedBox(height: AppSpacing.sm),
            TechHubSecondaryButton(
              label: isSharing ? 'Sharing...' : 'Share Compressed PDF',
              svgIcon: AppIcons.share,
              isExpanded: true,
              onPressed: isSharing ? null : onShare,
            ),
            const SizedBox(height: AppSpacing.xs),
            OutlinedButton.icon(
              onPressed: isSaving ? null : onSave,
              icon: const TechHubIcon(AppIcons.download, size: 18),
              label: Text(isSaving ? 'Saving...' : 'Save PDF'),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Center(
            child: TextButton.icon(
              onPressed: isSharing ? null : onCompressAnother,
              icon: const TechHubIcon(AppIcons.refresh, size: 18),
              label: const Text('Compress Another PDF'),
            ),
          ),
        ],
      ),
    );
  }
}
