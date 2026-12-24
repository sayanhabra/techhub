import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/features/image_tools/presentation/utils/image_quality_presets.dart';

/// Reusable quality preset selector with fine-grained slider (`minQuality..maxQuality`).
class ImageQualitySelector extends StatelessWidget {
  const ImageQualitySelector({
    super.key,
    required this.selectedPreset,
    required this.quality,
    required this.onPresetSelected,
    required this.onQualityChanged,
    this.minQuality = 10,
    this.maxQuality = 100,
    this.label = 'Quality',
    this.isLocked = false,
  });

  final ImageQualityPreset selectedPreset;
  final int quality;
  final ValueChanged<ImageQualityPreset> onPresetSelected;
  final ValueChanged<int> onQualityChanged;
  final int minQuality;
  final int maxQuality;
  final String label;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final safeQuality = quality.clamp(minQuality, maxQuality);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final preset in ImageQualityPreset.values)
              ChoiceChip(
                label: Text(preset.label),
                selected: selectedPreset == preset,
                onSelected: isLocked ? null : (_) => onPresetSelected(preset),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                selectedPreset.description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              '$safeQuality%',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        Slider.adaptive(
          value: safeQuality.toDouble(),
          min: minQuality.toDouble(),
          max: maxQuality.toDouble(),
          divisions: (maxQuality - minQuality).clamp(1, 90),
          label: '$safeQuality%',
          onChanged: isLocked ? null : (v) => onQualityChanged(v.round()),
        ),
      ],
    );
  }
}
