import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/techhub_card.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Reusable category tile with icon container, title, tool count, and selection state.
class TechHubCategoryCard extends StatelessWidget {
  const TechHubCategoryCard({
    super.key,
    required this.title,
    required this.countLabel,
    required this.icon,
    required this.accentColor,
    required this.onTap,
    this.svgIcon,
    this.selectedSvgIcon,
    this.isSelected = false,
  });

  final String title;
  final String countLabel;
  final IconData icon;
  final String? svgIcon;
  final String? selectedSvgIcon;
  final Color accentColor;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedBg = theme.colorScheme.primary.withValues(alpha: 0.08);
    final resolvedSvg = isSelected ? (selectedSvgIcon ?? svgIcon) : svgIcon;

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
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              borderRadius: AppRadii.button,
            ),
            child: resolvedSvg != null
                ? TechHubIcon(resolvedSvg, color: accentColor, size: 22)
                : Icon(icon, color: accentColor, size: 22),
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
