import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/features/image_tools/domain/enums/image_format.dart';

/// Reusable chip selector for choosing an image output format with honest capability display.
class ImageFormatSelector extends StatelessWidget {
  const ImageFormatSelector({
    super.key,
    required this.selectedFormat,
    required this.onSelected,
    this.availableFormats,
    this.label = 'Output format',
    this.isLocked = false,
    this.showTransparencyWarning = false,
  });

  final ImageFormat selectedFormat;
  final ValueChanged<ImageFormat> onSelected;
  final List<ImageFormat>? availableFormats;
  final String label;
  final bool isLocked;
  final bool showTransparencyWarning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final formats = availableFormats ?? ImageFormat.supportedOutputFormats;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
            for (final format in formats)
              ChoiceChip(
                label: Text(
                  format.canEncode ? format.label : '${format.label} (N/A)',
                ),
                selected: selectedFormat == format,
                onSelected: isLocked || !format.canEncode
                    ? null
                    : (_) => onSelected(format),
              ),
          ],
        ),
        if (showTransparencyWarning &&
            !selectedFormat.supportsTransparency) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${selectedFormat.label} does not support transparency. Transparent pixels will be flattened.',
            style: theme.textTheme.bodySmall?.copyWith(color: colors.accent),
          ),
        ],
      ],
    );
  }
}
