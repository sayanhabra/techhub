import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compression_preset.dart';
import 'package:techhub_app/features/pdf_tools/compress_pdf/domain/models/compress_pdf_config.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Selectable Low / Medium (Recommended) / High PDF compression preset cards.
class CompressionQualitySelector extends StatelessWidget {
  const CompressionQualitySelector({
    super.key,
    required this.selectedPreset,
    required this.isLocked,
    required this.onSelected,
    this.customTargetSizeBytes,
    this.customTargetSizeUnit = PdfTargetSizeUnit.mb,
    this.onCustomTargetChanged,
    this.onCustomTargetUnitChanged,
  });

  final CompressionPreset selectedPreset;
  final bool isLocked;
  final ValueChanged<CompressionPreset> onSelected;
  final int? customTargetSizeBytes;
  final PdfTargetSizeUnit customTargetSizeUnit;
  final ValueChanged<int?>? onCustomTargetChanged;
  final ValueChanged<PdfTargetSizeUnit>? onCustomTargetUnitChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final l10n = AppLocalizations.of(context);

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
          if (selectedPreset == CompressionPreset.custom) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.compressionCustomTargetLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    enabled: !isLocked,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      hintText: l10n.compressionCustomTargetHint,
                      isDense: true,
                    ),
                    onChanged: (value) {
                      final parsed = num.tryParse(value.trim());
                      if (parsed == null) {
                        onCustomTargetChanged?.call(null);
                        return;
                      }
                      final bytes = customTargetSizeUnit == PdfTargetSizeUnit.mb
                          ? (parsed * 1024 * 1024).round()
                          : (parsed * 1024).round();
                      onCustomTargetChanged?.call(bytes);
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: SegmentedButton<PdfTargetSizeUnit>(
                    segments: const [
                      ButtonSegment(
                        value: PdfTargetSizeUnit.kb,
                        label: Text('KB'),
                      ),
                      ButtonSegment(
                        value: PdfTargetSizeUnit.mb,
                        label: Text('MB'),
                      ),
                    ],
                    selected: {customTargetSizeUnit},
                    onSelectionChanged: isLocked
                        ? null
                        : (values) =>
                              onCustomTargetUnitChanged?.call(values.first),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final preset in <({String label, int bytes})>[
                  (label: '100 KB', bytes: 100 * 1024),
                  (label: '200 KB', bytes: 200 * 1024),
                  (label: '500 KB', bytes: 500 * 1024),
                  (label: '1 MB', bytes: 1024 * 1024),
                  (label: '2 MB', bytes: 2 * 1024 * 1024),
                ])
                  ActionChip(
                    label: Text(preset.label),
                    onPressed: isLocked
                        ? null
                        : () => onCustomTargetChanged?.call(preset.bytes),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Targets below 10 KB are rejected. The target must be smaller than the original PDF.',
              style: theme.textTheme.bodySmall,
            ),
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: colors.accent.withValues(alpha: 0.12),
                borderRadius: AppRadii.input,
              ),
              child: Text(
                l10n.compressionCustomTargetWarning,
                style: theme.textTheme.bodySmall,
              ),
            ),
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
                      'High compression reduces photo sharpness (72 DPI, 40 JPEG quality). Selectable text and vectors remain in the PDF.',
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
