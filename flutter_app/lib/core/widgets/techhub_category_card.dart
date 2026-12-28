import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/techhub_card.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Reusable category tile with icon container, title, optional tool count, and selection state.
class TechHubCategoryCard extends StatelessWidget {
  const TechHubCategoryCard({
    super.key,
    required this.title,
    this.countLabel,
    required this.icon,
    required this.accentColor,
    required this.onTap,
    this.svgIcon,
    this.selectedSvgIcon,
    this.isSelected = false,
  });

  final String title;
  final String? countLabel;
  final IconData icon;
  final String? svgIcon;
  final String? selectedSvgIcon;
  final Color accentColor;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final brightness = theme.brightness;
    final selectedBg = theme.colorScheme.primary.withValues(
      alpha: brightness == Brightness.dark ? 0.16 : 0.08,
    );
    final resolvedSvg = isSelected ? (selectedSvgIcon ?? svgIcon) : svgIcon;
    final hasCount = countLabel != null && countLabel!.trim().isNotEmpty;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.card,
        boxShadow: isSelected ? AppShadows.none : AppShadows.card(brightness),
      ),
      child: TechHubCard(
        onTap: onTap,
        backgroundColor: isSelected ? selectedBg : colors.elevatedSurface,
        borderColor: isSelected ? theme.colorScheme.primary : colors.border,
        padding: const EdgeInsets.all(AppSpacing.md),
        semanticLabel: hasCount ? '$title, $countLabel' : title,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpacing.minTouchTarget,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accentColor.withValues(
                    alpha: brightness == Brightness.dark ? 0.22 : 0.12,
                  ),
                  borderRadius: AppRadii.button,
                ),
                child: resolvedSvg != null
                    ? TechHubIcon(resolvedSvg, color: accentColor, size: 20)
                    : Icon(icon, color: accentColor, size: 20),
              ),
              const SizedBox(height: AppSpacing.xs),
              Flexible(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (hasCount) ...[
                const SizedBox(height: 2),
                Text(
                  countLabel!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textMuted,
                    height: 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
