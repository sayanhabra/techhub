import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_file_size_formatter.dart';
import 'package:techhub_app/features/image_tools/presentation/widgets/image_result_card.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Batch summary card showing totals, counts, Save All / Share All, and per-item results.
class CompressionBatchSummaryCard extends StatelessWidget {
  const CompressionBatchSummaryCard({
    super.key,
    required this.batchResult,
    required this.visibleResults,
    required this.isExporting,
    required this.onSaveAll,
    required this.onShareAll,
    required this.onSaveItem,
    required this.onShareItem,
    required this.onDiscardItem,
    required this.onCompressAnother,
  });

  final ImageBatchProcessingResult batchResult;
  final List<ImageProcessingResult> visibleResults;
  final bool isExporting;
  final VoidCallback onSaveAll;
  final VoidCallback onShareAll;
  final ValueChanged<ImageProcessingResult> onSaveItem;
  final ValueChanged<ImageProcessingResult> onShareItem;
  final ValueChanged<String> onDiscardItem;
  final VoidCallback onCompressAnother;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    final successful = visibleResults.where((r) => r.isSuccess).toList();
    final totalOriginal = successful.fold<int>(
      0,
      (sum, item) => sum + item.originalSizeBytes,
    );
    final totalOutput = successful.fold<int>(
      0,
      (sum, item) => sum + (item.outputSizeBytes ?? 0),
    );
    final isReduced = totalOutput < totalOriginal;
    final reductionPct = ImageFileSizeFormatter.calculateSavingsPercentage(
      originalBytes: totalOriginal,
      outputBytes: totalOutput,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Batch summary', style: theme.textTheme.titleMedium),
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
              _BatchMetric(
                label: 'Successful',
                value: '${batchResult.successCount}',
                color: colors.success,
              ),
              _BatchMetric(
                label: 'Failed',
                value: '${batchResult.failureCount}',
                color: batchResult.failureCount > 0
                    ? theme.colorScheme.error
                    : null,
              ),
              if (successful.isNotEmpty) ...[
                _BatchMetric(
                  label: 'Total original size',
                  value: ImageFileSizeFormatter.formatBytes(totalOriginal),
                ),
                _BatchMetric(
                  label: 'Total output size',
                  value: ImageFileSizeFormatter.formatBytes(totalOutput),
                ),
                _BatchMetric(
                  label: isReduced ? 'Total reduction' : 'Net size change',
                  value: isReduced
                      ? '${ImageFileSizeFormatter.formatPercentage(reductionPct)} '
                            '(${ImageFileSizeFormatter.formatDelta(totalOriginal - totalOutput)})'
                      : (totalOutput == totalOriginal
                            ? 'No change (0 B)'
                            : 'Larger by ${ImageFileSizeFormatter.formatBytes(totalOutput - totalOriginal)}'),
                  color: isReduced ? colors.success : colors.accent,
                ),
                const SizedBox(height: AppSpacing.md),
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
                label: 'Compress more images',
                svgIcon: AppIcons.refresh,
                isExpanded: true,
                onPressed: isExporting ? null : onCompressAnother,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (var i = 0; i < visibleResults.length; i++) ...[
          Builder(
            builder: (context) {
              final item = visibleResults[i];
              final outPath = item.outputFile?.filePath;
              final isItemLarger =
                  item.isSuccess &&
                  (item.outputSizeBytes ?? 0) >= item.originalSizeBytes;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ImageResultCard(
                    result: item,
                    isExportBusy: isExporting,
                    onSaveToGallery: item.isSuccess
                        ? () => onSaveItem(item)
                        : null,
                    onShare: item.isSuccess ? () => onShareItem(item) : null,
                  ),
                  if (isItemLarger && outPath != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: isExporting
                            ? null
                            : () => onDiscardItem(outPath),
                        icon: const Icon(Icons.delete_outline, size: 16),
                        label: const Text('Discard larger output'),
                      ),
                    ),
                ],
              );
            },
          ),
          if (i < visibleResults.length - 1)
            const SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _BatchMetric extends StatelessWidget {
  const _BatchMetric({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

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
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
