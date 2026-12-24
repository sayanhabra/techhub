import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_file_size_formatter.dart';
import 'package:techhub_app/features/image_tools/presentation/widgets/image_preview_card.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Final preview and metadata summary card for a cropped/rotated image.
class CropResultView extends StatelessWidget {
  const CropResultView({
    super.key,
    required this.result,
    required this.isExporting,
    required this.onSave,
    required this.onShare,
    required this.onEditAgain,
    required this.onPickAnother,
  });

  final ImageProcessingResult result;
  final bool isExporting;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final VoidCallback onEditAgain;
  final VoidCallback onPickAnother;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final outputFile = result.outputFile;

    if (!result.isSuccess || outputFile == null) {
      return TechHubCard(
        borderColor: theme.colorScheme.error.withValues(alpha: 0.4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              result.errorMessage ?? 'Unable to apply crop.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TechHubSecondaryButton(
              label: 'Back to editor',
              svgIcon: AppIcons.back,
              isExpanded: true,
              onPressed: onEditAgain,
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ImagePreviewCard(
          filePath: outputFile.filePath,
          badgeText: 'Result',
          caption: result.outputDimensions?.formatted ?? outputFile.fileName,
          height: 260,
        ),
        const SizedBox(height: AppSpacing.md),
        TechHubCard(
          borderColor: colors.success.withValues(alpha: 0.45),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  TechHubIcon(
                    AppIcons.success,
                    size: 20,
                    color: colors.success,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Crop applied',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (result.originalDimensions != null)
                _CropMetric(
                  label: 'Original dimensions',
                  value: result.originalDimensions!.formatted,
                ),
              if (result.outputDimensions != null)
                _CropMetric(
                  label: 'Output dimensions',
                  value: result.outputDimensions!.formatted,
                ),
              _CropMetric(
                label: 'Output format',
                value: outputFile.format.label,
              ),
              _CropMetric(
                label: 'Output size',
                value: ImageFileSizeFormatter.formatBytes(
                  result.outputSizeBytes ?? 0,
                ),
              ),
              _CropMetric(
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
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TechHubPrimaryButton(
                      label: 'Save to gallery',
                      svgIcon: AppIcons.download,
                      isLoading: isExporting,
                      isExpanded: true,
                      onPressed: isExporting ? null : onSave,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TechHubSecondaryButton(
                      label: 'Share',
                      svgIcon: AppIcons.share,
                      isExpanded: true,
                      onPressed: isExporting ? null : onShare,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: TechHubSecondaryButton(
                      label: 'Edit again',
                      svgIcon: AppIcons.edit,
                      isExpanded: true,
                      onPressed: isExporting ? null : onEditAgain,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TechHubSecondaryButton(
                      label: 'New image',
                      svgIcon: AppIcons.images,
                      isExpanded: true,
                      onPressed: isExporting ? null : onPickAnother,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CropMetric extends StatelessWidget {
  const _CropMetric({required this.label, required this.value});

  final String label;
  final String value;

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
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
