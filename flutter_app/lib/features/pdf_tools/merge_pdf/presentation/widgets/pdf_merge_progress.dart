import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_processing_progress.dart';

/// Displays per-document assembly progress and disables Cancel honestly once the
/// non-interruptible native PDF write phase begins.
class PdfMergeProgress extends StatelessWidget {
  const PdfMergeProgress({
    super.key,
    required this.progress,
    required this.totalPages,
    required this.isFinalizingWrite,
    required this.onCancel,
  });

  final PdfProcessingProgress progress;
  final int totalPages;
  final bool isFinalizingWrite;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stepText = progress.totalSteps > 0
        ? ' (${progress.completedSteps}/${progress.totalSteps} docs • $totalPages pages)'
        : '';

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${progress.statusMessage ?? 'Merging PDFs...'}$stepText',
                  style: theme.textTheme.titleSmall,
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
          const SizedBox(height: AppSpacing.sm),
          LinearProgressIndicator(value: progress.progress.clamp(0.0, 1.0)),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  isFinalizingWrite
                      ? 'Finalizing native PDF write (cannot be interrupted)...'
                      : 'You can cancel safely before the next document loads.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              TextButton(
                onPressed: isFinalizingWrite ? null : onCancel,
                child: const Text('Cancel'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
