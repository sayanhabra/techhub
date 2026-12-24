import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/resizer/domain/models/image_resize_mode.dart';
import 'package:techhub_app/features/image_tools/resizer/domain/models/image_resize_preset.dart';
import 'package:techhub_app/features/image_tools/resizer/domain/models/image_resizer_config.dart';

/// Mode selector covering Custom Dimensions, Percentage Scaling, and Reference Presets.
class ResizeModeSelector extends StatelessWidget {
  const ResizeModeSelector({
    super.key,
    required this.config,
    required this.percentageController,
    required this.onModeChanged,
    required this.onPercentageSelected,
    required this.onPresetSelected,
    this.isLocked = false,
  });

  final ImageResizerConfig config;
  final TextEditingController percentageController;
  final ValueChanged<ImageResizeToolMode> onModeChanged;
  final ValueChanged<double> onPercentageSelected;
  final ValueChanged<ImageResizePreset> onPresetSelected;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Resize mode', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<ImageResizeToolMode>(
            segments: [
              for (final mode in ImageResizeToolMode.values)
                ButtonSegment<ImageResizeToolMode>(
                  value: mode,
                  label: Text(mode.label),
                ),
            ],
            selected: {config.mode},
            onSelectionChanged: isLocked
                ? null
                : (selection) => onModeChanged(selection.first),
          ),
          if (config.mode == ImageResizeToolMode.percentage) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              'Scale percentage',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final pct in ImageResizerConfig.quickPercentages)
                  ChoiceChip(
                    label: Text('$pct%'),
                    selected: config.percentage.round() == pct,
                    onSelected: isLocked
                        ? null
                        : (_) => onPercentageSelected(pct.toDouble()),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            TechHubTextField(
              controller: percentageController,
              label: 'Custom scale (%)',
              hintText: '5 to 400',
              enabled: !isLocked,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Values above 100% upscale images using bicubic interpolation. Excessive total pixels (>50 MP) are blocked for memory safety.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
          if (config.mode == ImageResizeToolMode.preset) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              'Reference dimensions (platforms may change specifications over time)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final preset in ImageResizePreset.values)
                  _PresetChipTile(
                    preset: preset,
                    isSelected: config.preset == preset,
                    isLocked: isLocked,
                    onTap: () => onPresetSelected(preset),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PresetChipTile extends StatelessWidget {
  const _PresetChipTile({
    required this.preset,
    required this.isSelected,
    required this.isLocked,
    required this.onTap,
  });

  final ImageResizePreset preset;
  final bool isSelected;
  final bool isLocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return InkWell(
      onTap: isLocked ? null : onTap,
      borderRadius: AppRadii.input,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.1)
              : colors.surfaceVariant,
          borderRadius: AppRadii.input,
          border: Border.all(
            color: isSelected ? theme.colorScheme.primary : colors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              preset.label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected ? theme.colorScheme.primary : null,
              ),
            ),
            Text(
              preset.dimensionLabel,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
