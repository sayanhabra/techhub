import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/domain/models/merge_pdf_document_model.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_size_utils.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Card representing one ordered PDF in the merge queue with thumbnail/icon,
/// document metadata, password unlock badge, preview, remove, and drag handle.
class PdfMergeDocumentCard extends StatelessWidget {
  const PdfMergeDocumentCard({
    super.key,
    required this.item,
    required this.index,
    required this.isLocked,
    required this.onPreview,
    required this.onUnlock,
    required this.onRemove,
  });

  final MergePdfDocumentModel item;
  final int index;
  final bool isLocked;
  final VoidCallback onPreview;
  final VoidCallback onUnlock;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    final metaParts = <String>[
      PdfSizeUtils.formatBytes(item.fileSizeBytes),
      if (item.needsPassword)
        'Locked (password needed)'
      else
        '${item.pageCount} page${item.pageCount == 1 ? '' : 's'}',
      if (item.pdfVersion != null) 'PDF v${item.pdfVersion}',
    ];
    final dimSummary = item.pageDimensionsSummary;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: AppRadii.card,
        border: Border.all(
          color: item.needsPassword ? colors.accent : colors.border,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ReorderableDragStartListener(
              index: index,
              enabled: !isLocked,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xxs,
                  vertical: AppSpacing.xs,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: AppRadii.chip,
                      ),
                      child: Text(
                        '#${index + 1}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Icon(
                      Icons.drag_handle_rounded,
                      size: 20,
                      color: isLocked
                          ? theme.disabledColor
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            InkWell(
              onTap: item.needsPassword ? onUnlock : onPreview,
              borderRadius: AppRadii.input,
              child: Container(
                width: 48,
                height: 64,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLowest,
                  borderRadius: AppRadii.input,
                  border: Border.all(color: colors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: item.thumbnailBytes != null
                    ? Image.memory(
                        item.thumbnailBytes!,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      )
                    : Center(
                        child: item.isLoadingThumbnail
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : TechHubIcon(
                                item.needsPassword
                                    ? AppIcons.lock
                                    : AppIcons.pdfMerge,
                                size: 22,
                                color: item.needsPassword
                                    ? colors.accent
                                    : theme.colorScheme.primary,
                              ),
                      ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    metaParts.join(' • '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: item.needsPassword
                          ? colors.accent
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (dimSummary != null && !item.needsPassword) ...[
                    const SizedBox(height: 2),
                    Text(
                      '$dimSummary • Validated',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.success,
                      ),
                    ),
                  ],
                  if (item.passwordError != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.passwordError!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (item.needsPassword)
              TextButton(
                onPressed: isLocked ? null : onUnlock,
                child: const Text('Unlock'),
              )
            else
              IconButton(
                tooltip: 'Preview PDF',
                visualDensity: VisualDensity.compact,
                onPressed: isLocked ? null : onPreview,
                icon: const TechHubIcon(AppIcons.externalLink, size: 18),
              ),
            IconButton(
              tooltip: 'Remove PDF',
              visualDensity: VisualDensity.compact,
              onPressed: isLocked ? null : onRemove,
              icon: TechHubIcon(
                AppIcons.delete,
                size: 18,
                color: isLocked ? theme.disabledColor : theme.colorScheme.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
