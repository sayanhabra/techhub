import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/techhub_card.dart';

/// Reusable category tile with icon container, title, tool count, and selection state.
class TechHubCategoryCard extends StatelessWidget {
  const TechHubCategoryCard({
    super.key,
    required this.title,
    required this.countLabel,
    required this.icon,
    required this.accentColor,
    required this.onTap,
    this.isSelected = false,
  });

  final String title;
  final String countLabel;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedBg = theme.colorScheme.primary.withValues(alpha: 0.08);

    return TechHubCard(
      onTap: onTap,
      backgroundColor: isSelected ? selectedBg : null,
      borderColor: isSelected ? theme.colorScheme.primary : null,
      padding: const EdgeInsets.all(AppSpacing.md),
      semanticLabel: '$title, $countLabel',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              borderRadius: AppRadii.button,
            ),
            child: Icon(icon, color: accentColor, size: 22),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            title,
            style: theme.textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            countLabel,
            style: theme.textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
