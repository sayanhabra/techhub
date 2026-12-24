import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_processing_result.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_file_size_formatter.dart';
import 'package:techhub_app/features/image_tools/presentation/widgets/image_preview_card.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Before/after visual preview and honest size comparison card for a compressed image.
class CompressionComparisonCard extends StatelessWidget {
  const CompressionComparisonCard({
    super.key,
    required this.result,
    required this.showOriginal,
    required this.onTogglePreview,
    required this.isKept,
    required this.isExporting,
    required this.onSave,
    required this.onShare,
    required this.onKeep,
    required this.onDiscard,
    required this.onCompressAnother,
  });

  final ImageProcessingResult result;
  final bool showOriginal;
  final ValueChanged<bool> onTogglePreview;
  final bool isKept;
  final bool isExporting;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final VoidCallback onKeep;
  final VoidCallback onDiscard;
  final VoidCallback onCompressAnother;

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
                    'Compression failed',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              result.errorMessage ?? 'Unable to compress this image.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            TechHubSecondaryButton(
              label: 'Compress another image',
              svgIcon: AppIcons.refresh,
              isExpanded: true,
              onPressed: onCompressAnother,
            ),
          ],
        ),
      );
    }

    final outputBytes = result.outputSizeBytes ?? 0;
    final originalBytes = result.originalSizeBytes;
    final isLargerOrEqual = outputBytes >= originalBytes;
    final savedBytes = originalBytes - outputBytes;
    final reductionPct = ImageFileSizeFormatter.calculateSavingsPercentage(
      originalBytes: originalBytes,
      outputBytes: outputBytes,
    );

    final previewPath = showOriginal
        ? result.originalFile.filePath
        : outputFile.filePath;
    final previewBadge = showOriginal ? 'Original' : 'Compressed';
    final previewCaption = showOriginal
        ? '${result.originalFile.fileName} • ${ImageFileSizeFormatter.formatBytes(originalBytes)}'
        : '${outputFile.fileName} • ${ImageFileSizeFormatter.formatBytes(outputBytes)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment<bool>(
              value: false,
              label: Text('Compressed'),
              icon: Icon(Icons.compress_rounded, size: 18),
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
          badgeText: previewBadge,
          caption: previewCaption,
          height: 240,
        ),
        const SizedBox(height: AppSpacing.md),
        TechHubCard(
          borderColor: isLargerOrEqual
              ? colors.accent.withValues(alpha: 0.45)
              : colors.success.withValues(alpha: 0.45),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  TechHubIcon(
                    isLargerOrEqual ? AppIcons.warning : AppIcons.success,
                    size: 20,
                    color: isLargerOrEqual ? colors.accent : colors.success,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      isLargerOrEqual
                          ? 'Output is not smaller'
                          : 'Compression complete',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              _ComparisonRow(
                label: 'Original size',
                value: ImageFileSizeFormatter.formatBytes(originalBytes),
              ),
              _ComparisonRow(
                label: 'Output size',
                value: ImageFileSizeFormatter.formatBytes(outputBytes),
              ),
              if (!isLargerOrEqual)
                _ComparisonRow(
                  label: 'Size reduction',
                  value:
                      '${ImageFileSizeFormatter.formatPercentage(reductionPct)} '
                      '(${ImageFileSizeFormatter.formatDelta(savedBytes)})',
                  valueColor: colors.success,
                )
              else
                _ComparisonRow(
                  label: 'Size change',
                  value: outputBytes == originalBytes
                      ? 'No change (0 B)'
                      : 'Larger by ${ImageFileSizeFormatter.formatBytes(outputBytes - originalBytes)}',
                  valueColor: colors.accent,
                ),
              if (result.originalDimensions != null)
                _ComparisonRow(
                  label: 'Original dimensions',
                  value: result.originalDimensions!.formatted,
                ),
              if (result.outputDimensions != null)
                _ComparisonRow(
                  label: 'Output dimensions',
                  value: result.outputDimensions!.formatted,
                ),
              _ComparisonRow(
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
              if (isLargerOrEqual && !isKept) ...[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: colors.accent.withValues(alpha: 0.1),
                    borderRadius: AppRadii.input,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'This output is not smaller than your original image (common for already-compressed photos or lossless PNG). Keep it anyway or discard it safely.',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          Expanded(
                            child: TechHubSecondaryButton(
                              label: 'Discard',
                              svgIcon: AppIcons.delete,
                              isExpanded: true,
                              onPressed: isExporting ? null : onDiscard,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: TechHubPrimaryButton(
                              label: 'Keep anyway',
                              svgIcon: AppIcons.success,
                              isExpanded: true,
                              onPressed: isExporting ? null : onKeep,
                            ),
                          ),
                        ],
                      ),
                    ],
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
                label: 'Compress another image',
                svgIcon: AppIcons.refresh,
                isExpanded: true,
                onPressed: isExporting ? null : onCompressAnother,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({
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
