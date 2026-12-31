import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/advertising/presentation/widgets/techhub_banner_ad.dart';
import 'package:techhub_app/features/catalog/domain/catalog_bootstrap.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/catalog_bootstrap_controller.dart';
import 'package:techhub_app/features/catalog/presentation/utils/catalog_visual_mapper.dart';
import 'package:techhub_app/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Displays all active, non-removed tools belonging to a single category.
class CategoryDetailsScreen extends ConsumerWidget {
  const CategoryDetailsScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final brightness = theme.brightness;
    final bootstrapAsync = ref.watch(catalogBootstrapControllerProvider);
    final favoriteSlugs = ref.watch(favoriteSlugsProvider);

    // Guard removed category slugs immediately even before/after bootstrap loads.
    if (CatalogBootstrap.removedCategorySlugs.contains(slug)) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.categoryDetailsTitle)),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: TechHubCard(
                backgroundColor: colors.elevatedSurface,
                child: TechHubEmptyState(
                  icon: Icons.category_outlined,
                  title: l10n.categoryDetailsTitle,
                  subtitle: l10n.categoryNotFound,
                  actionLabel: l10n.backToHome,
                  onAction: () => context.go(AppRoutes.home),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          bootstrapAsync.asData?.value.categoryBySlug(slug)?.name ??
              l10n.categoryDetailsTitle,
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () =>
              ref.read(catalogBootstrapControllerProvider.notifier).refresh(),
          child: bootstrapAsync.when(
            loading: () => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.md,
                AppSpacing.screenHorizontal,
                AppSpacing.xl,
              ),
              children: const [
                TechHubSkeleton(height: 92, borderRadius: AppRadii.largeCard),
                SizedBox(height: AppSpacing.md),
                TechHubSkeleton(height: 108, borderRadius: AppRadii.card),
                SizedBox(height: AppSpacing.sm),
                TechHubSkeleton(height: 108, borderRadius: AppRadii.card),
                SizedBox(height: AppSpacing.sm),
                TechHubSkeleton(height: 108, borderRadius: AppRadii.card),
              ],
            ),
            error: (error, _) {
              final message = error is ApiException
                  ? error.message
                  : l10n.authNetworkError;
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  TechHubCard(
                    backgroundColor: colors.elevatedSurface,
                    child: TechHubEmptyState(
                      icon: Icons.cloud_off_rounded,
                      svgIcon: AppIcons.offline,
                      title: l10n.catalogLoadErrorTitle,
                      subtitle: message,
                      actionLabel: l10n.retry,
                      actionSvgIcon: AppIcons.refresh,
                      onAction: () => ref
                          .read(catalogBootstrapControllerProvider.notifier)
                          .retry(),
                    ),
                  ),
                ],
              );
            },
            data: (bootstrap) {
              final category = bootstrap.categoryBySlug(slug);
              if (category == null) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    TechHubCard(
                      backgroundColor: colors.elevatedSurface,
                      child: TechHubEmptyState(
                        icon: Icons.category_outlined,
                        title: l10n.categoryDetailsTitle,
                        subtitle: l10n.categoryNotFound,
                        actionLabel: l10n.backToHome,
                        onAction: () => context.go(AppRoutes.home),
                      ),
                    ),
                  ],
                );
              }

              final tools = bootstrap.toolsForCategory(category.id);
              final accent = CatalogVisualMapper.parseAccentColor(
                category.accentHex,
              );
              final svgAsset = CatalogVisualMapper.svgAssetForCategory(
                slug: category.slug,
                iconName: category.iconName,
                filled: true,
              );

              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 840 ? 2 : 1;
                      final rowCount = (tools.length / columns).ceil();

                      return CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.screenHorizontal,
                              AppSpacing.md,
                              AppSpacing.screenHorizontal,
                              AppSpacing.md,
                            ),
                            sliver: SliverToBoxAdapter(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: colors.elevatedSurface,
                                  borderRadius: AppRadii.largeCard,
                                  border: Border.all(
                                    color: accent.withValues(
                                      alpha: brightness == Brightness.dark
                                          ? 0.32
                                          : 0.2,
                                    ),
                                  ),
                                  boxShadow: AppShadows.card(brightness),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 56,
                                        height: 56,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: accent.withValues(
                                            alpha: brightness == Brightness.dark
                                                ? 0.24
                                                : 0.12,
                                          ),
                                          borderRadius: AppRadii.button,
                                        ),
                                        child: svgAsset != null
                                            ? TechHubIcon(
                                                svgAsset,
                                                size: 28,
                                                color: accent,
                                              )
                                            : Icon(
                                                CatalogVisualMapper.iconFromName(
                                                  category.iconName,
                                                ),
                                                size: 28,
                                                color: accent,
                                              ),
                                      ),
                                      const SizedBox(width: AppSpacing.md),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              category.name,
                                              style: theme.textTheme.titleLarge
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                            if (category.description
                                                .trim()
                                                .isNotEmpty) ...[
                                              const SizedBox(
                                                height: AppSpacing.xxs,
                                              ),
                                              Text(
                                                category.description,
                                                style: theme
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      color:
                                                          colors.textSecondary,
                                                    ),
                                              ),
                                            ],
                                            const SizedBox(
                                              height: AppSpacing.xs,
                                            ),
                                            TechHubBadge(
                                              label:
                                                  '${tools.length} ${l10n.availableToolsCount}',
                                              variant: TechHubBadgeVariant.info,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (tools.isEmpty)
                            SliverPadding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.screenHorizontal,
                              ),
                              sliver: SliverToBoxAdapter(
                                child: TechHubCard(
                                  backgroundColor: colors.elevatedSurface,
                                  child: TechHubEmptyState(
                                    icon: Icons.apps_outage_rounded,
                                    title: l10n.noToolsAvailableTitle,
                                    subtitle: l10n.categoryNotFound,
                                  ),
                                ),
                              ),
                            )
                          else
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.screenHorizontal,
                                0,
                                AppSpacing.screenHorizontal,
                                AppSpacing.xl,
                              ),
                              sliver: SliverList.builder(
                                itemCount: rowCount,
                                itemBuilder: (context, rowIndex) {
                                  final start = rowIndex * columns;
                                  return Padding(
                                    padding: EdgeInsets.only(
                                      bottom: rowIndex < rowCount - 1
                                          ? AppSpacing.sm
                                          : 0,
                                    ),
                                    child: columns == 1
                                        ? _buildToolCard(
                                            context: context,
                                            tool: tools[start],
                                            categorySlug: category.slug,
                                            accent: accent,
                                            favoriteSlugs: favoriteSlugs,
                                            l10n: l10n,
                                          )
                                        : IntrinsicHeight(
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.stretch,
                                              children: [
                                                for (
                                                  var col = 0;
                                                  col < columns;
                                                  col++
                                                ) ...[
                                                  if (col > 0)
                                                    const SizedBox(
                                                      width: AppSpacing.sm,
                                                    ),
                                                  Expanded(
                                                    child: start + col <
                                                            tools.length
                                                        ? _buildToolCard(
                                                            context: context,
                                                            tool: tools[start +
                                                                col],
                                                            categorySlug:
                                                                category.slug,
                                                            accent: accent,
                                                            favoriteSlugs:
                                                                favoriteSlugs,
                                                            l10n: l10n,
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
                          const SliverToBoxAdapter(child: TechHubBannerAd()),
                        ],
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildToolCard({
    required BuildContext context,
    required CatalogTool tool,
    required String categorySlug,
    required Color accent,
    required Set<String> favoriteSlugs,
    required AppLocalizations l10n,
  }) {
    return TechHubToolCard(
      heroTag: 'category_${categorySlug}_${tool.slug}',
      title: tool.name,
      subtitle: tool.shortDescription,
      icon: CatalogVisualMapper.iconFromName(tool.iconName),
      svgIcon: CatalogVisualMapper.svgAssetForTool(
        slug: tool.slug,
        iconName: tool.iconName,
      ),
      accentColor: accent,
      availabilityLabel: CatalogVisualMapper.executionModeLabel(
        tool.executionMode,
        l10n,
      ),
      isOfflineCapable: tool.executionMode == ToolExecutionMode.offline,
      isFavorite: favoriteSlugs.contains(tool.slug),
      premiumLabel: tool.isPremium ? l10n.premiumLabel : null,
      onTap: () => context.push(AppRoutes.toolDetailPath(tool.slug)),
    );
  }
}
