import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_size_utils.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Multi-PDF selection header with Add PDFs, Clear All, and live selection totals.
class PdfMergeSelectionArea extends StatelessWidget {
  const PdfMergeSelectionArea({
    super.key,
    required this.documentCount,
    required this.totalPageCount,
    required this.totalInputBytes,
    required this.isBusy,
    required this.onAddPdfs,
    required this.onClearAll,
  });

  final int documentCount;
  final int totalPageCount;
  final int totalInputBytes;
  final bool isBusy;
  final VoidCallback onAddPdfs;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            documentCount == 0
                ? 'Select PDF Documents'
                : 'Selected PDFs ($documentCount)',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 2),
          Text(
            'Pick two or more PDFs in one step or add more later without losing your order.',
            style: theme.textTheme.bodySmall,
          ),
          if (documentCount > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            ToolMetricRow(label: 'Documents', value: '$documentCount'),
            ToolMetricRow(
              label: 'Total Pages',
              value: '$totalPageCount',
              highlight: true,
            ),
            ToolMetricRow(
              label: 'Combined Input Size',
              value: PdfSizeUtils.formatBytes(totalInputBytes),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TechHubSecondaryButton(
                  label: documentCount == 0 ? 'Add PDFs' : 'Add More PDFs',
                  svgIcon: AppIcons.pdfMerge,
                  isExpanded: true,
                  onPressed: isBusy ? null : onAddPdfs,
                ),
              ),
              if (documentCount > 0) ...[
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton(
                    onPressed: isBusy ? null : onClearAll,
                    child: const Text('Clear All'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
