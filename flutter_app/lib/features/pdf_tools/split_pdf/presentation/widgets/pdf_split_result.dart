import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_output_item.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_result_model.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_size_utils.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Displays completed Split PDF summary, Share All, Reset, and per-output cards
/// with Preview, Rename, and individual Share actions.
class PdfSplitResult extends StatelessWidget {
  const PdfSplitResult({
    super.key,
    required this.result,
    required this.isSharing,
    required this.onPreviewOutput,
    required this.onRenameOutput,
    required this.onShareOutput,
    required this.onShareAll,
    required this.onSplitAnother,
  });

  final SplitPdfResultModel result;
  final bool isSharing;
  final ValueChanged<SplitPdfOutputItem> onPreviewOutput;
  final ValueChanged<SplitPdfOutputItem> onRenameOutput;
  final ValueChanged<SplitPdfOutputItem> onShareOutput;
  final VoidCallback onShareAll;
  final VoidCallback onSplitAnother;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final count = result.outputs.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  TechHubIcon(
                    AppIcons.success,
                    size: 22,
                    color: colors.success,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Created $count Split PDF${count == 1 ? '' : 's'}',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const Divider(),
              ToolMetricRow(label: 'Mode', value: result.mode.label),
              ToolMetricRow(
                label: 'Output Files',
                value: '$count',
                highlight: true,
              ),
              ToolMetricRow(
                label: 'Total Output Size',
                value: PdfSizeUtils.formatBytes(result.totalOutputBytes),
              ),
              if (result.durationMs > 0)
                ToolMetricRow(
                  label: 'Duration',
                  value: '${(result.durationMs / 1000).toStringAsFixed(1)} s',
                ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Saved inside app documents (split_pdf/). Preview, rename, or share any output below.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TechHubPrimaryButton(
                label: isSharing
                    ? 'Sharing...'
                    : count > 1
                    ? 'Share All PDFs'
                    : 'Share PDF',
                svgIcon: AppIcons.share,
                isExpanded: true,
                isLoading: isSharing,
                onPressed: isSharing ? null : onShareAll,
              ),
              const SizedBox(height: AppSpacing.xs),
              Center(
                child: TextButton.icon(
                  onPressed: isSharing ? null : onSplitAnother,
                  icon: const TechHubIcon(AppIcons.refresh, size: 18),
                  label: const Text('Split Another PDF'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Generated PDF Files', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: result.outputs.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.xs),
                itemBuilder: (context, index) {
                  final item = result.outputs[index];
                  return Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: colors.surfaceVariant,
                      borderRadius: AppRadii.input,
                      border: Border.all(color: colors.border),
                    ),
                    child: Row(
                      children: [
                        TechHubIcon(
                          AppIcons.pdfSplit,
                          size: 20,
                          color: theme.colorScheme.primary,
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
                                '${item.pageRangeSummary} • ${item.pageCount}p • ${PdfSizeUtils.formatBytes(item.fileSizeBytes)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Preview PDF',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => onPreviewOutput(item),
                          icon: const TechHubIcon(
                            AppIcons.externalLink,
                            size: 18,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Rename PDF',
                          visualDensity: VisualDensity.compact,
                          onPressed: isSharing
                              ? null
                              : () => onRenameOutput(item),
                          icon: const TechHubIcon(AppIcons.edit, size: 18),
                        ),
                        IconButton(
                          tooltip: 'Share PDF',
                          visualDensity: VisualDensity.compact,
                          onPressed: isSharing
                              ? null
                              : () => onShareOutput(item),
                          icon: const TechHubIcon(AppIcons.share, size: 18),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
