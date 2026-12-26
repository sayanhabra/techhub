import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/widgets/document_lab_entry_card.dart';
import 'package:techhub_app/features/ai_writing_lab/presentation/widgets/writing_cards.dart';
import 'package:techhub_app/features/catalog/domain/catalog_bootstrap.dart';
import 'package:techhub_app/features/catalog/domain/catalog_tool.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/catalog_bootstrap_controller.dart';
import 'package:techhub_app/features/catalog/presentation/controllers/explore_catalog_controller.dart';
import 'package:techhub_app/features/catalog/presentation/utils/catalog_visual_mapper.dart';
import 'package:techhub_app/features/daily_vibe/presentation/widgets/daily_vibe_promo_card.dart';
import 'package:techhub_app/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Explore screen connected to live FastAPI catalog categories and tools,
/// supporting category filtering, debounced client-side search, and pull-to-refresh.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({
    super.key,
    this.initialCategoryParam,
    this.autofocusSearch = false,
  });

  final String? initialCategoryParam;
  final bool autofocusSearch;

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialCategoryParam != null &&
        widget.initialCategoryParam!.isNotEmpty) {
      Future.microtask(() {
        if (!mounted) return;
        ref
            .read(exploreCatalogControllerProvider.notifier)
            .selectCategory(widget.initialCategoryParam);
      });
    }
  }

  @override
  void didUpdateWidget(covariant ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCategoryParam != oldWidget.initialCategoryParam &&
        widget.initialCategoryParam != null) {
      Future.microtask(() {
        if (!mounted) return;
        ref
            .read(exploreCatalogControllerProvider.notifier)
            .selectCategory(widget.initialCategoryParam);
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    await Future.wait([
      ref.read(catalogBootstrapControllerProvider.notifier).refresh(),
      ref.read(exploreCatalogControllerProvider.notifier).refresh(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final bootstrapAsync = ref.watch(catalogBootstrapControllerProvider);
    final exploreState = ref.watch(exploreCatalogControllerProvider);

    if (_searchController.text != exploreState.searchQuery) {
      _searchController.value = TextEditingValue(
        text: exploreState.searchQuery,
        selection: TextSelection.collapsed(
          offset: exploreState.searchQuery.length,
        ),
      );
    }

    final bootstrap = bootstrapAsync.asData?.value;
    final categories = bootstrap?.categories ?? const [];
    final visibleTools = exploreState.filteredTools;

    final screenWidth = MediaQuery.sizeOf(context).width;
    final crossAxisCount = screenWidth >= 900
        ? 3
        : screenWidth >= 560
        ? 3
        : 2;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.explore)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              AppSpacing.sm,
              AppSpacing.screenHorizontal,
              AppSpacing.xl,
            ),
            children: [
              const DailyVibePromoCard(),
              const SizedBox(height: AppSpacing.sm),
              const DocumentLabEntryCard(),
              const SizedBox(height: AppSpacing.sm),
              const WritingLabEntryCard(),
              const SizedBox(height: AppSpacing.md),
              // Transparent notice: live catalog + client-side text search
              TechHubCard(
                backgroundColor: colors.surfaceVariant,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    TechHubIcon(
                      AppIcons.information,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        l10n.clientSearchNotice,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Debounced Search Input
              TechHubSearchBar(
                controller: _searchController,
                hintText: l10n.searchToolsHint,
                autofocus: widget.autofocusSearch,
                onChanged: (value) => ref
                    .read(exploreCatalogControllerProvider.notifier)
                    .setSearchQuery(value),
                onClear: () {
                  _searchController.clear();
                  ref
                      .read(exploreCatalogControllerProvider.notifier)
                      .clearSearchQuery();
                },
              ),
              const SizedBox(height: AppSpacing.md),

              // Category Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      avatar: TechHubIcon(
                        exploreState.selectedCategorySlug == null
                            ? AppIcons.filterFilled
                            : AppIcons.filter,
                        size: 16,
                      ),
                      label: Text(l10n.allCategories),
                      selected: exploreState.selectedCategorySlug == null,
                      onSelected: (_) => ref
                          .read(exploreCatalogControllerProvider.notifier)
                          .selectCategory(null),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    for (final cat in categories) ...[
                      Builder(
                        builder: (context) {
                          final isSelected =
                              exploreState.selectedCategorySlug == cat.slug;
                          final chipSvg =
                              CatalogVisualMapper.svgAssetForCategory(
                                slug: cat.slug,
                                iconName: cat.iconName,
                                filled: isSelected,
                              );
                          return ChoiceChip(
                            avatar: chipSvg != null
                                ? TechHubIcon(chipSvg, size: 16)
                                : null,
                            label: Text(cat.name),
                            selected: isSelected,
                            onSelected: (selected) => ref
                                .read(exploreCatalogControllerProvider.notifier)
                                .selectCategory(selected ? cat.slug : null),
                          );
                        },
                      ),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sectionGap),

              // Optional Category Grid when viewing all without search query
              if (!exploreState.hasActiveFilter && categories.isNotEmpty) ...[
                TechHubSectionHeader(title: l10n.toolCategories),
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
                    final count = bootstrap?.toolCountForCategory(cat.id) ?? 0;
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
                      isSelected: exploreState.selectedCategorySlug == cat.slug,
                      onTap: () => ref
                          .read(exploreCatalogControllerProvider.notifier)
                          .selectCategory(cat.slug),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.sectionGap),
              ],

              // Tools Header
              TechHubSectionHeader(
                title: exploreState.selectedCategorySlug != null
                    ? categories
                              .where(
                                (c) =>
                                    c.slug == exploreState.selectedCategorySlug,
                              )
                              .map((c) => c.name)
                              .firstOrNull ??
                          l10n.exploreTools
                    : l10n.exploreTools,
                actionLabel: exploreState.hasActiveFilter
                    ? l10n.clearFilters
                    : null,
                onActionTap: exploreState.hasActiveFilter
                    ? () {
                        _searchController.clear();
                        ref
                            .read(exploreCatalogControllerProvider.notifier)
                            .clearFilters();
                      }
                    : null,
              ),
              const SizedBox(height: AppSpacing.sm),

              if (exploreState.isLoading)
                TechHubCard(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.lg,
                    ),
                    child: TechHubLoadingIndicator(label: l10n.loading),
                  ),
                )
              else if (exploreState.error != null)
                TechHubCard(
                  child: TechHubEmptyState(
                    icon: Icons.cloud_off_rounded,
                    svgIcon: AppIcons.offline,
                    title: l10n.catalogLoadErrorTitle,
                    subtitle: exploreState.error!.message,
                    actionLabel: l10n.retry,
                    actionSvgIcon: AppIcons.refresh,
                    onAction: () => ref
                        .read(exploreCatalogControllerProvider.notifier)
                        .refresh(),
                  ),
                )
              else if (visibleTools.isEmpty && exploreState.hasActiveFilter)
                TechHubCard(
                  child: TechHubEmptyState(
                    icon: Icons.search_off_rounded,
                    svgIcon: AppIcons.search,
                    illustration: CatalogVisualMapper.illustrationForCategory(
                      exploreState.selectedCategorySlug,
                    ),
                    title: l10n.noResultsTitle,
                    subtitle: l10n.emptySearchSubtitle,
                    actionLabel: l10n.clearFilters,
                    actionSvgIcon: AppIcons.close,
                    onAction: () {
                      _searchController.clear();
                      ref
                          .read(exploreCatalogControllerProvider.notifier)
                          .clearFilters();
                    },
                  ),
                )
              else if (visibleTools.isEmpty)
                TechHubCard(
                  child: TechHubEmptyState(
                    icon: Icons.apps_outage_rounded,
                    illustration: AppIllustrations.featureProductivity,
                    title: l10n.noToolsAvailableTitle,
                    subtitle: l10n.noToolsAvailableSubtitle,
                    actionLabel: l10n.retry,
                    actionSvgIcon: AppIcons.refresh,
                    onAction: () => ref
                        .read(exploreCatalogControllerProvider.notifier)
                        .refresh(),
                  ),
                )
              else
                for (var i = 0; i < visibleTools.length; i++) ...[
                  _ExploreToolCardItem(
                    tool: visibleTools[i],
                    bootstrap: bootstrap,
                  ),
                  if (i < visibleTools.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ExploreToolCardItem extends ConsumerWidget {
  const _ExploreToolCardItem({required this.tool, required this.bootstrap});

  final CatalogTool tool;
  final CatalogBootstrap? bootstrap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final category = bootstrap?.categoryById(tool.categoryId);
    final accentColor = category != null
        ? CatalogVisualMapper.parseAccentColor(category.accentHex)
        : Theme.of(context).colorScheme.primary;
    final heroTag = 'explore-tool-${tool.slug}';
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
