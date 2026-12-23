import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/merge_pdf/domain/models/merge_pdf_result_model.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_size_utils.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Displays merged PDF output details alongside Open, Share, and Reset actions.
class PdfMergeResult extends StatelessWidget {
  const PdfMergeResult({
    super.key,
    required this.result,
    required this.isSharing,
    required this.onOpenPreview,
    required this.onShare,
    required this.onMergeMore,
  });

  final MergePdfResultModel result;
  final bool isSharing;
  final VoidCallback onOpenPreview;
  final VoidCallback onShare;
  final VoidCallback onMergeMore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TechHubIcon(AppIcons.success, size: 22, color: colors.success),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'PDFs Merged Successfully',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const Divider(),
          ToolMetricRow(label: 'Output Filename', value: result.outputFileName),
          ToolMetricRow(
            label: 'Final Size',
            value: PdfSizeUtils.formatBytes(result.outputFileSizeBytes),
            highlight: true,
          ),
          ToolMetricRow(
            label: 'Total Pages',
            value: '${result.mergedPageCount}',
          ),
          ToolMetricRow(
            label: 'Merged Documents',
            value: '${result.sourceDocumentCount}',
          ),
          if (result.durationMs > 0)
            ToolMetricRow(
              label: 'Duration',
              value: '${(result.durationMs / 1000).toStringAsFixed(1)} s',
            ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Saved to app documents PDF output directory (${result.outputFileName}).',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TechHubPrimaryButton(
            label: 'Open Merged PDF',
            svgIcon: AppIcons.externalLink,
            isExpanded: true,
            onPressed: onOpenPreview,
          ),
          const SizedBox(height: AppSpacing.sm),
          TechHubSecondaryButton(
            label: isSharing ? 'Sharing...' : 'Share PDF',
            svgIcon: AppIcons.share,
            isExpanded: true,
            onPressed: isSharing ? null : onShare,
          ),
          const SizedBox(height: AppSpacing.xs),
          Center(
            child: TextButton.icon(
              onPressed: isSharing ? null : onMergeMore,
              icon: const TechHubIcon(AppIcons.refresh, size: 18),
              label: const Text('Merge More PDFs'),
            ),
          ),
        ],
      ),
    );
  }
}
