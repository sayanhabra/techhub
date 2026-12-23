import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// PDF file picker header card with Select, Replace, and Remove actions.
class PdfSelectionArea extends StatelessWidget {
  const PdfSelectionArea({
    super.key,
    required this.hasDocument,
    required this.isBusy,
    required this.onSelectOrReplace,
    required this.onRemove,
  });

  final bool hasDocument;
  final bool isBusy;
  final VoidCallback onSelectOrReplace;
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
            'Processes pages sequentially on your device without uploading files.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TechHubSecondaryButton(
                  label: hasDocument ? 'Replace PDF' : 'Select PDF',
                  svgIcon: AppIcons.pdfToImage,
                  isExpanded: true,
                  onPressed: isBusy ? null : onSelectOrReplace,
                ),
              ),
              if (hasDocument) ...[
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton(
                    onPressed: isBusy ? null : onRemove,
                    child: const Text('Remove'),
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
