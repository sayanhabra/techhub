import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Source PDF picker header card with Select, Replace, Clear, and Preview actions.
class PdfSplitSelectionArea extends StatelessWidget {
  const PdfSplitSelectionArea({
    super.key,
    required this.hasDocument,
    required this.isBusy,
    required this.onSelectOrReplace,
    required this.onPreviewSource,
    required this.onRemove,
  });

  final bool hasDocument;
  final bool isBusy;
  final VoidCallback onSelectOrReplace;
  final VoidCallback onPreviewSource;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            hasDocument ? 'Selected PDF' : 'Select PDF Document',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 2),
          Text(
            'Split pages into separate PDFs offline while preserving vectors, text, and fonts.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TechHubSecondaryButton(
                  label: hasDocument ? 'Replace PDF' : 'Select PDF',
                  svgIcon: AppIcons.pdfSplit,
                  isExpanded: true,
                  onPressed: isBusy ? null : onSelectOrReplace,
                ),
              ),
              if (hasDocument) ...[
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton(
                    onPressed: isBusy ? null : onRemove,
                    child: const Text('Clear'),
                  ),
                ),
              ],
            ],
          ),
          if (hasDocument) ...[
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: isBusy ? null : onPreviewSource,
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: const Text('Preview Original PDF'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
