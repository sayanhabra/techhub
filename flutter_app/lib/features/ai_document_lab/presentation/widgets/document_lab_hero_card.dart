import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Premium gradient hero header for the AI Document Lab dashboard.
class DocumentLabHeroCard extends StatelessWidget {
  const DocumentLabHeroCard({
    super.key,
    required this.totalToolsCount,
    this.creditsAvailable,
    this.isAuthenticated = false,
  });

  final int totalToolsCount;
  final int? creditsAvailable;
  final bool isAuthenticated;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final accent = AppModuleColors.of(AppModule.documentLab);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: AppRadii.hero,
        gradient: accent.gradient,
        boxShadow: AppShadows.heroGlow(accent.primary, theme.brightness),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: AppRadii.chip,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 13,
                            color: accent.foregroundOnGradient,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            l10n.aiDocLabBadgeLabel,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: accent.foregroundOnGradient,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.2),
                        borderRadius: AppRadii.chip,
                      ),
                      child: Text(
                        l10n.aiDocLabToolsCount(totalToolsCount),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accent.foregroundOnGradient.withValues(
                            alpha: 0.94,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.aiDocLabTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: accent.foregroundOnGradient,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.aiDocLabSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: accent.foregroundOnGradient.withValues(alpha: 0.90),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: AppRadii.button,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.bolt_rounded,
                        size: 16,
                        color: Color(0xFFFDE68A),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          isAuthenticated && creditsAvailable != null
                              ? l10n.aiDocLabCreditsLabel(creditsAvailable!)
                              : l10n.aiDocLabCreditsSignIn,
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
          ),
          const SizedBox(width: AppSpacing.sm),
          Container(
            width: 60,
            height: 60,
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: AppRadii.card,
              border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
            ),
            child: const TechHubIllustration(
              AppIllustrations.featureAi,
              size: 42,
            ),
          ),
        ],
      ),
    );
  }
}
