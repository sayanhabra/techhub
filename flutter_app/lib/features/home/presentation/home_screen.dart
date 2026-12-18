import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/catalog/presentation/demo_catalog_data.dart';
import 'package:techhub_app/features/favorites/presentation/demo_favorites_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// TechHub+ Home dashboard showcasing Phase 3 navigation and presentation data.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final favorites = ref.watch(demoFavoritesProvider);

    final popularTools =
        DemoCatalogData.tools.where((t) => t.isPopular).toList();
    final categories = DemoCatalogData.categories;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final crossAxisCount = screenWidth >= 900
        ? 3
        : screenWidth >= 560
            ? 3
            : 2;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.md,
                AppSpacing.screenHorizontal,
                AppSpacing.xl,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Brand Header & Actions
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              theme.colorScheme.primary,
                              colors.primaryLight,
                            ],
                          ),
                          borderRadius: AppRadii.button,
                        ),
                        child: Icon(
                          Icons.handyman_rounded,
                          color: theme.colorScheme.onPrimary,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.appName,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.notificationsUnavailable,
                        onPressed: () {
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(l10n.notificationsUnavailable),
                              ),
                            );
                        },
                        icon: const Icon(Icons.notifications_none_rounded),
                      ),
                      IconButton(
                        tooltip: l10n.profile,
                        onPressed: () => context.go(AppRoutes.profile),
                        icon: const Icon(Icons.account_circle_outlined),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Greeting Area
                  Text(
                    l10n.welcomeGreeting,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    l10n.welcomeSubtitle,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Prominent Search Bar -> opens Explore search
                  TechHubSearchBar(
                    hintText: l10n.searchToolsHint,
                    readOnly: true,
                    onTap: () => context.go('${AppRoutes.explore}?focus=1'),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Featured Promotional Banner
                  TechHubFeaturedBanner(
                    badgeLabel: l10n.featuredBannerBadge,
                    title: l10n.featuredBannerTitle,
                    subtitle: l10n.featuredBannerSubtitle,
                    actionLabel: l10n.exploreTools,
                    onAction: () => context.go(AppRoutes.explore),
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),

                  // Popular Tools Section
                  TechHubSectionHeader(
                    title: l10n.popularTools,
                    actionLabel: l10n.seeAll,
                    onActionTap: () => context.go(AppRoutes.explore),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (var i = 0; i < popularTools.length; i++) ...[
                    _buildToolItem(
                      context: context,
                      ref: ref,
                      l10n: l10n,
                      tool: popularTools[i],
                      isFavorite: favorites.contains(popularTools[i].slug),
                      heroTag: 'home-tool-${popularTools[i].slug}',
                    ),
                    if (i < popularTools.length - 1)
                      const SizedBox(height: AppSpacing.sm),
                  ],
                  const SizedBox(height: AppSpacing.sectionGap),

                  // Tool Categories Grid
                  TechHubSectionHeader(
                    title: l10n.toolCategories,
                    actionLabel: l10n.seeAll,
                    onActionTap: () => context.go(AppRoutes.explore),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: categories.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: AppSpacing.sm,
                      mainAxisSpacing: AppSpacing.sm,
                      mainAxisExtent: 132,
                    ),
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      return TechHubCategoryCard(
                        title: cat.localizedTitle(l10n),
                        countLabel: l10n.toolsCount(cat.toolCount),
                        icon: cat.icon,
                        accentColor: cat.accentColor,
                        onTap: () => context.go(
                          '${AppRoutes.explore}?category=${cat.id.name}',
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),

                  // Recently Used Empty State
                  TechHubSectionHeader(title: l10n.recentlyUsed),
                  const SizedBox(height: AppSpacing.sm),
                  TechHubCard(
                    child: TechHubEmptyState(
                      icon: Icons.history_rounded,
                      title: l10n.noRecentToolsTitle,
                      subtitle: l10n.noRecentToolsSubtitle,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sectionGap),

                  // Premium Promotion Placeholder
                  TechHubCard(
                    backgroundColor: colors.surfaceVariant,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colors.accent.withValues(alpha: 0.16),
                            borderRadius: AppRadii.button,
                          ),
                          child: Icon(
                            Icons.workspace_premium_outlined,
                            color: colors.accent,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.premiumPromoTitle,
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                l10n.premiumPromoSubtitle,
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              TechHubSecondaryButton(
                                label: l10n.learnMore,
                                onPressed: () => showDialog<void>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: Text(l10n.premiumPromoTitle),
                                    content: Text(l10n.premiumPromoSubtitle),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.of(ctx).pop(),
                                        child: Text(l10n.cancel),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolItem({
    required BuildContext context,
    required WidgetRef ref,
    required AppLocalizations l10n,
    required DemoTool tool,
    required bool isFavorite,
    required String heroTag,
  }) {
    final category = DemoCatalogData.categoryById(tool.categoryId);
    return TechHubToolCard(
      heroTag: heroTag,
      title: tool.title,
      subtitle: tool.subtitle,
      icon: tool.icon,
      accentColor: category.accentColor,
      availabilityLabel:
          tool.isOfflineCapable ? l10n.offlineReady : l10n.onlineRequired,
      isOfflineCapable: tool.isOfflineCapable,
      premiumLabel: tool.isPremium ? l10n.premiumLabel : null,
      isFavorite: isFavorite,
      favoriteTooltip:
          isFavorite ? l10n.removeFavorite : l10n.favorites,
      onFavoriteToggle: () {
        ref.read(demoFavoritesProvider.notifier).toggle(tool.slug);
      },
      onTap: () => context.push(
        AppRoutes.toolDetailPath(tool.slug),
        extra: heroTag,
      ),
    );
  }
}
