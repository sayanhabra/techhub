import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_file_size_formatter.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Displays the outcome of a single processed image with save and share actions.
class ImageResultCard extends StatelessWidget {
  const ImageResultCard({
    super.key,
    required this.result,
    this.onSaveToGallery,
    this.onShare,
    this.isExportBusy = false,
  });

  final ImageProcessingResult result;
  final VoidCallback? onSaveToGallery;
  final VoidCallback? onShare;
  final bool isExportBusy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final savingsPct = result.savingsPercentage;
    final savedBytes = result.savedBytes;
    final isSmaller = savedBytes != null && savedBytes > 0;

    return TechHubCard(
      borderColor: result.isSuccess
          ? colors.success.withValues(alpha: 0.4)
          : theme.colorScheme.error.withValues(alpha: 0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TechHubIcon(
                result.isSuccess ? AppIcons.success : AppIcons.error,
                size: 20,
                color: result.isSuccess
                    ? colors.success
                    : theme.colorScheme.error,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  result.outputFile?.fileName ?? result.originalFile.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (result.isSuccess) ...[
            _ResultMetric(
              label: 'Original size',
              value: ImageFileSizeFormatter.formatBytes(
                result.originalSizeBytes,
              ),
            ),
            if (result.outputSizeBytes != null)
              _ResultMetric(
                label: 'Output size',
                value: ImageFileSizeFormatter.formatBytes(
                  result.outputSizeBytes!,
                ),
              ),
            if (savedBytes != null && savingsPct != null)
              _ResultMetric(
                label: isSmaller ? 'Saved' : 'Size change',
                value:
                    '${ImageFileSizeFormatter.formatDelta(savedBytes)} '
                    '(${ImageFileSizeFormatter.formatPercentage(savingsPct.abs())})',
                valueColor: isSmaller ? colors.success : colors.accent,
              ),
            if (result.outputDimensions != null)
              _ResultMetric(
                label: 'Output dimensions',
                value: result.outputDimensions!.formatted,
              ),
            _ResultMetric(
              label: 'Duration',
              value: '${result.duration.inMilliseconds} ms',
            ),
            if (result.note != null && result.note!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                result.note!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
            if (onSaveToGallery != null || onShare != null) ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  if (onSaveToGallery != null)
                    Expanded(
                      child: TechHubPrimaryButton(
                        label: 'Save',
                        svgIcon: AppIcons.download,
                        isLoading: isExportBusy,
                        isExpanded: true,
                        onPressed: isExportBusy ? null : onSaveToGallery,
                      ),
                    ),
                  if (onSaveToGallery != null && onShare != null)
                    const SizedBox(width: AppSpacing.sm),
                  if (onShare != null)
                    Expanded(
                      child: TechHubSecondaryButton(
                        label: 'Share',
                        svgIcon: AppIcons.share,
                        isExpanded: true,
                        onPressed: isExportBusy ? null : onShare,
                      ),
                    ),
                ],
              ),
            ],
          ] else ...[
            Text(
              result.errorMessage ?? 'Processing failed for this image.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ResultMetric extends StatelessWidget {
  const _ResultMetric({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
