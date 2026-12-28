import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/catalog_bootstrap_controller.dart';
import 'package:techhub_app/features/catalog/presentation/utils/catalog_visual_mapper.dart';
import 'package:techhub_app/features/daily_vibe/presentation/widgets/daily_vibe_promo_card.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Home dashboard featuring:
/// 1. Compact brand header + profile button
/// 2. Explore Tools (general utility categories grid)
/// 3. AI Labs (dedicated 4-lab grid)
/// 4. DailyVibe (existing promo card — no live quote generation on render)
///
/// Personal shortcuts (Recently Used, Favorites, Search, Featured/Popular Tools)
/// live in the Profile tab.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  /// Category slugs rendered inside the dedicated AI Labs / DailyVibe sections
  /// rather than duplicated inside the general utility categories grid.
  static const Set<String> _dedicatedSectionSlugs = {
    'ai-utilities',
    'ai-document-lab',
    'ai-writing-lab',
    'ai-vision-studio',
    'ai-productivity-lab',
    'daily-vibe',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final bootstrapAsync = ref.watch(catalogBootstrapControllerProvider);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final categoryColumns = screenWidth >= 1024
        ? 4
        : screenWidth >= 600
        ? 3
        : 2;
    final labColumns = screenWidth >= 900 ? 4 : 2;

    final aiLabs = <({String title, String route, String svgIcon, Color color})>[
      (
        title: l10n.aiDocLabTitle,
        route: AppRoutes.aiDocumentLab,
        svgIcon: AppIcons.aiDocumentAssistant,
        color: theme.colorScheme.primary,
      ),
      (
        title: l10n.writingTitle,
        route: AppRoutes.aiWritingLab,
        svgIcon: AppIcons.aiWriting,
        color: const Color(0xFF0F766E),
      ),
      (
        title: l10n.visionTitle,
        route: AppRoutes.aiVisionStudio,
        svgIcon: AppIcons.aiImageTools,
        color: const Color(0xFF6D28D9),
      ),
      (
        title: l10n.productivityTitle,
        route: AppRoutes.aiProductivityLab,
        svgIcon: AppIcons.aiAssistant,
        color: const Color(0xFFB45309),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () =>
              ref.read(catalogBootstrapControllerProvider.notifier).refresh(),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // A. Header
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenHorizontal,
                      AppSpacing.md,
                      AppSpacing.screenHorizontal,
                      AppSpacing.sm,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: colors.surfaceVariant,
                                  borderRadius: AppRadii.button,
                                ),
                                child: const TechHubBrandMark(size: 28),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  l10n.appName,
                                  style: theme.textTheme.titleLarge,
                                ),
                              ),
                              IconButton(
                                tooltip: l10n.profile,
                                onPressed: () => context.go(AppRoutes.profile),
                                icon: const TechHubIcon(AppIcons.user),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            l10n.exploreToolsHeading,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // B. Explore Tools (general utility categories only)
                  bootstrapAsync.when(
                    loading: () => SliverPadding(
                      padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                      sliver: SliverToBoxAdapter(
                        child: TechHubCard(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.lg,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TechHubLoadingIndicator(label: l10n.loading),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  l10n.catalogColdStartHint,
                                  style: theme.textTheme.bodySmall,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    error: (error, _) {
                      final message = error is ApiException
                          ? error.message
                          : l10n.authNetworkError;
                      return SliverPadding(
                        padding: const EdgeInsets.all(
                          AppSpacing.screenHorizontal,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: TechHubCard(
                            child: TechHubEmptyState(
                              icon: Icons.cloud_off_rounded,
                              svgIcon: AppIcons.offline,
                              title: l10n.catalogLoadErrorTitle,
                              subtitle: message,
                              actionLabel: l10n.retry,
                              actionSvgIcon: AppIcons.refresh,
                              onAction: () => ref
                                  .read(
                                    catalogBootstrapControllerProvider.notifier,
                                  )
                                  .retry(),
                            ),
                          ),
                        ),
                      );
                    },
                    data: (bootstrap) {
                      final categories = bootstrap.availableCategories
                          .where((c) => !_dedicatedSectionSlugs.contains(c.slug))
                          .toList(growable: false);
                      if (categories.isEmpty) {
                        return SliverPadding(
                          padding: const EdgeInsets.all(
                            AppSpacing.screenHorizontal,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: TechHubCard(
                              child: TechHubEmptyState(
                                icon: Icons.apps_outage_rounded,
                                illustration:
                                    AppIllustrations.featureProductivity,
                                title: l10n.noToolsAvailableTitle,
                                subtitle: l10n.noToolsAvailableSubtitle,
                                actionLabel: l10n.retry,
                                actionSvgIcon: AppIcons.refresh,
                                onAction: () => ref
                                    .read(
                                      catalogBootstrapControllerProvider
                                          .notifier,
                                    )
                                    .retry(),
                              ),
                            ),
                          ),
                        );
                      }

                      return SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenHorizontal,
                          AppSpacing.sm,
                          AppSpacing.screenHorizontal,
                          AppSpacing.md,
                        ),
                        sliver: SliverGrid.builder(
                          itemCount: categories.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: categoryColumns,
                                crossAxisSpacing: AppSpacing.sm,
                                mainAxisSpacing: AppSpacing.sm,
                                mainAxisExtent: 148,
                              ),
                          itemBuilder: (context, index) {
                            final category = categories[index];
                            final count = bootstrap.toolCountForCategory(
                              category.id,
                            );
                            return TechHubCategoryCard(
                              title: category.name,
                              countLabel: '$count ${l10n.availableToolsCount}',
                              icon: CatalogVisualMapper.iconFromName(
                                category.iconName,
                              ),
                              svgIcon: CatalogVisualMapper.svgAssetForCategory(
                                slug: category.slug,
                                iconName: category.iconName,
                              ),
                              accentColor:
                                  CatalogVisualMapper.parseAccentColor(
                                    category.accentHex,
                                  ),
                              onTap: () => context.push(
                                AppRoutes.categoryDetailPath(category.slug),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),

                  // C. AI Labs (dedicated 4-lab grid)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenHorizontal,
                      AppSpacing.sm,
                      AppSpacing.screenHorizontal,
                      AppSpacing.sm,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: TechHubSectionHeader(title: l10n.aiLabsTitle),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenHorizontal,
                      0,
                      AppSpacing.screenHorizontal,
                      AppSpacing.md,
                    ),
                    sliver: SliverGrid.builder(
                      itemCount: aiLabs.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: labColumns,
                        crossAxisSpacing: AppSpacing.sm,
                        mainAxisSpacing: AppSpacing.sm,
                        mainAxisExtent: 136,
                      ),
                      itemBuilder: (context, index) {
                        final lab = aiLabs[index];
                        return TechHubCard(
                          onTap: () => context.push(lab.route),
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: lab.color.withValues(alpha: 0.14),
                                  borderRadius: AppRadii.button,
                                ),
                                child: TechHubIcon(
                                  lab.svgIcon,
                                  size: 22,
                                  color: lab.color,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Flexible(
                                child: Text(
                                  lab.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    height: 1.15,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  // D. DailyVibe (existing promo card — reuses existing widget & state)
                  const SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.screenHorizontal,
                      0,
                      AppSpacing.screenHorizontal,
                      AppSpacing.xl,
                    ),
                    sliver: SliverToBoxAdapter(child: DailyVibePromoCard()),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
