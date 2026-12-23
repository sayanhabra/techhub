import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/guides/domain/entities/guide_entity.dart';
import 'package:techhub_app/features/guides/presentation/widgets/guide_visuals.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Summary card for a recovery/safety guide with bookmark action and metadata badges.
class GuideCard extends StatelessWidget {
  const GuideCard({
    super.key,
    required this.guide,
    required this.isBookmarked,
    required this.onTap,
    required this.onBookmarkToggle,
  });

  final GuideEntity guide;
  final bool isBookmarked;
  final VoidCallback onTap;
  final VoidCallback onBookmarkToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final accent = GuideVisuals.platformColor(guide.platform);

    return TechHubCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Hero(
            tag: 'guide-${guide.slug}',
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: AppRadii.button,
              ),
              child: Builder(
                builder: (_) {
                  final svg = GuideVisuals.platformSvgAsset(guide.platform);
                  if (svg != null) {
                    return TechHubIcon(svg, color: accent, size: 24);
                  }
                  return Icon(
                    GuideVisuals.platformIcon(guide.platform),
                    color: accent,
                    size: 24,
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  guide.title,
                  style: theme.textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  guide.summary,
                  style: theme.textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    _GuideBadge(
                      label: guide.categoryName.isNotEmpty
                          ? guide.categoryName
                          : GuideVisuals.platformLabel(guide.platform, l10n),
                      color: accent,
                    ),
                    _GuideBadge(
                      label: l10n.guideStepsCount(guide.steps.length),
                      color: theme.colorScheme.primary,
                    ),
                    _GuideBadge(
                      label: l10n.guideReadTime(guide.estimatedReadMinutes),
                      color: colors.textSecondary,
                    ),
                    _GuideBadge(
                      label: GuideVisuals.difficultyLabel(
                        guide.difficulty,
                        l10n,
                      ),
                      color: theme.colorScheme.secondary,
                    ),
                    if (guide.cachedAt != null)
                      _GuideBadge(
                        label: l10n.guideOfflineCopyBadge,
                        color: colors.success,
                        svgIcon: AppIcons.offline,
                      ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: isBookmarked
                ? l10n.guideBookmarkRemove
                : l10n.guideBookmarkAdd,
            onPressed: onBookmarkToggle,
            icon: Icon(
              isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: isBookmarked
                  ? theme.colorScheme.primary
                  : colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideBadge extends StatelessWidget {
  const _GuideBadge({required this.label, required this.color, this.svgIcon});

  final String label;
  final Color color;
  final String? svgIcon;

  @override
  Widget build(BuildContext context) {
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
          if (svgIcon != null) ...[
            TechHubIcon(svgIcon!, size: 12, color: color),
            const SizedBox(width: AppSpacing.xxs),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
