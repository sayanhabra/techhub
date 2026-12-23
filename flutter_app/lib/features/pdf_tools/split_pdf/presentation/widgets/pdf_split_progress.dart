import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_processing_progress.dart';
import 'package:techhub_app/features/pdf_tools/split_pdf/domain/models/split_pdf_mode.dart';

/// Displays live sequential split progress and honest cooperative cancellation.
class PdfSplitProgress extends StatelessWidget {
  const PdfSplitProgress({
    super.key,
    required this.mode,
    required this.progress,
    required this.isFinalizingPart,
    required this.onCancel,
  });

  final SplitPdfMode mode;
  final PdfProcessingProgress progress;
  final bool isFinalizingPart;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stepText = progress.totalSteps > 0
        ? ' (${progress.completedSteps}/${progress.totalSteps} files)'
        : '';

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${mode.label}$stepText',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${progress.percentage}%',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            progress.statusMessage ?? 'Splitting PDF...',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          LinearProgressIndicator(value: progress.progress.clamp(0.0, 1.0)),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  isFinalizingPart
                      ? 'Writing native PDF file (cannot be interrupted)...'
                      : 'Cancel removes partial files cleanly before the next part starts.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              TextButton(
                onPressed: isFinalizingPart ? null : onCancel,
                child: const Text('Cancel'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
