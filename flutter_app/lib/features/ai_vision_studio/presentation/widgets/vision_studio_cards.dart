import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_vision_studio/data/vision_catalog.dart';
import 'package:techhub_app/features/ai_vision_studio/domain/entities/vision_tool.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

class VisionStudioEntryCard extends StatelessWidget {
  const VisionStudioEntryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.techHubColors;
    final brightness = Theme.of(context).brightness;
    final accent = AppModuleColors.of(AppModule.visionStudio);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.card,
        boxShadow: AppShadows.card(brightness),
      ),
      child: TechHubCard(
        backgroundColor: colors.elevatedSurface,
        borderColor: colors.border,
        onTap: () => context.push(AppRoutes.aiVisionStudio),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent.iconBackground(brightness),
                borderRadius: AppRadii.button,
              ),
              child: Icon(Icons.auto_awesome_outlined, color: accent.primary),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.visionTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    l10n.visionEntrySubtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: colors.textMuted),
          ],
        ),
      ),
    );
  }
}

class VisionStudioHero extends StatelessWidget {
  const VisionStudioHero({
    super.key,
    required this.creditLabel,
    required this.onSelectImage,
  });

  final String creditLabel;
  final VoidCallback onSelectImage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final accent = AppModuleColors.of(AppModule.visionStudio);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: AppRadii.hero,
        gradient: accent.gradient,
        boxShadow: AppShadows.heroGlow(accent.primary, theme.brightness),
      ),
      child: DefaultTextStyle(
        style: theme.textTheme.bodyMedium!.copyWith(
          color: accent.foregroundOnGradient,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: AppRadii.button,
                  ),
                  child: Icon(
                    Icons.visibility_outlined,
                    size: 26,
                    color: accent.foregroundOnGradient,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: AppRadii.chip,
                  ),
                  child: Text(
                    l10n.visionComingSoon,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: accent.foregroundOnGradient,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.visionHeroTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: accent.foregroundOnGradient,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.visionHeroSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: accent.foregroundOnGradient.withValues(alpha: 0.92),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: accent.primary,
                  ),
                  onPressed: onSelectImage,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: Text(l10n.visionSelectImage),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: AppRadii.button,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.bolt_rounded,
                        size: 16,
                        color: accent.foregroundOnGradient,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          creditLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: accent.foregroundOnGradient,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.visionUploadLimits,
              style: theme.textTheme.labelSmall?.copyWith(
                color: accent.foregroundOnGradient.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VisionCategoryCard extends StatelessWidget {
  const VisionCategoryCard({
    super.key,
    required this.category,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  final VisionCategory category;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final brightness = theme.brightness;
    final accent = AppModuleColors.of(AppModule.visionStudio);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.card,
        boxShadow: isSelected ? AppShadows.none : AppShadows.card(brightness),
      ),
      child: TechHubCard(
        onTap: onTap,
        backgroundColor: isSelected
            ? accent.softBackground(brightness)
            : colors.elevatedSurface,
        borderColor: isSelected ? accent.primary : colors.border,
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              visionCategoryIcon(category),
              color: accent.primary,
              size: 22,
            ),
            const SizedBox(height: AppSpacing.xs),
            Flexible(
              child: Text(
                visionCategoryLabel(l10n, category),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$count',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VisionToolCard extends StatelessWidget {
  const VisionToolCard({
    super.key,
    required this.tool,
    required this.onTap,
  });

  final VisionTool tool;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final brightness = theme.brightness;
    final accent = AppModuleColors.of(AppModule.visionStudio);
    final isAvailable = tool.availability == VisionAvailability.available;
    final badge = isAvailable ? l10n.visionTitle : l10n.visionComingSoon;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.card,
        boxShadow: AppShadows.card(brightness),
      ),
      child: TechHubCard(
        backgroundColor: colors.elevatedSurface,
        borderColor: colors.border,
        semanticLabel: '${tool.title}. ${tool.description}',
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: accent.iconBackground(brightness),
                    borderRadius: AppRadii.button,
                  ),
                  child: Icon(tool.icon, size: 22, color: accent.primary),
                ),
                const SizedBox(width: AppSpacing.sm),
                const Spacer(),
                Flexible(
                  child: TechHubBadge(
                    label: badge,
                    variant: isAvailable
                        ? TechHubBadgeVariant.module
                        : TechHubBadgeVariant.neutral,
                    module: AppModule.visionStudio,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              tool.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              tool.description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
                height: 1.35,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${l10n.visionEstimateLabel} · ${tool.estimatedCredits}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: accent.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
