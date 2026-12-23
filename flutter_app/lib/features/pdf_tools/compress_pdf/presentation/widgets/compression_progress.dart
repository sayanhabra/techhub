import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_processing_progress.dart';

/// Displays per-page optimization progress and honest cancellation control.
class CompressionProgressCard extends StatelessWidget {
  const CompressionProgressCard({
    super.key,
    required this.progress,
    required this.isFinalizingWrite,
    required this.onCancel,
  });

  final PdfProcessingProgress progress;
  final bool isFinalizingWrite;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stepText = progress.totalSteps > 0
        ? ' (${progress.completedSteps}/${progress.totalSteps} pages)'
        : '';

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${progress.statusMessage ?? 'Compressing PDF...'}$stepText',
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
                      ? 'Writing PDF structure (cannot be interrupted mid-save)...'
                      : 'Cancelling now cleans up all temporary files safely.',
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
