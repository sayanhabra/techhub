import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_mode.dart';

/// Four-mode selector for splitting or extracting PDF pages.
class PdfSplitModeSelector extends StatelessWidget {
  const PdfSplitModeSelector({
    super.key,
    required this.selectedMode,
    required this.isLocked,
    required this.onModeChanged,
  });

  final SplitPdfMode selectedMode;
  final bool isLocked;
  final ValueChanged<SplitPdfMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Splitting Mode', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(selectedMode.description, style: theme.textTheme.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final mode in SplitPdfMode.values)
                ChoiceChip(
                  label: Text(mode.label),
                  selected: selectedMode == mode,
                  onSelected: isLocked ? null : (_) => onModeChanged(mode),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
