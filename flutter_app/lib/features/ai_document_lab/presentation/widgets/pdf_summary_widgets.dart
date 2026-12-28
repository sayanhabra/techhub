import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/techhub_card.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/pdf_summary_entities.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_size_utils.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Mobile upload drop-zone style card for selecting a PDF without auto-upload.
class PdfUploadDropZoneCard extends StatelessWidget {
  const PdfUploadDropZoneCard({
    super.key,
    required this.onPick,
    this.isBusy = false,
  });

  final VoidCallback onPick;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final docAccent = AppModuleColors.of(AppModule.documentLab);

    return Semantics(
      button: true,
      label: '${l10n.aiPdfSumUploadTitle}. ${l10n.aiPdfSumChooseAction}',
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadii.largeCard,
          boxShadow: AppShadows.card(theme.brightness),
        ),
        child: Material(
          color: colors.elevatedSurface,
          borderRadius: AppRadii.largeCard,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: isBusy ? null : onPick,
            borderRadius: AppRadii.largeCard,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xxl,
              ),
              decoration: BoxDecoration(
                borderRadius: AppRadii.largeCard,
                border: Border.all(
                  color: docAccent.border(theme.brightness),
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: docAccent.iconBackground(theme.brightness),
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                    ),
                    child: isBusy
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : TechHubIcon(
                            AppIcons.pdfTools,
                            size: 30,
                            color: docAccent.primary,
                          ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.aiPdfSumUploadTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.aiPdfSumUploadSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton.tonalIcon(
                    onPressed: isBusy ? null : onPick,
                    icon: const Icon(Icons.upload_file_rounded, size: 18),
                    label: Text(l10n.aiPdfSumChooseAction),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Displays metadata of the locally selected PDF with Replace and Remove actions.
class SelectedPdfInfoCard extends StatelessWidget {
  const SelectedPdfInfoCard({
    super.key,
    required this.document,
    required this.onReplace,
    required this.onRemove,
    this.isBusy = false,
  });

  final SelectedPdfDocument document;
  final VoidCallback onReplace;
  final VoidCallback onRemove;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final sizeText = PdfSizeUtils.formatBytes(document.fileSizeBytes);
    final pagesText = document.pageCount != null
        ? l10n.aiPdfSumPagesLabel(document.pageCount!)
        : l10n.aiPdfSumPagesUnknown;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.card,
        boxShadow: AppShadows.card(theme.brightness),
      ),
      child: TechHubCard(
        backgroundColor: colors.elevatedSurface,
        borderColor: document.isEncrypted
            ? theme.colorScheme.error.withValues(alpha: 0.45)
            : colors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: (document.isEncrypted
                          ? theme.colorScheme.error
                          : theme.colorScheme.primary)
                      .withValues(alpha: 0.12),
                  borderRadius: AppRadii.button,
                ),
                child: Icon(
                  document.isEncrypted
                      ? Icons.lock_outline_rounded
                      : Icons.picture_as_pdf_rounded,
                  color: document.isEncrypted
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.fileName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$sizeText • $pagesText',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: isBusy ? null : onReplace,
                icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                label: Text(l10n.aiPdfSumReplaceAction),
              ),
              const SizedBox(width: AppSpacing.xs),
              TextButton.icon(
                onPressed: isBusy ? null : onRemove,
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: Text(l10n.aiPdfSumRemoveAction),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }
}

/// Honest indeterminate processing state (never shows fabricated progress % or ETAs).
class PdfSummaryProcessingView extends StatelessWidget {
  const PdfSummaryProcessingView({
    super.key,
    required this.fileName,
    required this.onCancel,
  });

  final String fileName;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 56,
              height: 56,
              child: CircularProgressIndicator(strokeWidth: 4),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.aiPdfSumProcessingTitle,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.aiPdfSumProcessingSubtitle,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton.icon(
              onPressed: onCancel,
              icon: const Icon(Icons.close_rounded, size: 18),
              label: Text(l10n.aiPdfSumCancelAction),
            ),
          ],
        ),
      ),
    );
  }
}

/// Structured, readable summary result layout with transparent mock/warning banners.
class PdfSummaryResultView extends StatelessWidget {
  const PdfSummaryResultView({
    super.key,
    required this.result,
    required this.onCopy,
    required this.onShare,
    required this.onExportTxt,
    required this.onNewSummary,
  });

  final PdfSummaryResult result;
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final VoidCallback onExportTxt;
  final VoidCallback onNewSummary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.sm,
        AppSpacing.screenHorizontal,
        AppSpacing.xxl,
      ),
      children: [
        if (result.usage.isMock) ...[
          TechHubCard(
            backgroundColor: colors.warning.withValues(alpha: 0.12),
            borderColor: colors.warning.withValues(alpha: 0.45),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.science_outlined, size: 20, color: colors.warning),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.aiPdfSumMockBanner,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],

        if (result.metadata.warnings.isNotEmpty) ...[
          TechHubCard(
            backgroundColor: colors.surfaceVariant,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.aiPdfSumWarningsLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                for (final warning in result.metadata.warnings)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• $warning', style: theme.textTheme.bodySmall),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],

        // Document title & metadata header
        Text(
          result.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xxs,
          children: [
            Chip(
              avatar: const Icon(Icons.description_outlined, size: 15),
              label: Text(l10n.aiPdfSumPagesLabel(result.metadata.pageCount)),
              visualDensity: VisualDensity.compact,
            ),
            Chip(
              avatar: const Icon(Icons.bolt_rounded, size: 15),
              label: Text(
                l10n.aiPdfSumCreditsUsedLabel(
                  result.usage.creditsCharged,
                  result.usage.creditsRemaining,
                ),
              ),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        // Overview card
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.aiPdfSumOverviewLabel,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              SelectableText(
                result.overview,
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),

        // Structured sections
        for (final section in result.sections) ...[
          TechHubCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section.heading,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (section.pageReferences.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.aiPdfSumPagesRefPrefix}: ${section.pageReferences.join(', ')}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xs),
                SelectableText(
                  section.body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],

        // Key Takeaways
        if (result.keyTakeaways.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          TechHubCard(
            backgroundColor: colors.surfaceVariant,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.aiPdfSumTakeawaysLabel,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final point in result.keyTakeaways)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_circle_outline_rounded,
                          size: 18,
                          color: colors.success,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: SelectableText(
                            point,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],

        // Uncertainty notes
        if (result.uncertaintyNotes != null &&
            result.uncertaintyNotes!.trim().isNotEmpty) ...[
          TechHubCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.aiPdfSumUncertaintyLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  result.uncertaintyNotes!,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],

        // Quick actions grid
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            OutlinedButton.icon(
              onPressed: onCopy,
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: Text(l10n.aiPdfSumCopyAction),
            ),
            OutlinedButton.icon(
              onPressed: onShare,
              icon: const Icon(Icons.share_outlined, size: 18),
              label: Text(l10n.aiPdfSumShareAction),
            ),
            OutlinedButton.icon(
              onPressed: onExportTxt,
              icon: const Icon(Icons.download_outlined, size: 18),
              label: Text(l10n.aiPdfSumExportAction),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton.tonalIcon(
          onPressed: onNewSummary,
          icon: const Icon(Icons.note_add_outlined, size: 18),
          label: Text(l10n.aiPdfSumNewSummaryAction),
        ),
      ],
    );
  }
}
