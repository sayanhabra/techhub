import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/converter/domain/models/image_background_color.dart';
import 'package:techhub_app/features/image_tools/converter/domain/models/image_conversion_matrix.dart';
import 'package:techhub_app/features/image_tools/converter/domain/models/image_converter_config.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/domain/models/image_file_model.dart';
import 'package:techhub_app/features/image_tools/presentation/widgets/image_format_selector.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Capability-driven output format, quality, and transparency background options.
class ConversionOptionsCard extends StatelessWidget {
  const ConversionOptionsCard({
    super.key,
    required this.config,
    required this.selectedImages,
    required this.onOutputFormatSelected,
    required this.onQualityChanged,
    required this.onBackgroundColorSelected,
    required this.onStripMetadataChanged,
    this.isLocked = false,
  });

  final ImageConverterConfig config;
  final List<ImageFileModel> selectedImages;
  final ValueChanged<ImageFormat> onOutputFormatSelected;
  final ValueChanged<int> onQualityChanged;
  final ValueChanged<ImageBackgroundColorPreset> onBackgroundColorSelected;
  final ValueChanged<bool> onStripMetadataChanged;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final supportsLossy = ImageConversionMatrix.supportsLossyQuality(
      config.outputFormat,
    );

    final needsBackgroundColor = selectedImages.any(
      (f) => ImageConversionMatrix.mayLoseTransparency(
        source: f.format,
        target: config.outputFormat,
        hasDetectedAlpha: f.metadata?.hasTransparency,
      ),
    );

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Conversion options', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          ImageFormatSelector(
            label: 'Target format',
            selectedFormat: config.outputFormat,
            availableFormats: ImageConversionMatrix.supportedOutputFormats,
            isLocked: isLocked,
            onSelected: onOutputFormatSelected,
          ),
          if (config.outputFormat == ImageFormat.bmp) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'BMP is an uncompressed format and usually creates significantly larger files than JPEG, PNG, or WebP.',
              style: theme.textTheme.bodySmall?.copyWith(color: colors.accent),
            ),
          ],
          if (config.outputFormat == ImageFormat.png) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'PNG is lossless and preserves transparency. Lossy quality scaling does not apply.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
          if (needsBackgroundColor) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: colors.accent.withValues(alpha: 0.1),
                borderRadius: AppRadii.input,
                border: Border.all(
                  color: colors.accent.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TechHubIcon(
                        AppIcons.warning,
                        size: 16,
                        color: colors.accent,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          '${config.outputFormat.label} does not support transparency. Choose a background color (defaults to White).',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final preset in ImageBackgroundColorPreset.values)
                        ChoiceChip(
                          avatar: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: preset.color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: colors.border,
                                width: 1.2,
                              ),
                            ),
                          ),
                          label: Text(preset.label),
                          selected: config.backgroundColor == preset,
                          onSelected: isLocked
                              ? null
                              : (_) => onBackgroundColorSelected(preset),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Quality (JPEG / WebP)',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: supportsLossy ? null : colors.textSecondary,
                ),
              ),
              Text(
                supportsLossy ? '${config.quality}%' : 'N/A',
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
            min: ImageConverterConfig.minQuality.toDouble(),
            max: ImageConverterConfig.maxQuality.toDouble(),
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
