import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compression_preset.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Selectable Low / Medium (Recommended) / High PDF compression preset cards.
class CompressionQualitySelector extends StatelessWidget {
  const CompressionQualitySelector({
    super.key,
    required this.selectedPreset,
    required this.isLocked,
    required this.onSelected,
  });

  final CompressionPreset selectedPreset;
  final bool isLocked;
  final ValueChanged<CompressionPreset> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Compression Quality', style: theme.textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(
            'Results depend on PDF contents (scanned photos shrink more than plain text PDFs).',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final preset in CompressionPreset.values) ...[
            _PresetTile(
              preset: preset,
              isSelected: selectedPreset == preset,
              isLocked: isLocked,
              onTap: () => onSelected(preset),
            ),
            if (preset != CompressionPreset.values.last)
              const SizedBox(height: AppSpacing.xs),
          ],
          if (selectedPreset == CompressionPreset.high) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: colors.accent.withValues(alpha: 0.12),
                borderRadius: AppRadii.input,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TechHubIcon(AppIcons.warning, size: 16, color: colors.accent),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'High compression reduces photo sharpness (96 DPI, Low JPEG). Selectable text and vectors remain crisp.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PresetTile extends StatelessWidget {
  const _PresetTile({
    required this.preset,
    required this.isSelected,
    required this.isLocked,
    required this.onTap,
  });

  final CompressionPreset preset;
  final bool isSelected;
  final bool isLocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final isRecommended = preset == CompressionPreset.medium;

    return InkWell(
      onTap: isLocked ? null : onTap,
      borderRadius: AppRadii.input,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.08)
              : colors.surfaceVariant,
          borderRadius: AppRadii.input,
          border: Border.all(
            color: isSelected ? theme.colorScheme.primary : colors.border,
            width: isSelected ? 1.8 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 20,
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          preset.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isRecommended
                              ? theme.colorScheme.primary.withValues(
                                  alpha: 0.14,
                                )
                              : colors.border.withValues(alpha: 0.35),
                          borderRadius: AppRadii.chip,
                        ),
                        child: Text(
                          preset.badgeLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isRecommended
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    preset.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
