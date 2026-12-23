import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/pdf_tools/core/models/pdf_page_model.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/data/pdf_to_images_service.dart';
import 'package:techhub_app/features/pdf_tools/pdf_to_images/domain/models/pdf_to_images_config.dart';

/// Format, DPI (with pixel dimension calculation), quality, and background controls.
class PdfImageSettings extends StatelessWidget {
  const PdfImageSettings({
    super.key,
    required this.config,
    required this.referencePage,
    required this.isLocked,
    required this.onChanged,
  });

  final PdfToImagesConfig config;
  final PdfPageModel? referencePage;
  final bool isLocked;
  final ValueChanged<PdfToImagesConfig> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final expectedSize = referencePage != null
        ? config.expectedPixelSize(referencePage!.width, referencePage!.height)
        : null;
    final exceedsMemoryGuard =
        expectedSize != null &&
        (expectedSize.width * expectedSize.height) >
            PdfToImagesService.maxSinglePagePixels;

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Image Output Settings', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Output Format',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final entry in const [
                (PdfToImagesFormat.png, 'PNG (Lossless)'),
                (PdfToImagesFormat.jpeg, 'JPEG'),
                (PdfToImagesFormat.webp, 'WebP'),
              ])
                ChoiceChip(
                  label: Text(entry.$2),
                  selected: config.format == entry.$1,
                  onSelected: isLocked
                      ? null
                      : (_) => onChanged(config.copyWith(format: entry.$1)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Resolution (DPI)',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final preset in PdfDpiPreset.values)
                ChoiceChip(
                  label: Text(preset.label),
                  selected: config.dpiPreset == preset,
                  onSelected: isLocked
                      ? null
                      : (_) => onChanged(config.copyWith(dpiPreset: preset)),
                ),
            ],
          ),
          if (expectedSize != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Expected page output: ~${expectedSize.width} × ${expectedSize.height} px',
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (exceedsMemoryGuard) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Warning: Selected DPI exceeds safe memory bounds for this page size. Choose a lower DPI to avoid render failure.',
              style: theme.textTheme.bodySmall?.copyWith(color: colors.accent),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          if (config.usesLossyQuality) ...[
            Text(
              '${config.formatLabel} Quality',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final preset in PdfJpegQualityPreset.values)
                  ChoiceChip(
                    label: Text(preset.label),
                    selected: config.qualityPreset == preset,
                    onSelected: isLocked
                        ? null
                        : (_) =>
                              onChanged(config.copyWith(qualityPreset: preset)),
                  ),
              ],
            ),
          ] else ...[
            Text(
              'PNG uses lossless compression; JPEG quality settings do not apply.',
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Text(
            'Page Background',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              ChoiceChip(
                label: const Text('White Background'),
                selected:
                    config.effectiveBackground == PdfPageBackgroundOption.white,
                onSelected: isLocked
                    ? null
                    : (_) => onChanged(
                        config.copyWith(
                          background: PdfPageBackgroundOption.white,
                        ),
                      ),
              ),
              if (config.supportsTransparency)
                ChoiceChip(
                  label: const Text('Transparent'),
                  selected:
                      config.background == PdfPageBackgroundOption.transparent,
                  onSelected: isLocked
                      ? null
                      : (_) => onChanged(
                          config.copyWith(
                            background: PdfPageBackgroundOption.transparent,
                          ),
                        ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
