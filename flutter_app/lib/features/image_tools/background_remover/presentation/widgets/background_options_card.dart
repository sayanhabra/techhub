import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/background_remover/domain/models/background_removal_config.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';
import 'package:techhub_app/features/image_tools/presentation/widgets/image_format_selector.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Background replacement, edge smoothing, color picker, and export format controls.
class BackgroundOptionsCard extends StatelessWidget {
  const BackgroundOptionsCard({
    super.key,
    required this.config,
    required this.onModeSelected,
    required this.onColorSelected,
    required this.onPickBackgroundImage,
    required this.onEdgeSmoothingChanged,
    required this.onOutputFormatSelected,
    this.isLocked = false,
  });

  final BackgroundRemovalConfig config;
  final ValueChanged<BackgroundReplacementMode> onModeSelected;
  final ValueChanged<Color> onColorSelected;
  final VoidCallback onPickBackgroundImage;
  final ValueChanged<int> onEdgeSmoothingChanged;
  final ValueChanged<ImageFormat> onOutputFormatSelected;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Background replacement', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final mode in BackgroundReplacementMode.values)
                ChoiceChip(
                  label: Text(mode.label),
                  selected: config.mode == mode,
                  onSelected: isLocked ? null : (_) => onModeSelected(mode),
                ),
            ],
          ),
          if (config.mode == BackgroundReplacementMode.customColor) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Select background color',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final color in BackgroundRemovalConfig.presetColors)
                  InkWell(
                    onTap: isLocked ? null : () => onColorSelected(color),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: config.customColor == color
                              ? theme.colorScheme.primary
                              : colors.border,
                          width: config.customColor == color ? 3 : 1.2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (config.mode == BackgroundReplacementMode.backgroundImage) ...[
            const SizedBox(height: AppSpacing.sm),
            TechHubSecondaryButton(
              label: config.backgroundImagePath != null
                  ? 'Change background image'
                  : 'Pick background image',
              svgIcon: AppIcons.images,
              isExpanded: true,
              onPressed: isLocked ? null : onPickBackgroundImage,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Edge smoothing', style: theme.textTheme.bodyMedium),
              Text(
                config.edgeSmoothingRadius == 0
                    ? 'Off'
                    : '${config.edgeSmoothingRadius} px',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Slider.adaptive(
            value: config.edgeSmoothingRadius.toDouble(),
            min: BackgroundRemovalConfig.minEdgeSmoothing.toDouble(),
            max: BackgroundRemovalConfig.maxEdgeSmoothing.toDouble(),
            divisions: 3,
            label: '${config.edgeSmoothingRadius} px',
            onChanged: isLocked
                ? null
                : (v) => onEdgeSmoothingChanged(v.round()),
          ),
          const Divider(height: AppSpacing.md),
          ImageFormatSelector(
            label: 'Export format',
            selectedFormat: config.outputFormat,
            availableFormats: BackgroundRemovalConfig.supportedOutputFormats,
            showTransparencyWarning:
                config.mode == BackgroundReplacementMode.transparent,
            isLocked: isLocked,
            onSelected: onOutputFormatSelected,
          ),
          if (config.hasTransparencyFormatConflict) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'JPEG export requires an opaque background color (White, Custom color, or Image).',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
