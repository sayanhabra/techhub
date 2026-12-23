import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Multi-image selection header card displaying Add Images, Clear All, and queue count.
class ImageSelectionArea extends StatelessWidget {
  const ImageSelectionArea({
    super.key,
    required this.selectedCount,
    required this.isBusy,
    required this.onAddImages,
    required this.onClearAll,
  });

  final int selectedCount;
  final bool isBusy;
  final VoidCallback onAddImages;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Select Images', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      'JPG, PNG, and WebP supported locally on device',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (selectedCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: AppRadii.chip,
                  ),
                  child: Text(
                    '$selectedCount ${selectedCount == 1 ? 'image' : 'images'}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TechHubSecondaryButton(
                  label: 'Add Images',
                  svgIcon: AppIcons.images,
                  isExpanded: true,
                  onPressed: isBusy ? null : onAddImages,
                ),
              ),
              if (selectedCount > 0) ...[
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton(
                    onPressed: isBusy ? null : onClearAll,
                    child: const Text('Clear All'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
