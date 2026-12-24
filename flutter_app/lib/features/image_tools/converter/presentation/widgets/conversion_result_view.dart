import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_file_size_formatter.dart';
import 'package:techhub_app/features/image_tools/presentation/widgets/image_preview_card.dart';
import 'package:techhub_app/features/image_tools/presentation/widgets/image_result_card.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Single-image preview & format summary card for converted output.
class ConversionSingleResultView extends StatelessWidget {
  const ConversionSingleResultView({
    super.key,
    required this.result,
    required this.showOriginal,
    required this.onTogglePreview,
    required this.isExporting,
    required this.onSave,
    required this.onShare,
    required this.onRetry,
    required this.onConvertAnother,
  });

  final ImageProcessingResult result;
  final bool showOriginal;
  final ValueChanged<bool> onTogglePreview;
  final bool isExporting;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final VoidCallback onRetry;
  final VoidCallback onConvertAnother;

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
            Row(
              children: [
                TechHubIcon(
                  AppIcons.error,
                  size: 20,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Conversion failed',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              result.errorMessage ?? 'Unable to convert this image.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: TechHubPrimaryButton(
                    label: 'Retry',
                    svgIcon: AppIcons.retry,
                    isExpanded: true,
                    onPressed: onRetry,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TechHubSecondaryButton(
                    label: 'Convert another',
                    svgIcon: AppIcons.refresh,
                    isExpanded: true,
                    onPressed: onConvertAnother,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final previewPath = showOriginal
        ? result.originalFile.filePath
        : outputFile.filePath;
    final badge = showOriginal
        ? result.originalFile.format.label
        : outputFile.format.label;
    final caption = showOriginal
        ? '${result.originalFile.fileName} • ${ImageFileSizeFormatter.formatBytes(result.originalSizeBytes)}'
        : '${outputFile.fileName} • ${ImageFileSizeFormatter.formatBytes(result.outputSizeBytes ?? 0)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment<bool>(
              value: false,
              label: Text(outputFile.format.label),
              icon: const Icon(Icons.swap_horiz_rounded, size: 18),
            ),
            ButtonSegment<bool>(
              value: true,
              label: Text('Original (${result.originalFile.format.label})'),
              icon: const Icon(Icons.image_outlined, size: 18),
            ),
          ],
          selected: {showOriginal},
          onSelectionChanged: (sel) => onTogglePreview(sel.first),
        ),
        const SizedBox(height: AppSpacing.sm),
        ImagePreviewCard(
          filePath: previewPath,
          badgeText: badge,
          caption: caption,
          height: 240,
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
                      'Conversion complete',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              _ConvertMetric(
                label: 'Format',
                value:
                    '${result.originalFile.format.label} → ${outputFile.format.label}',
              ),
              _ConvertMetric(label: 'Output file', value: outputFile.fileName),
              _ConvertMetric(
                label: 'Original size',
                value: ImageFileSizeFormatter.formatBytes(
                  result.originalSizeBytes,
                ),
              ),
              _ConvertMetric(
                label: 'Output size',
                value: ImageFileSizeFormatter.formatBytes(
                  result.outputSizeBytes ?? 0,
                ),
              ),
              _ConvertMetric(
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
              TechHubSecondaryButton(
                label: 'Convert another image',
                svgIcon: AppIcons.refresh,
                isExpanded: true,
                onPressed: isExporting ? null : onConvertAnother,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Batch conversion summary with retry-failed action and per-file result cards.
class ConversionBatchResultView extends StatelessWidget {
  const ConversionBatchResultView({
    super.key,
    required this.batchResult,
    required this.isExporting,
    required this.onSaveAll,
    required this.onShareAll,
    required this.onRetryFailed,
    required this.onSaveItem,
    required this.onShareItem,
    required this.onConvertAnother,
  });

  final ImageBatchProcessingResult batchResult;
  final bool isExporting;
  final VoidCallback onSaveAll;
  final VoidCallback onShareAll;
  final VoidCallback onRetryFailed;
  final ValueChanged<ImageProcessingResult> onSaveItem;
  final ValueChanged<ImageProcessingResult> onShareItem;
  final VoidCallback onConvertAnother;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Batch conversion summary',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              if (batchResult.wasCancelled)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Text(
                    'Batch was cancelled after ${batchResult.results.length} of ${batchResult.totalRequested} images.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.accent,
                    ),
                  ),
                ),
              _ConvertMetric(
                label: 'Total selected',
                value: '${batchResult.totalRequested}',
              ),
              _ConvertMetric(
                label: 'Successful',
                value: '${batchResult.successCount}',
                valueColor: colors.success,
              ),
              _ConvertMetric(
                label: 'Failed',
                value: '${batchResult.failureCount}',
                valueColor: batchResult.failureCount > 0
                    ? theme.colorScheme.error
                    : null,
              ),
              if (batchResult.successCount > 0)
                _ConvertMetric(
                  label: 'Total output size',
                  value: ImageFileSizeFormatter.formatBytes(
                    batchResult.totalOutputBytes,
                  ),
                ),
              if (batchResult.failureCount > 0) ...[
                const SizedBox(height: AppSpacing.sm),
                TechHubSecondaryButton(
                  label: 'Retry failed files (${batchResult.failureCount})',
                  svgIcon: AppIcons.retry,
                  isExpanded: true,
                  onPressed: isExporting ? null : onRetryFailed,
                ),
              ],
              if (batchResult.successCount > 0) ...[
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: TechHubPrimaryButton(
                        label: 'Save all',
                        svgIcon: AppIcons.download,
                        isLoading: isExporting,
                        isExpanded: true,
                        onPressed: isExporting ? null : onSaveAll,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: TechHubSecondaryButton(
                        label: 'Share all',
                        svgIcon: AppIcons.share,
                        isExpanded: true,
                        onPressed: isExporting ? null : onShareAll,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              TechHubSecondaryButton(
                label: 'Convert more images',
                svgIcon: AppIcons.refresh,
                isExpanded: true,
                onPressed: isExporting ? null : onConvertAnother,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (var i = 0; i < batchResult.results.length; i++) ...[
          ImageResultCard(
            result: batchResult.results[i],
            isExportBusy: isExporting,
            onSaveToGallery: batchResult.results[i].isSuccess
                ? () => onSaveItem(batchResult.results[i])
                : null,
            onShare: batchResult.results[i].isSuccess
                ? () => onShareItem(batchResult.results[i])
                : null,
          ),
          if (i < batchResult.results.length - 1)
            const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _ConvertMetric extends StatelessWidget {
  const _ConvertMetric({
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
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
