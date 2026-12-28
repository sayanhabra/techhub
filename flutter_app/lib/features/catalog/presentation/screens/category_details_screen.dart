import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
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
              children: [
                const SizedBox(height: AppSpacing.xl),
                TechHubLoadingIndicator(label: l10n.loading),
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
                    child: TechHubEmptyState(
                      icon: Icons.cloud_off_rounded,
                      svgIcon: AppIcons.offline,
                      title: l10n.catalogLoadErrorTitle,
                      subtitle: message,
                      actionLabel: l10n.retry,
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
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenHorizontal,
                      AppSpacing.md,
                      AppSpacing.screenHorizontal,
                      AppSpacing.xl,
                    ),
                    children: [
                      TechHubCard(
                        child: Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: svgAsset != null
                                  ? TechHubIcon(svgAsset, size: 28, color: accent)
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    category.name,
                                    style: theme.textTheme.titleLarge,
                                  ),
                                  if (category.description.trim().isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      category.description,
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 4),
                                  Text(
                                    '${l10n.availableToolsCount}: ${tools.length}',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (tools.isEmpty)
                        TechHubCard(
                          child: TechHubEmptyState(
                            icon: Icons.apps_outage_rounded,
                            title: l10n.noToolsAvailableTitle,
                            subtitle: l10n.categoryNotFound,
                          ),
                        )
                      else
                        for (final tool in tools) ...[
                          TechHubToolCard(
                            heroTag: 'category_${category.slug}_${tool.slug}',
                            title: tool.name,
                            subtitle: tool.shortDescription,
                            icon: CatalogVisualMapper.iconFromName(
                              tool.iconName,
                            ),
                            svgIcon: CatalogVisualMapper.svgAssetForTool(
                              slug: tool.slug,
                              iconName: tool.iconName,
                            ),
                            accentColor: accent,
                            availabilityLabel:
                                CatalogVisualMapper.executionModeLabel(
                                  tool.executionMode,
                                  l10n,
                                ),
                            isOfflineCapable:
                                tool.executionMode == ToolExecutionMode.offline,
                            isFavorite: favoriteSlugs.contains(tool.slug),
                            onTap: () =>
                                context.push(AppRoutes.toolDetailPath(tool.slug)),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
