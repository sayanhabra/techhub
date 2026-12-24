import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compress_pdf_result_model.dart';
import 'package:techhub_app/features/pdf_tools/utils/pdf_size_utils.dart';
import 'package:techhub_app/features/tools/presentation/widgets/tool_common_widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Visual byte-size comparison widget displaying actual original vs compressed sizes.
class CompressionComparisonCard extends StatelessWidget {
  const CompressionComparisonCard({super.key, required this.result});

  final CompressPdfResultModel result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final l10n = AppLocalizations.of(context);
    final orig = result.originalSizeBytes;
    final comp = result.compressedSizeBytes;
    final ratio = orig > 0 ? (comp / orig).clamp(0.0, 1.0) : 1.0;

    final pct = result.reductionPercentage;
    final savingsText = result.savingsBytes >= 0
        ? '${PdfSizeUtils.formatBytes(result.savingsBytes)} (${pct.toStringAsFixed(1)}%)'
        : '+${PdfSizeUtils.formatBytes(result.savingsBytes.abs())} (+${pct.abs().toStringAsFixed(1)}%)';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: AppRadii.input,
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Original Size',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      PdfSizeUtils.formatBytes(orig),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Compressed Size',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      PdfSizeUtils.formatBytes(comp),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: result.isLargerOrUnchanged
                            ? colors.accent
                            : colors.success,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: AppRadii.chip,
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: colors.border.withValues(alpha: 0.4),
              valueColor: AlwaysStoppedAnimation<Color>(
                result.isLargerOrUnchanged ? colors.accent : colors.success,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ToolMetricRow(
            label: result.isLargerOrUnchanged ? 'Size Change' : 'Space Saved',
            value: savingsText,
            highlight: !result.isLargerOrUnchanged,
          ),
          ToolMetricRow(label: 'Preset', value: result.preset.title),
          if (result.targetSizeBytes != null)
            ToolMetricRow(
              label: 'Target Size',
              value: PdfSizeUtils.formatBytes(result.targetSizeBytes!),
            ),
          if (result.targetSizeBytes != null)
            ToolMetricRow(
              label: 'Target Status',
              value: result.targetAchieved
                  ? l10n.compressionTargetStatusAchieved
                  : l10n.compressionTargetStatusNotAchieved,
              highlight: result.targetAchieved,
            ),
          ToolMetricRow(
            label: 'Embedded Images',
            value:
                '${result.imagesOptimizedCount} / ${result.imagesInspectedCount} optimized',
          ),
          if (result.transparentImagesSkipped > 0)
            ToolMetricRow(
              label: 'Transparent Skipped',
              value: '${result.transparentImagesSkipped} preserved',
            ),
          if (result.durationMs > 0)
            ToolMetricRow(
              label: 'Duration',
              value: '${(result.durationMs / 1000).toStringAsFixed(1)} s',
            ),
        ],
      ),
    );
  }
}
