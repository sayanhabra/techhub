import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/image_tools/editor/domain/enums/image_filter_type.dart';

/// Real preset filter chips powered by [ImageFilterType.adjustments].
class EditorFiltersPanel extends StatelessWidget {
  const EditorFiltersPanel({
    super.key,
    required this.selectedFilter,
    required this.onSelected,
    this.isLocked = false,
  });

  final ImageFilterType selectedFilter;
  final ValueChanged<ImageFilterType> onSelected;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Preset filters', style: theme.textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(
            'Each preset applies real adjustment values you can further tune in Adjust.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final filter in ImageFilterType.values)
                ChoiceChip(
                  label: Text(filter.label),
                  selected: selectedFilter == filter,
                  onSelected: isLocked ? null : (_) => onSelected(filter),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
