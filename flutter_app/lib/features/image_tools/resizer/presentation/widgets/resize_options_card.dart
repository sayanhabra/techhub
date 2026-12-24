import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/compressor/domain/models/image_compressor_config.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/presentation/widgets/image_dimension_fields.dart';
import 'package:techhub_app/features/image_tools/resizer/domain/models/image_resize_mode.dart';
import 'package:techhub_app/features/image_tools/resizer/domain/models/image_resizer_config.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Width/height fields, aspect lock/stretch warning, reset-to-original, format, and quality.
class ResizeOptionsCard extends StatelessWidget {
  const ResizeOptionsCard({
    super.key,
    required this.config,
    required this.selectedImages,
    required this.widthController,
    required this.heightController,
    required this.onWidthChanged,
    required this.onHeightChanged,
    required this.onMaintainAspectRatioChanged,
    required this.onResetToOriginal,
    required this.onOutputFormatSelected,
    required this.onQualityChanged,
    required this.onStripMetadataChanged,
    this.isLocked = false,
  });

  final ImageResizerConfig config;
  final List<ImageFileModel> selectedImages;
  final TextEditingController widthController;
  final TextEditingController heightController;
  final ValueChanged<String> onWidthChanged;
  final ValueChanged<String> onHeightChanged;
  final ValueChanged<bool> onMaintainAspectRatioChanged;
  final VoidCallback onResetToOriginal;
  final ValueChanged<CompressorOutputFormatOption> onOutputFormatSelected;
  final ValueChanged<int> onQualityChanged;
  final ValueChanged<bool> onStripMetadataChanged;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final singleMeta = selectedImages.length == 1
        ? selectedImages.first.metadata
        : null;

    final resolvedFormats = selectedImages.isEmpty
        ? [config.outputFormat.resolveFor(ImageFormat.jpeg)]
        : selectedImages
              .map((f) => config.outputFormat.resolveFor(f.format))
              .toSet()
              .toList(growable: false);
    final supportsLossy = resolvedFormats.any(
      ImageResizerConfig.supportsLossyQuality,
    );
    final anyAlphaToJpeg =
        resolvedFormats.contains(ImageFormat.jpeg) &&
        selectedImages.any((f) => f.metadata?.hasTransparency == true);

    final showDimensionInputs =
        config.mode == ImageResizeToolMode.customDimensions;

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  showDimensionInputs
                      ? 'Dimensions & output'
                      : 'Output options',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              if (showDimensionInputs && singleMeta != null)
                TextButton(
                  onPressed: isLocked ? null : onResetToOriginal,
                  child: const Text('Reset to original'),
                ),
            ],
          ),
          if (showDimensionInputs) ...[
            const SizedBox(height: AppSpacing.xs),
            ImageDimensionFields(
              widthController: widthController,
              heightController: heightController,
              maintainAspectRatio: config.maintainAspectRatio,
              onMaintainAspectRatioChanged: onMaintainAspectRatioChanged,
              onWidthChanged: onWidthChanged,
              onHeightChanged: onHeightChanged,
              isLocked: isLocked,
              helperText:
                  selectedImages.length > 1 && config.maintainAspectRatio
                  ? 'Batch mode: each image fits inside these bounds keeping its own original aspect ratio.'
                  : null,
            ),
          ] else ...[
            const SizedBox(height: AppSpacing.xs),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: config.maintainAspectRatio,
              title: Text(
                'Maintain aspect ratio',
                style: theme.textTheme.bodyMedium,
              ),
              onChanged:
                  isLocked || config.mode == ImageResizeToolMode.percentage
                  ? null
                  : onMaintainAspectRatioChanged,
            ),
          ],
          if (!config.maintainAspectRatio &&
              config.mode != ImageResizeToolMode.percentage) ...[
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: colors.accent.withValues(alpha: 0.1),
                borderRadius: AppRadii.input,
                border: Border.all(color: colors.accent.withValues(alpha: 0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TechHubIcon(AppIcons.warning, size: 16, color: colors.accent),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Aspect ratio is unlocked. The image may appear stretched or squished if proportions differ from the original.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const Divider(height: AppSpacing.lg),
          Text(
            'Output format',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final option in CompressorOutputFormatOption.values)
                ChoiceChip(
                  label: Text(option.label),
                  selected: config.outputFormat == option,
                  onSelected: isLocked
                      ? null
                      : (_) => onOutputFormatSelected(option),
                ),
            ],
          ),
          if (anyAlphaToJpeg) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'JPEG does not support transparency. Transparent regions will be flattened onto white.',
              style: theme.textTheme.bodySmall?.copyWith(color: colors.accent),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Output quality (JPEG / WebP)',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: supportsLossy ? null : colors.textSecondary,
                ),
              ),
              Text(
                supportsLossy ? '${config.quality}%' : 'Lossless / N/A',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: supportsLossy
                      ? theme.colorScheme.primary
                      : colors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Slider.adaptive(
            value: config.quality.toDouble(),
            min: ImageResizerConfig.minQuality.toDouble(),
            max: ImageResizerConfig.maxQuality.toDouble(),
            divisions: 18,
            label: '${config.quality}%',
            onChanged: isLocked || !supportsLossy
                ? null
                : (v) => onQualityChanged(v.round()),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: config.stripMetadata,
            title: Text(
              'Strip EXIF metadata',
              style: theme.textTheme.bodyMedium,
            ),
            subtitle: Text(
              'Removes camera/location tags after orientation normalization.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            onChanged: isLocked ? null : onStripMetadataChanged,
          ),
        ],
      ),
    );
  }
}
