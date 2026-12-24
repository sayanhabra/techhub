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

/// Single-image preview & dimension comparison card for resized outputs.
class ResizeSingleResultCard extends StatelessWidget {
  const ResizeSingleResultCard({
    super.key,
    required this.result,
    required this.showOriginal,
    required this.onTogglePreview,
    required this.isExporting,
    required this.onSave,
    required this.onShare,
    required this.onResizeAnother,
  });

  final ImageProcessingResult result;
  final bool showOriginal;
  final ValueChanged<bool> onTogglePreview;
  final bool isExporting;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final VoidCallback onResizeAnother;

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
                    'Resize failed',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              result.errorMessage ?? 'Unable to resize this image.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            TechHubSecondaryButton(
              label: 'Resize another image',
              svgIcon: AppIcons.refresh,
              isExpanded: true,
              onPressed: onResizeAnother,
            ),
          ],
        ),
      );
    }

    final previewPath = showOriginal
        ? result.originalFile.filePath
        : outputFile.filePath;
    final badge = showOriginal ? 'Original' : 'Resized';
    final dimsText = showOriginal
        ? (result.originalDimensions?.formatted ?? '')
        : (result.outputDimensions?.formatted ?? '');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment<bool>(
              value: false,
              label: Text('Resized'),
              icon: Icon(Icons.photo_size_select_large_rounded, size: 18),
            ),
            ButtonSegment<bool>(
              value: true,
              label: Text('Original'),
              icon: Icon(Icons.image_outlined, size: 18),
            ),
          ],
          selected: {showOriginal},
          onSelectionChanged: (sel) => onTogglePreview(sel.first),
        ),
        const SizedBox(height: AppSpacing.sm),
        ImagePreviewCard(
          filePath: previewPath,
          badgeText: badge,
          caption: dimsText.isEmpty ? outputFile.fileName : dimsText,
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
                      'Resize complete',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (result.originalDimensions != null)
                _DimRow(
                  label: 'Original dimensions',
                  value: result.originalDimensions!.formatted,
                ),
              if (result.outputDimensions != null)
                _DimRow(
                  label: 'Output dimensions',
                  value: result.outputDimensions!.formatted,
                ),
              _DimRow(
                label: 'Original size',
                value: ImageFileSizeFormatter.formatBytes(
                  result.originalSizeBytes,
                ),
              ),
              if (result.outputSizeBytes != null)
                _DimRow(
                  label: 'Output size',
                  value: ImageFileSizeFormatter.formatBytes(
                    result.outputSizeBytes!,
                  ),
                ),
              _DimRow(label: 'Output format', value: outputFile.format.label),
              _DimRow(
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
                label: 'Resize another image',
                svgIcon: AppIcons.refresh,
                isExpanded: true,
                onPressed: isExporting ? null : onResizeAnother,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Batch summary and per-item result list for resized images.
class ResizeBatchResultCard extends StatelessWidget {
  const ResizeBatchResultCard({
    super.key,
    required this.batchResult,
    required this.isExporting,
    required this.onSaveAll,
    required this.onShareAll,
    required this.onSaveItem,
    required this.onShareItem,
    required this.onResizeAnother,
  });

  final ImageBatchProcessingResult batchResult;
  final bool isExporting;
  final VoidCallback onSaveAll;
  final VoidCallback onShareAll;
  final ValueChanged<ImageProcessingResult> onSaveItem;
  final ValueChanged<ImageProcessingResult> onShareItem;
  final VoidCallback onResizeAnother;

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
              Text('Batch resize summary', style: theme.textTheme.titleMedium),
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
              _DimRow(
                label: 'Successful',
                value: '${batchResult.successCount}',
                valueColor: colors.success,
              ),
              _DimRow(
                label: 'Failed',
                value: '${batchResult.failureCount}',
                valueColor: batchResult.failureCount > 0
                    ? theme.colorScheme.error
                    : null,
              ),
              if (batchResult.successCount > 0) ...[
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
                label: 'Resize more images',
                svgIcon: AppIcons.refresh,
                isExpanded: true,
                onPressed: isExporting ? null : onResizeAnother,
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

class _DimRow extends StatelessWidget {
  const _DimRow({required this.label, required this.value, this.valueColor});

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
