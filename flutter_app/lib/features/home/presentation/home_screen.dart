import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/widgets/document_lab_entry_card.dart';
import 'package:techhub_app/features/ai_productivity_lab/presentation/dashboard.dart';
import 'package:techhub_app/features/ai_vision_studio/presentation/widgets/vision_studio_cards.dart';
import 'package:techhub_app/features/ai_writing_lab/presentation/widgets/writing_cards.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/catalog/domain/catalog_bootstrap.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/catalog_bootstrap_controller.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/explore_catalog_controller.dart';
import 'package:techhub_app/features/catalog/presentation/utils/catalog_visual_mapper.dart';
import 'package:techhub_app/features/daily_vibe/presentation/widgets/daily_vibe_promo_card.dart';
import 'package:techhub_app/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// TechHub+ Home dashboard powered by `/api/v1/catalog/bootstrap`.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _resolveGreeting(AppLocalizations l10n, String? fullName) {
    final trimmed = fullName?.trim() ?? '';
    if (trimmed.isEmpty) return l10n.welcomeGreeting;
    final firstName = trimmed.split(RegExp(r'\s+')).first;
    return l10n.welcomeUserGreeting(firstName);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final authUser = ref.watch(authControllerProvider.select((s) => s.user));

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () =>
              ref.read(catalogBootstrapControllerProvider.notifier).refresh(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.md,
                  AppSpacing.screenHorizontal,
                  AppSpacing.sm,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Brand Header & Actions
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
                          icon: const TechHubIcon(AppIcons.user),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Personalized Greeting
                    Text(
                      _resolveGreeting(l10n, authUser?.fullName),
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l10n.welcomeSubtitle,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Search Entry Point -> Explore Search
                    TechHubSearchBar(
                      hintText: l10n.searchToolsHint,
                      readOnly: true,
                      onTap: () => context.go('${AppRoutes.explore}?focus=1'),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const DailyVibePromoCard(),
                  ]),
                ),
              ),

              // Isolated Catalog Body so catalog refreshes avoid rebuilding header
              const SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.md,
                  AppSpacing.screenHorizontal,
                  AppSpacing.md,
                ),
                sliver: SliverToBoxAdapter(child: _HomeCatalogSections()),
              ),

              // Dedicated AI Lab suites below core catalog sections
              const SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  0,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xl,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      DocumentLabEntryCard(),
                      SizedBox(height: AppSpacing.sm),
                      WritingLabEntryCard(),
                      SizedBox(height: AppSpacing.sm),
                      VisionStudioEntryCard(),
                      SizedBox(height: AppSpacing.sm),
                      ProductivityEntryCard(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeCatalogSections extends ConsumerWidget {
  const _HomeCatalogSections();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final bootstrapAsync = ref.watch(catalogBootstrapControllerProvider);
    final syncStatus = ref.watch(catalogBootstrapSyncStatusProvider);

    return bootstrapAsync.when(
      loading: () => TechHubCard(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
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
      error: (error, _) {
        final message = error is ApiException
            ? error.message
            : l10n.authNetworkError;
        return TechHubCard(
          child: TechHubEmptyState(
            icon: Icons.cloud_off_rounded,
            svgIcon: AppIcons.offline,
            title: l10n.catalogLoadErrorTitle,
            subtitle: message,
            actionLabel: l10n.retry,
            actionSvgIcon: AppIcons.refresh,
            onAction: () =>
                ref.read(catalogBootstrapControllerProvider.notifier).retry(),
          ),
        );
      },
      data: (bootstrap) {
        if (bootstrap.categories.isEmpty && bootstrap.tools.isEmpty) {
          return TechHubCard(
            child: TechHubEmptyState(
              icon: Icons.apps_outage_rounded,
              illustration: AppIllustrations.featureProductivity,
              title: l10n.noToolsAvailableTitle,
              subtitle: l10n.noToolsAvailableSubtitle,
              actionLabel: l10n.retry,
              actionSvgIcon: AppIcons.refresh,
              onAction: () =>
                  ref.read(catalogBootstrapControllerProvider.notifier).retry(),
            ),
          );
        }

        final featuredTools = bootstrap.featuredTools;
        final popularTools = bootstrap.popularOrderedTools;
        final categories = bootstrap.categories;
        final recentHistory =
            ref.watch(recentToolsListProvider).asData?.value ?? const [];
        final screenWidth = MediaQuery.sizeOf(context).width;
        final crossAxisCount = screenWidth >= 900
            ? 3
            : screenWidth >= 560
            ? 3
            : 2;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (syncStatus.isShowingCachedData &&
                (syncStatus.isRefreshing ||
                    syncStatus.refreshError != null)) ...[
              TechHubCard(
                backgroundColor: colors.surfaceVariant,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    if (syncStatus.isRefreshing)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      TechHubIcon(
                        AppIcons.offline,
                        size: 18,
                        color: theme.colorScheme.error,
                      ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            syncStatus.isRefreshing
                                ? l10n.catalogRefreshingCachedBanner
                                : l10n.catalogCachedOfflineBanner,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (!syncStatus.isRefreshing &&
                              syncStatus.refreshError != null)
                            Text(
                              syncStatus.refreshError!.message,
                              style: theme.textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    if (!syncStatus.isRefreshing)
                      TextButton(
                        onPressed: () => ref
                            .read(catalogBootstrapControllerProvider.notifier)
                            .retry(),
                        child: Text(l10n.retry),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            if (featuredTools.isNotEmpty) ...[
              TechHubSectionHeader(
                title: l10n.featuredTools,
                actionLabel: l10n.seeAll,
                onActionTap: () => context.go(AppRoutes.explore),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (var i = 0; i < featuredTools.length; i++) ...[
                _HomeToolCardItem(
                  tool: featuredTools[i],
                  bootstrap: bootstrap,
                  heroTag: 'home-featured-${featuredTools[i].slug}',
                ),
                if (i < featuredTools.length - 1)
                  const SizedBox(height: AppSpacing.sm),
              ],
              const SizedBox(height: AppSpacing.sectionGap),
            ],

            if (popularTools.isNotEmpty) ...[
              TechHubSectionHeader(
                title: l10n.popularTools,
                actionLabel: l10n.seeAll,
                onActionTap: () => context.go(AppRoutes.explore),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (var i = 0; i < popularTools.length; i++) ...[
                _HomeToolCardItem(
                  tool: popularTools[i],
                  bootstrap: bootstrap,
                  heroTag: 'home-popular-${popularTools[i].slug}',
                ),
                if (i < popularTools.length - 1)
                  const SizedBox(height: AppSpacing.sm),
              ],
              const SizedBox(height: AppSpacing.sectionGap),
            ],

            if (categories.isNotEmpty) ...[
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
                  final count = bootstrap.toolCountForCategory(cat.id);
                  return TechHubCategoryCard(
                    title: cat.name,
                    countLabel: l10n.toolsCount(count),
                    icon: CatalogVisualMapper.iconFromName(cat.iconName),
                    svgIcon: CatalogVisualMapper.svgAssetForCategory(
                      slug: cat.slug,
                      iconName: cat.iconName,
                    ),
                    selectedSvgIcon: CatalogVisualMapper.svgAssetForCategory(
                      slug: cat.slug,
                      iconName: cat.iconName,
                      filled: true,
                    ),
                    accentColor: CatalogVisualMapper.parseAccentColor(
                      cat.accentHex,
                    ),
                    onTap: () {
                      ref
                          .read(exploreCatalogControllerProvider.notifier)
                          .selectCategory(cat.slug);
                      context.go('${AppRoutes.explore}?category=${cat.slug}');
                    },
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sectionGap),
            ],

            // Device-local Recently Used tools backed by Drift SQLite
            TechHubSectionHeader(
              title: l10n.recentlyUsed,
              actionLabel: recentHistory.isEmpty
                  ? l10n.viewExecutionHistory
                  : l10n.clearHistoryAction,
              onActionTap: recentHistory.isEmpty
                  ? () => context.push(AppRoutes.executionHistory)
                  : () => ref
                        .read(historyControllerProvider.notifier)
                        .clearRecentTools(),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (recentHistory.isEmpty)
              TechHubCard(
                child: TechHubEmptyState(
                  icon: Icons.history_rounded,
                  svgIcon: AppIcons.history,
                  title: l10n.noRecentToolsTitle,
                  subtitle: l10n.noRecentToolsSubtitle,
                ),
              )
            else
              TechHubCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < recentHistory.length && i < 5; i++) ...[
                      ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary.withValues(
                            alpha: 0.10,
                          ),
                          child: const TechHubIcon(
                            AppIcons.history,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                recentHistory[i].toolName,
                                style: theme.textTheme.titleSmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (recentHistory[i].executionCount > 1) ...[
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                l10n.usedCountLabel(
                                  recentHistory[i].executionCount,
                                ),
                                style: theme.textTheme.labelSmall,
                              ),
                            ],
                          ],
                        ),
                        subtitle: Text(
                          recentHistory[i].categoryName != null &&
                                  recentHistory[i].lastSummary.isNotEmpty
                              ? '${recentHistory[i].categoryName} • ${recentHistory[i].lastSummary}'
                              : recentHistory[i].lastSummary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(
                          AppRoutes.toolDetailPath(recentHistory[i].slug),
                        ),
                      ),
                      if (i < recentHistory.length - 1 && i < 4)
                        const Divider(height: 1),
                    ],
                    const Divider(height: 1),
                    ListTile(
                      dense: true,
                      leading: const TechHubIcon(AppIcons.history, size: 18),
                      title: Text(
                        l10n.viewExecutionHistory,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                      ),
                      onTap: () => context.push(AppRoutes.executionHistory),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.sectionGap),
            TechHubSectionHeader(
              title: l10n.guidesTitle,
              actionLabel: l10n.openGuidesAction,
              onActionTap: () => context.push(AppRoutes.guides),
            ),
            const SizedBox(height: AppSpacing.xs),
            TechHubCard(
              onTap: () => context.push(AppRoutes.guides),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondary.withValues(
                        alpha: 0.14,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TechHubIcon(
                      AppIcons.backupRestore,
                      color: theme.colorScheme.secondary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.guidesTitle,
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.guidesSubtitle,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HomeToolCardItem extends ConsumerWidget {
  const _HomeToolCardItem({
    required this.tool,
    required this.bootstrap,
    required this.heroTag,
  });

  final CatalogTool tool;
  final CatalogBootstrap bootstrap;
  final String heroTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final category = bootstrap.categoryById(tool.categoryId);
    final accentColor = category != null
        ? CatalogVisualMapper.parseAccentColor(category.accentHex)
        : Theme.of(context).colorScheme.primary;
    final isFavorite = ref.watch(favoriteSlugsProvider).contains(tool.slug);

    return TechHubToolCard(
      heroTag: heroTag,
      title: tool.name,
      subtitle: tool.shortDescription,
      icon: CatalogVisualMapper.iconFromName(tool.iconName),
      svgIcon: CatalogVisualMapper.svgAssetForTool(
        slug: tool.slug,
        iconName: tool.iconName,
      ),
      accentColor: accentColor,
      availabilityLabel: CatalogVisualMapper.executionModeLabel(
        tool.executionMode,
        l10n,
      ),
      isOfflineCapable: tool.isOfflineCapable,
      premiumLabel: tool.isPremium ? l10n.premiumLabel : null,
      isFavorite: isFavorite,
      favoriteTooltip: isFavorite
          ? l10n.removeFavorite
          : l10n.addFavoriteTooltip,
      onFavoriteToggle: () async {
        final added = await ref
            .read(favoritesControllerProvider.notifier)
            .toggleCatalogTool(tool, category: category);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                added ? l10n.addedToFavorites : l10n.removedFromFavorites,
              ),
            ),
          );
      },
      onTap: () =>
          context.push(AppRoutes.toolDetailPath(tool.slug), extra: heroTag),
    );
  }
}
