import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/catalog/presentation/demo_catalog_data.dart';
import 'package:techhub_app/features/favorites/presentation/demo_favorites_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Favorites screen displaying in-memory presentation favorites and empty state.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final favoriteSlugs = ref.watch(demoFavoritesProvider);

    final favoriteTools = DemoCatalogData.tools
        .where((tool) => favoriteSlugs.contains(tool.slug))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.favorites),
      ),
      body: SafeArea(
        child: favoriteTools.isEmpty
            ? Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TechHubCard(
                          child: Column(
                            children: [
                              TechHubEmptyState(
                                icon: Icons.favorite_outline_rounded,
                                title: l10n.favoritesEmptyTitle,
                                subtitle: l10n.favoritesEmptySubtitle,
                              ),
                              TechHubPrimaryButton(
                                label: l10n.browseTools,
                                icon: Icons.explore_outlined,
                                onPressed: () => context.go(AppRoutes.explore),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenHorizontal,
                  AppSpacing.sm,
                  AppSpacing.screenHorizontal,
                  AppSpacing.xl,
                ),
                children: [
                  TechHubCard(
                    backgroundColor: colors.surfaceVariant,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            l10n.favoritesPreviewNotice,
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (var i = 0; i < favoriteTools.length; i++) ...[
                    _FavoriteItemCard(tool: favoriteTools[i]),
                    if (i < favoriteTools.length - 1)
                      const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              ),
      ),
    );
  }
}

class _FavoriteItemCard extends ConsumerWidget {
  const _FavoriteItemCard({required this.tool});

  final DemoTool tool;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final category = DemoCatalogData.categoryById(tool.categoryId);
    final heroTag = 'favorites-tool-${tool.slug}';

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
      isFavorite: true,
      favoriteTooltip: l10n.removeFavorite,
      onFavoriteToggle: () {
        ref.read(demoFavoritesProvider.notifier).remove(tool.slug);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(l10n.removedFromFavorites)),
          );
      },
      onTap: () => context.push(
        AppRoutes.toolDetailPath(tool.slug),
        extra: heroTag,
      ),
    );
  }
}
