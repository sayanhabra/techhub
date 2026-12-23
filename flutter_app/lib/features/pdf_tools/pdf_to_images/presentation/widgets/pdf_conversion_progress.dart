import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_processing_progress.dart';

/// Displays real sequential page conversion progress and a cooperative Cancel control.
class PdfConversionProgress extends StatelessWidget {
  const PdfConversionProgress({
    super.key,
    required this.progress,
    required this.onCancel,
  });

  final PdfProcessingProgress progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stepText = progress.totalSteps > 0
        ? ' (${progress.completedSteps}/${progress.totalSteps})'
        : '';

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${progress.statusMessage ?? 'Converting pages...'}$stepText',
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
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: onCancel, child: const Text('Cancel')),
          ),
        ],
      ),
    );
  }
}
