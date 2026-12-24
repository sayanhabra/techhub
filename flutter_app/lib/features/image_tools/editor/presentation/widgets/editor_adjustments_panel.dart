import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/editor/domain/models/image_adjustment_model.dart';

/// Real adjustment sliders matching the exact [ImageAdjustmentModel] pipeline.
class EditorAdjustmentsPanel extends StatelessWidget {
  const EditorAdjustmentsPanel({
    super.key,
    required this.adjustments,
    required this.onChangeStart,
    required this.onChanged,
    required this.onToggleGrayscale,
    required this.onToggleSepia,
    this.isLocked = false,
  });

  final ImageAdjustmentModel adjustments;
  final VoidCallback onChangeStart;
  final ValueChanged<ImageAdjustmentModel> onChanged;
  final ValueChanged<bool> onToggleGrayscale;
  final ValueChanged<bool> onToggleSepia;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AdjSlider(
            label: 'Brightness',
            value: adjustments.brightness,
            min: -1.0,
            max: 1.0,
            valueLabel: _signedPercent(adjustments.brightness),
            isLocked: isLocked,
            onChangeStart: onChangeStart,
            onChanged: (v) => onChanged(adjustments.copyWith(brightness: v)),
          ),
          _AdjSlider(
            label: 'Contrast',
            value: adjustments.contrast,
            min: -1.0,
            max: 1.0,
            valueLabel: _signedPercent(adjustments.contrast),
            isLocked: isLocked,
            onChangeStart: onChangeStart,
            onChanged: (v) => onChanged(adjustments.copyWith(contrast: v)),
          ),
          _AdjSlider(
            label: 'Saturation',
            value: adjustments.saturation,
            min: -1.0,
            max: 1.0,
            valueLabel: _signedPercent(adjustments.saturation),
            isLocked: isLocked,
            onChangeStart: onChangeStart,
            onChanged: (v) => onChanged(adjustments.copyWith(saturation: v)),
          ),
          _AdjSlider(
            label: 'Exposure',
            value: adjustments.exposure,
            min: -1.0,
            max: 1.0,
            valueLabel:
                '${adjustments.exposure >= 0 ? '+' : ''}${adjustments.exposure.toStringAsFixed(2)} EV',
            isLocked: isLocked,
            onChangeStart: onChangeStart,
            onChanged: (v) => onChanged(adjustments.copyWith(exposure: v)),
          ),
          _AdjSlider(
            label: 'Warmth',
            value: adjustments.warmth,
            min: -1.0,
            max: 1.0,
            valueLabel: _signedPercent(adjustments.warmth),
            isLocked: isLocked,
            onChangeStart: onChangeStart,
            onChanged: (v) => onChanged(adjustments.copyWith(warmth: v)),
          ),
          _AdjSlider(
            label: 'Blur',
            value: adjustments.blur.toDouble(),
            min: 0,
            max: ImageAdjustmentModel.maxBlur.toDouble(),
            divisions: ImageAdjustmentModel.maxBlur,
            valueLabel: '${adjustments.blur} px',
            isLocked: isLocked,
            onChangeStart: onChangeStart,
            onChanged: (v) => onChanged(adjustments.copyWith(blur: v.round())),
          ),
          _AdjSlider(
            label: 'Sharpen',
            value: adjustments.sharpen,
            min: 0,
            max: 1.0,
            valueLabel: '${(adjustments.sharpen * 100).round()}%',
            isLocked: isLocked,
            onChangeStart: onChangeStart,
            onChanged: (v) => onChanged(adjustments.copyWith(sharpen: v)),
          ),
          _AdjSlider(
            label: 'Vignette',
            value: adjustments.vignette,
            min: 0,
            max: 1.0,
            valueLabel: '${(adjustments.vignette * 100).round()}%',
            isLocked: isLocked,
            onChangeStart: onChangeStart,
            onChanged: (v) => onChanged(adjustments.copyWith(vignette: v)),
          ),
          const Divider(height: AppSpacing.md),
          Text(
            'Color tones',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              FilterChip(
                label: const Text('Grayscale'),
                selected: adjustments.grayscale,
                onSelected: isLocked ? null : onToggleGrayscale,
              ),
              FilterChip(
                label: const Text('Sepia'),
                selected: adjustments.sepia,
                onSelected: isLocked ? null : onToggleSepia,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _signedPercent(double v) {
    final pct = (v * 100).round();
    return pct > 0 ? '+$pct%' : '$pct%';
  }
}

class _AdjSlider extends StatelessWidget {
  const _AdjSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.valueLabel,
    required this.onChangeStart,
    required this.onChanged,
    this.divisions = 40,
    this.isLocked = false,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final String valueLabel;
  final VoidCallback onChangeStart;
  final ValueChanged<double> onChanged;
  final int divisions;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: theme.textTheme.bodySmall),
            Text(
              valueLabel,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        Slider.adaptive(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          onChangeStart: isLocked ? null : (_) => onChangeStart(),
          onChanged: isLocked ? null : onChanged,
        ),
      ],
    );
  }
}
