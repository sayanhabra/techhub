import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/techhub_card.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Reusable utility card with Hero icon, availability badge, and favorite toggle.
class TechHubToolCard extends StatelessWidget {
  const TechHubToolCard({
    super.key,
    required this.heroTag,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.availabilityLabel,
    required this.isOfflineCapable,
    required this.onTap,
    this.svgIcon,
    this.isFavorite = false,
    this.onFavoriteToggle,
    this.favoriteTooltip,
    this.premiumLabel,
  });

  final String heroTag;
  final String title;
  final String subtitle;
  final IconData icon;
  final String? svgIcon;
  final Color accentColor;
  final String availabilityLabel;
  final bool isOfflineCapable;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;
  final String? favoriteTooltip;
  final String? premiumLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final badgeColor = isOfflineCapable ? colors.success : colors.accent;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.card,
        boxShadow: AppShadows.card(theme.brightness),
      ),
      child: TechHubCard(
        backgroundColor: colors.elevatedSurface,
        borderColor: colors.border,
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: heroTag,
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.14),
                borderRadius: AppRadii.button,
              ),
              child: svgIcon != null
                  ? TechHubIcon(svgIcon!, color: accentColor, size: 24)
                  : Icon(icon, color: accentColor, size: 24),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    _StatusBadge(
                      label: availabilityLabel,
                      color: badgeColor,
                      svgIcon: isOfflineCapable
                          ? AppIcons.offline
                          : AppIcons.online,
                    ),
                    if (premiumLabel != null)
                      _StatusBadge(
                        label: premiumLabel!,
                        color: colors.accent,
                        svgIcon: AppIcons.premium,
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (onFavoriteToggle != null)
            IconButton(
              tooltip: favoriteTooltip,
              onPressed: onFavoriteToggle,
              icon: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: isFavorite
                    ? theme.colorScheme.error
                    : colors.textSecondary,
              ),
            ),
        ],
      ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.color,
    required this.svgIcon,
  });

  final String label;
  final Color color;
  final String svgIcon;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(
      context,
    ).textTheme.labelSmall?.copyWith(color: color);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadii.chip,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TechHubIcon(svgIcon, size: 13, color: color),
          const SizedBox(width: AppSpacing.xxs),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textStyle,
            ),
          ),
        ],
      ),
    );
  }
}
