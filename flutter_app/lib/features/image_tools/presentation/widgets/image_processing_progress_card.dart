import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_progress.dart';

/// Displays real-time processing status, progress bar, file counter, and cancel control.
class ImageProcessingProgressCard extends StatelessWidget {
  const ImageProcessingProgressCard({
    super.key,
    required this.progress,
    this.onCancel,
  });

  final ImageProcessingProgress progress;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final percentText = progress.percentage == null
        ? null
        : '${progress.percentage!.clamp(0, 100).round()}%';

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  progress.status.displayLabel,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              if (percentText != null)
                Text(
                  percentText,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          if (progress.totalFiles > 0) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              progress.currentFileName != null &&
                      progress.currentFileName!.isNotEmpty
                  ? 'File ${progress.currentFileIndex} of ${progress.totalFiles} • ${progress.currentFileName}'
                  : 'File ${progress.currentFileIndex} of ${progress.totalFiles}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress.normalizedProgress,
              minHeight: 8,
            ),
          ),
          if (progress.message != null && progress.message!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              progress.message!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
          if (onCancel != null && progress.status.canCancel) ...[
            const SizedBox(height: AppSpacing.xs),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: progress.isCancelling ? null : onCancel,
                child: Text(
                  progress.isCancelling ? 'Cancelling...' : 'Cancel',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
