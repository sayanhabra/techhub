import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/daily_vibe_entitlement_provider.dart';
import 'package:techhub_app/features/daily_vibe/presentation/utils/daily_vibe_strings.dart';

/// Compact, accessible entry card connecting TechHub+ Home and Explore to the
/// standalone DailyVibe engagement section (`/daily-vibe`).
class DailyVibePromoCard extends ConsumerWidget {
  const DailyVibePromoCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entitlement = ref.watch(dailyVibeEntitlementProvider);
    if (!entitlement.dailyVibeFlagEnabled) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final accent = AppModuleColors.of(AppModule.dailyVibe);
    final s = DailyVibeStrings.of(context);

    return Semantics(
      button: true,
      label: '${s.title} — ${s.subtitle}',
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadii.largeCard,
          gradient: accent.gradient,
          boxShadow: AppShadows.heroGlow(accent.primary, theme.brightness),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: AppRadii.largeCard,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push(AppRoutes.dailyVibe),
            borderRadius: AppRadii.largeCard,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: AppRadii.button,
                      ),
                      child: Icon(
                        Icons.format_quote_rounded,
                        color: accent.foregroundOnGradient,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: accent.foregroundOnGradient,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            s.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: accent.foregroundOnGradient.withValues(
                                alpha: 0.92,
                              ),
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        color: accent.foregroundOnGradient,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
