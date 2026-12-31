import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/advertising/presentation/widgets/techhub_banner_ad.dart';
import 'package:techhub_app/features/catalog/domain/catalog_category.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/catalog_bootstrap_controller.dart';
import 'package:techhub_app/features/catalog/presentation/utils/catalog_visual_mapper.dart';
import 'package:techhub_app/features/daily_vibe/presentation/widgets/daily_vibe_promo_card.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Home dashboard with the approved four-section structure:
/// 1. Compact Header
/// 2. Explore Tools (active utility categories only)
/// 3. AI Labs (dedicated 4-module grid)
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
    final brightness = theme.brightness;
    final bootstrapAsync = ref.watch(catalogBootstrapControllerProvider);

    final aiLabs = <({String title, String route, String svgIcon, AppModule module})>[
      (
        title: l10n.aiDocLabTitle,
        route: AppRoutes.aiDocumentLab,
        svgIcon: AppIcons.aiDocumentAssistant,
        module: AppModule.documentLab,
      ),
      (
        title: l10n.writingTitle,
        route: AppRoutes.aiWritingLab,
        svgIcon: AppIcons.aiWriting,
        module: AppModule.writingLab,
      ),
      (
        title: l10n.visionTitle,
        route: AppRoutes.aiVisionStudio,
        svgIcon: AppIcons.aiImageTools,
        module: AppModule.visionStudio,
      ),
      (
        title: l10n.productivityTitle,
        route: AppRoutes.aiProductivityLab,
        svgIcon: AppIcons.aiAssistant,
        module: AppModule.productivityLab,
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
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final categoryColumns = width >= 960
                      ? 4
                      : width >= 600
                      ? 3
                      : 2;
                  final labColumns = width >= 840 ? 4 : 2;

                  return CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      // 1. Compact Premium Header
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
                                    width: 42,
                                    height: 42,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: colors.elevatedSurface,
                                      borderRadius: AppRadii.button,
                                      border: Border.all(color: colors.border),
                                      boxShadow: AppShadows.card(brightness),
                                    ),
                                    child: const TechHubBrandMark(size: 26),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      l10n.appName,
                                      style: theme.textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Semantics(
                                    button: true,
                                    label: l10n.profile,
                                    child: Container(
                                      width: AppSpacing.minTouchTarget,
                                      height: AppSpacing.minTouchTarget,
                                      decoration: BoxDecoration(
                                        color: colors.elevatedSurface,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: colors.border,
                                        ),
                                        boxShadow: AppShadows.card(brightness),
                                      ),
                                      child: IconButton(
                                        tooltip: l10n.profile,
                                        onPressed: () =>
                                            context.go(AppRoutes.profile),
                                        icon: const TechHubIcon(
                                          AppIcons.user,
                                          size: 22,
                                        ),
                                      ),
                                    ),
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

                      // 2. Explore Tools (general utility categories only)
                      bootstrapAsync.when(
                        loading: () => SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.screenHorizontal,
                            AppSpacing.xs,
                            AppSpacing.screenHorizontal,
                            AppSpacing.md,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: _CategorySkeletonGrid(
                              columns: categoryColumns,
                              coldStartHint: l10n.catalogColdStartHint,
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
                                backgroundColor: colors.elevatedSurface,
                                child: TechHubEmptyState(
                                  icon: Icons.cloud_off_rounded,
                                  svgIcon: AppIcons.offline,
                                  title: l10n.catalogLoadErrorTitle,
                                  subtitle: message,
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
                        },
                        data: (bootstrap) {
                          final categories = bootstrap.availableCategories
                              .where(
                                (c) => !_dedicatedSectionSlugs.contains(c.slug),
                              )
                              .toList(growable: false);
                          if (categories.isEmpty) {
                            return SliverPadding(
                              padding: const EdgeInsets.all(
                                AppSpacing.screenHorizontal,
                              ),
                              sliver: SliverToBoxAdapter(
                                child: TechHubCard(
                                  backgroundColor: colors.elevatedSurface,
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

                          final rowCount =
                              (categories.length / categoryColumns).ceil();
                          return SliverPadding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.screenHorizontal,
                              AppSpacing.xs,
                              AppSpacing.screenHorizontal,
                              AppSpacing.sectionGap,
                            ),
                            sliver: SliverList.builder(
                              itemCount: rowCount,
                              itemBuilder: (context, rowIndex) {
                                final start = rowIndex * categoryColumns;
                                return Padding(
                                  padding: EdgeInsets.only(
                                    bottom: rowIndex < rowCount - 1
                                        ? AppSpacing.sm
                                        : 0,
                                  ),
                                  child: IntrinsicHeight(
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        for (
                                          var col = 0;
                                          col < categoryColumns;
                                          col++
                                        ) ...[
                                          if (col > 0)
                                            const SizedBox(
                                              width: AppSpacing.sm,
                                            ),
                                          Expanded(
                                            child: start + col <
                                                    categories.length
                                                ? _HomeCategoryItem(
                                                    category:
                                                        categories[start + col],
                                                    countLabel:
                                                        '${bootstrap.toolCountForCategory(categories[start + col].id)} ${l10n.availableToolsCount}',
                                                  )
                                                : const SizedBox.shrink(),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),

                      // 3. AI Labs (dedicated 4-module section)
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenHorizontal,
                          0,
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
                          AppSpacing.sectionGap,
                        ),
                        sliver: SliverList.builder(
                          itemCount: (aiLabs.length / labColumns).ceil(),
                          itemBuilder: (context, rowIndex) {
                            final rowCount =
                                (aiLabs.length / labColumns).ceil();
                            final start = rowIndex * labColumns;
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: rowIndex < rowCount - 1
                                    ? AppSpacing.sm
                                    : 0,
                              ),
                              child: IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    for (
                                      var col = 0;
                                      col < labColumns;
                                      col++
                                    ) ...[
                                      if (col > 0)
                                        const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: start + col < aiLabs.length
                                            ? TechHubModuleCard(
                                                title: aiLabs[start + col].title,
                                                module:
                                                    aiLabs[start + col].module,
                                                svgIcon:
                                                    aiLabs[start + col].svgIcon,
                                                onTap: () => context.push(
                                                  aiLabs[start + col].route,
                                                ),
                                              )
                                            : const SizedBox.shrink(),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // 4. DailyVibe (existing promo card — no live generation)
                      const SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          AppSpacing.screenHorizontal,
                          0,
                          AppSpacing.screenHorizontal,
                          AppSpacing.xl,
                        ),
                        sliver: SliverToBoxAdapter(child: DailyVibePromoCard()),
                      ),

                      // 5. Server-entitlement-gated banner ad (collapses when ineligible/disabled)
                      const SliverToBoxAdapter(child: TechHubBannerAd()),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeCategoryItem extends StatelessWidget {
  const _HomeCategoryItem({
    required this.category,
    required this.countLabel,
  });

  final CatalogCategory category;
  final String countLabel;

  @override
  Widget build(BuildContext context) {
    return TechHubCategoryCard(
      title: category.name,
      countLabel: countLabel,
      icon: CatalogVisualMapper.iconFromName(category.iconName),
      svgIcon: CatalogVisualMapper.svgAssetForCategory(
        slug: category.slug,
        iconName: category.iconName,
      ),
      accentColor: CatalogVisualMapper.parseAccentColor(
        category.accentHex,
      ),
      onTap: () => context.push(
        AppRoutes.categoryDetailPath(category.slug),
      ),
    );
  }
}

class _CategorySkeletonGrid extends StatelessWidget {
  const _CategorySkeletonGrid({
    required this.columns,
    required this.coldStartHint,
  });

  final int columns;
  final String coldStartHint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var row = 0; row < 2; row++) ...[
          if (row > 0) const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              for (var col = 0; col < columns; col++) ...[
                if (col > 0) const SizedBox(width: AppSpacing.sm),
                const Expanded(
                  child: TechHubSkeleton(
                    height: 112,
                    borderRadius: AppRadii.card,
                  ),
                ),
              ],
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Text(
          coldStartHint,
          style: theme.textTheme.bodySmall?.copyWith(color: colors.textMuted),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
