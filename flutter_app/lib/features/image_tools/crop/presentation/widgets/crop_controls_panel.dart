import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/crop_aspect_ratio_preset.dart';
import 'package:techhub_app/features/image_tools/crop/domain/models/image_crop_config.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/presentation/widgets/image_format_selector.dart';

/// Aspect ratio, rotation, flip, reset, output format, and quality controls.
class CropControlsPanel extends StatelessWidget {
  const CropControlsPanel({
    super.key,
    required this.config,
    required this.customRatioWController,
    required this.customRatioHController,
    required this.hasSourceAlpha,
    required this.onAspectPresetSelected,
    required this.onApplyCustomRatio,
    required this.onRotateClockwise,
    required this.onRotateAnticlockwise,
    required this.onFlipHorizontal,
    required this.onFlipVertical,
    required this.onResetTransformations,
    required this.onOutputFormatSelected,
    required this.onQualityChanged,
    required this.onStripMetadataChanged,
    this.isLocked = false,
  });

  final ImageCropConfig config;
  final TextEditingController customRatioWController;
  final TextEditingController customRatioHController;
  final bool hasSourceAlpha;
  final ValueChanged<CropAspectRatioPreset> onAspectPresetSelected;
  final VoidCallback onApplyCustomRatio;
  final VoidCallback onRotateClockwise;
  final VoidCallback onRotateAnticlockwise;
  final VoidCallback onFlipHorizontal;
  final VoidCallback onFlipVertical;
  final VoidCallback onResetTransformations;
  final ValueChanged<ImageFormat> onOutputFormatSelected;
  final ValueChanged<int> onQualityChanged;
  final ValueChanged<bool> onStripMetadataChanged;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final supportsLossy = ImageCropConfig.supportsLossyQuality(
      config.outputFormat,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Rotate & flip',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    '${config.rotationDegreesCw}°',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.rotate_left_rounded, size: 18),
                    label: const Text('Rotate left'),
                    onPressed: isLocked ? null : onRotateAnticlockwise,
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.rotate_right_rounded, size: 18),
                    label: const Text('Rotate right'),
                    onPressed: isLocked ? null : onRotateClockwise,
                  ),
                  FilterChip(
                    avatar: const Icon(Icons.flip_rounded, size: 18),
                    label: const Text('Flip H'),
                    selected: config.flipHorizontal,
                    onSelected: isLocked ? null : (_) => onFlipHorizontal(),
                  ),
                  FilterChip(
                    avatar: const Icon(
                      Icons.flip_camera_android_rounded,
                      size: 18,
                    ),
                    label: const Text('Flip V'),
                    selected: config.flipVertical,
                    onSelected: isLocked ? null : (_) => onFlipVertical(),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.restore_rounded, size: 18),
                    label: const Text('Reset'),
                    onPressed: isLocked || !config.hasTransformations
                        ? null
                        : onResetTransformations,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Aspect ratio', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final preset in CropAspectRatioPreset.values)
                    ChoiceChip(
                      label: Text(preset.label),
                      selected: config.aspectPreset == preset,
                      onSelected: isLocked
                          ? null
                          : (_) => onAspectPresetSelected(preset),
                    ),
                ],
              ),
              if (config.aspectPreset == CropAspectRatioPreset.custom) ...[
                const SizedBox(height: AppSpacing.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TechHubTextField(
                        controller: customRatioWController,
                        label: 'Ratio W',
                        hintText: '16',
                        enabled: !isLocked,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: TechHubTextField(
                        controller: customRatioHController,
                        label: 'Ratio H',
                        hintText: '9',
                        enabled: !isLocked,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    FilledButton(
                      onPressed: isLocked ? null : onApplyCustomRatio,
                      child: const Text('Set'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Output settings', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              ImageFormatSelector(
                label: 'Output format',
                selectedFormat: config.outputFormat,
                availableFormats: ImageCropConfig.supportedOutputFormats,
                showTransparencyWarning: hasSourceAlpha,
                isLocked: isLocked,
                onSelected: onOutputFormatSelected,
              ),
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
                    supportsLossy ? '${config.quality}%' : 'Lossless',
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
                min: ImageCropConfig.minQuality.toDouble(),
                max: ImageCropConfig.maxQuality.toDouble(),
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
        ),
      ],
    );
  }
}
