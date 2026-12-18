import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/catalog/domain/catalog_bootstrap.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/catalog_bootstrap_controller.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/explore_catalog_controller.dart';
import 'package:techhub_app/features/catalog/presentation/utils/catalog_visual_mapper.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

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
                  ]),
                ),
              ),

              // Isolated Catalog Body so catalog refreshes avoid rebuilding header
              const SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.md,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xl,
                ),
                sliver: SliverToBoxAdapter(child: _HomeCatalogSections()),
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
    final bootstrapAsync = ref.watch(catalogBootstrapControllerProvider);

    return bootstrapAsync.when(
      loading: () => TechHubCard(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: TechHubLoadingIndicator(label: l10n.loading),
        ),
      ),
      error: (error, _) {
        final message = error is ApiException
            ? error.message
            : l10n.authNetworkError;
        return TechHubCard(
          child: TechHubEmptyState(
            icon: Icons.cloud_off_rounded,
            title: l10n.catalogLoadErrorTitle,
            subtitle: message,
            actionLabel: l10n.retry,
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
              title: l10n.noToolsAvailableTitle,
              subtitle: l10n.noToolsAvailableSubtitle,
              actionLabel: l10n.retry,
              onAction: () =>
                  ref.read(catalogBootstrapControllerProvider.notifier).retry(),
            ),
          );
        }

        final featuredTools = bootstrap.featuredTools;
        final popularTools = bootstrap.popularOrderedTools;
        final categories = bootstrap.categories;
        final screenWidth = MediaQuery.sizeOf(context).width;
        final crossAxisCount = screenWidth >= 900
            ? 3
            : screenWidth >= 560
            ? 3
            : 2;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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

            // Honest Recently Used Empty State (real history arrives in Phase 7/8)
            TechHubSectionHeader(title: l10n.recentlyUsed),
            const SizedBox(height: AppSpacing.sm),
            TechHubCard(
              child: TechHubEmptyState(
                icon: Icons.history_rounded,
                title: l10n.noRecentToolsTitle,
                subtitle: l10n.noRecentToolsSubtitle,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HomeToolCardItem extends StatelessWidget {
  const _HomeToolCardItem({
    required this.tool,
    required this.bootstrap,
    required this.heroTag,
  });

  final CatalogTool tool;
  final CatalogBootstrap bootstrap;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final category = bootstrap.categoryById(tool.categoryId);
    final accentColor = category != null
        ? CatalogVisualMapper.parseAccentColor(category.accentHex)
        : Theme.of(context).colorScheme.primary;

    return TechHubToolCard(
      heroTag: heroTag,
      title: tool.name,
      subtitle: tool.shortDescription,
      icon: CatalogVisualMapper.iconFromName(tool.iconName),
      accentColor: accentColor,
      availabilityLabel: CatalogVisualMapper.executionModeLabel(
        tool.executionMode,
        l10n,
      ),
      isOfflineCapable: tool.isOfflineCapable,
      premiumLabel: tool.isPremium ? l10n.premiumLabel : null,
      onTap: () =>
          context.push(AppRoutes.toolDetailPath(tool.slug), extra: heroTag),
    );
  }
}
