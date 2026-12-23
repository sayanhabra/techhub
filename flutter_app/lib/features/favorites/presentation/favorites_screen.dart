import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/catalog_bootstrap_controller.dart';
import 'package:techhub_app/features/catalog/presentation/utils/catalog_visual_mapper.dart';
import 'package:techhub_app/features/favorites/domain/favorite_tool.dart';
import 'package:techhub_app/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:techhub_app/features/sync/domain/sync_status.dart';
import 'package:techhub_app/features/sync/presentation/sync_controller.dart';
import 'package:techhub_app/features/sync/presentation/sync_status_widget.dart';
import 'package:techhub_app/features/tools/presentation/controllers/tools_providers.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';

/// Offline-first Favorites screen backed by Drift SQLite storage.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final favoritesAsync = ref.watch(favoritesListProvider);
    final bootstrap = ref
        .watch(catalogBootstrapControllerProvider)
        .asData
        ?.value;
    final registry = ref.watch(toolRegistryProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.favorites)),
      body: SafeArea(
        child: favoritesAsync.when(
          loading: () =>
              Center(child: TechHubLoadingIndicator(label: l10n.loading)),
          error: (_, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
              child: TechHubEmptyState(
                icon: Icons.error_outline_rounded,
                svgIcon: AppIcons.error,
                title: l10n.initializationErrorTitle,
                subtitle: l10n.initializationErrorSubtitle,
                actionLabel: l10n.retry,
                actionSvgIcon: AppIcons.refresh,
                onAction: () => ref.invalidate(favoritesListProvider),
              ),
            ),
          ),
          data: (favorites) {
            if (favorites.isEmpty) {
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: TechHubCard(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TechHubEmptyState(
                            icon: Icons.favorite_outline_rounded,
                            svgIcon: AppIcons.favorites,
                            illustration: AppIllustrations.collections,
                            title: l10n.favoritesEmptyTitle,
                            subtitle: l10n.favoritesEmptySubtitle,
                          ),
                          TechHubPrimaryButton(
                            label: l10n.browseTools,
                            icon: Icons.explore_outlined,
                            svgIcon: AppIcons.explore,
                            onPressed: () => context.go(AppRoutes.explore),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            final syncStatus = ref.watch(
              syncControllerProvider.select((s) => s.status),
            );
            return ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
              itemCount:
                  favorites.length +
                  (syncStatus != SyncOverallStatus.localOnly ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                if (syncStatus != SyncOverallStatus.localOnly && index == 0) {
                  return const SyncStatusCard(compact: true);
                }
                final itemIndex = syncStatus != SyncOverallStatus.localOnly
                    ? index - 1
                    : index;
                final item = favorites[itemIndex];
                final catalogTool = bootstrap?.findToolBySlug(item.slug);
                final isUnavailableInLatestCatalog =
                    bootstrap != null &&
                    (catalogTool == null || !catalogTool.isActive) &&
                    registry.resolveBySlug(item.slug) == null;

                return _FavoriteToolTile(
                  item: item,
                  isUnavailableInLatestCatalog: isUnavailableInLatestCatalog,
                  accentColor: () {
                    if (catalogTool != null) {
                      final cat = bootstrap?.categoryById(
                        catalogTool.categoryId,
                      );
                      if (cat != null) {
                        return CatalogVisualMapper.parseAccentColor(
                          cat.accentHex,
                        );
                      }
                    }
                    return Theme.of(context).colorScheme.primary;
                  }(),
                  onTap: () =>
                      context.push(AppRoutes.toolDetailPath(item.slug)),
                  onRemove: () async {
                    await ref
                        .read(favoritesControllerProvider.notifier)
                        .removeFavorite(item.slug);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(content: Text(l10n.removedFromFavorites)),
                      );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _FavoriteToolTile extends StatelessWidget {
  const _FavoriteToolTile({
    required this.item,
    required this.isUnavailableInLatestCatalog,
    required this.accentColor,
    required this.onTap,
    required this.onRemove,
  });

  final FavoriteTool item;
  final bool isUnavailableInLatestCatalog;
  final Color accentColor;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final heroTag = 'fav-tool-${item.slug}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TechHubToolCard(
          heroTag: heroTag,
          title: item.toolName,
          subtitle: item.shortDescription.isNotEmpty
              ? item.shortDescription
              : (item.categoryName ?? item.slug),
          icon: CatalogVisualMapper.iconFromName(item.iconName),
          svgIcon: CatalogVisualMapper.svgAssetForTool(
            slug: item.slug,
            iconName: item.iconName,
          ),
          accentColor: accentColor,
          availabilityLabel: isUnavailableInLatestCatalog
              ? l10n.favoriteUnavailableBadge
              : CatalogVisualMapper.executionModeLabel(
                  item.executionMode,
                  l10n,
                ),
          isOfflineCapable:
              !isUnavailableInLatestCatalog && item.isOfflineCapable,
          premiumLabel: item.isPremium ? l10n.premiumLabel : null,
          isFavorite: true,
          favoriteTooltip: l10n.removeFavorite,
          onFavoriteToggle: onRemove,
          onTap: onTap,
        ),
        if (isUnavailableInLatestCatalog) ...[
          const SizedBox(height: AppSpacing.xxs),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text(
              l10n.favoriteUnavailableHint,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.accent),
            ),
          ),
        ],
      ],
    );
  }
}
