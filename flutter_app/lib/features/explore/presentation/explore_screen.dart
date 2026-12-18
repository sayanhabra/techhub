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

/// Explore screen with interactive category selection, search, and presentation catalog.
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
  DemoToolCategoryId? _selectedCategory;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selectedCategory = _parseCategory(widget.initialCategoryParam);
  }

  @override
  void didUpdateWidget(covariant ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCategoryParam != oldWidget.initialCategoryParam) {
      _selectedCategory = _parseCategory(widget.initialCategoryParam);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  DemoToolCategoryId? _parseCategory(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final id in DemoToolCategoryId.values) {
      if (id.name == raw) return id;
    }
    return null;
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedCategory = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final favorites = ref.watch(demoFavoritesProvider);

    final trimmedQuery = _query.trim().toLowerCase();
    final hasActiveFilter = trimmedQuery.isNotEmpty || _selectedCategory != null;

    final filteredTools = DemoCatalogData.tools.where((tool) {
      final matchesCategory =
          _selectedCategory == null || tool.categoryId == _selectedCategory;
      final matchesQuery = trimmedQuery.isEmpty ||
          tool.title.toLowerCase().contains(trimmedQuery) ||
          tool.subtitle.toLowerCase().contains(trimmedQuery);
      return matchesCategory && matchesQuery;
    }).toList();

    final popularTools =
        DemoCatalogData.tools.where((t) => t.isPopular).toList();
    final recentTools =
        DemoCatalogData.tools.where((t) => t.isRecentlyAdded).toList();

    final screenWidth = MediaQuery.sizeOf(context).width;
    final crossAxisCount = screenWidth >= 900
        ? 3
        : screenWidth >= 560
            ? 3
            : 2;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.explore),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            AppSpacing.sm,
            AppSpacing.screenHorizontal,
            AppSpacing.xl,
          ),
          children: [
            // Clear Phase 3 Demo Catalog Notice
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
                      l10n.demoCatalogNotice,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Search Input
            TechHubSearchBar(
              controller: _searchController,
              hintText: l10n.searchToolsHint,
              autofocus: widget.autofocusSearch,
              onChanged: (value) => setState(() => _query = value),
              onClear: () {
                _searchController.clear();
                setState(() => _query = '');
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // Category Selection Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text(l10n.allCategories),
                    selected: _selectedCategory == null,
                    onSelected: (_) => setState(() => _selectedCategory = null),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  for (final cat in DemoCatalogData.categories) ...[
                    ChoiceChip(
                      label: Text(cat.localizedTitle(l10n)),
                      selected: _selectedCategory == cat.id,
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategory = selected ? cat.id : null;
                        });
                      },
                    ),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),

            if (hasActiveFilter) ...[
              TechHubSectionHeader(
                title: _selectedCategory != null
                    ? DemoCatalogData.categoryById(_selectedCategory!)
                        .localizedTitle(l10n)
                    : l10n.search,
                actionLabel: l10n.clearFilters,
                onActionTap: _clearFilters,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (filteredTools.isEmpty)
                TechHubCard(
                  child: TechHubEmptyState(
                    icon: Icons.search_off_rounded,
                    title: l10n.emptySearchTitle,
                    subtitle: l10n.emptySearchSubtitle,
                    actionLabel: l10n.clearFilters,
                    onAction: _clearFilters,
                  ),
                )
              else
                for (var i = 0; i < filteredTools.length; i++) ...[
                  _buildToolCard(
                    context: context,
                    l10n: l10n,
                    tool: filteredTools[i],
                    isFavorite: favorites.contains(filteredTools[i].slug),
                  ),
                  if (i < filteredTools.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
            ] else ...[
              // Category Grid
              TechHubSectionHeader(title: l10n.toolCategories),
              const SizedBox(height: AppSpacing.sm),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: DemoCatalogData.categories.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: AppSpacing.sm,
                  mainAxisSpacing: AppSpacing.sm,
                  mainAxisExtent: 132,
                ),
                itemBuilder: (context, index) {
                  final cat = DemoCatalogData.categories[index];
                  return TechHubCategoryCard(
                    title: cat.localizedTitle(l10n),
                    countLabel: l10n.toolsCount(cat.toolCount),
                    icon: cat.icon,
                    accentColor: cat.accentColor,
                    isSelected: _selectedCategory == cat.id,
                    onTap: () => setState(() => _selectedCategory = cat.id),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sectionGap),

              // Popular Tools
              TechHubSectionHeader(title: l10n.popularTools),
              const SizedBox(height: AppSpacing.sm),
              for (var i = 0; i < popularTools.length; i++) ...[
                _buildToolCard(
                  context: context,
                  l10n: l10n,
                  tool: popularTools[i],
                  isFavorite: favorites.contains(popularTools[i].slug),
                ),
                if (i < popularTools.length - 1)
                  const SizedBox(height: AppSpacing.sm),
              ],
              const SizedBox(height: AppSpacing.sectionGap),

              // Recently Added
              TechHubSectionHeader(title: l10n.recentlyAdded),
              const SizedBox(height: AppSpacing.sm),
              for (var i = 0; i < recentTools.length; i++) ...[
                _buildToolCard(
                  context: context,
                  l10n: l10n,
                  tool: recentTools[i],
                  isFavorite: favorites.contains(recentTools[i].slug),
                  heroSuffix: '-recent',
                ),
                if (i < recentTools.length - 1)
                  const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildToolCard({
    required BuildContext context,
    required AppLocalizations l10n,
    required DemoTool tool,
    required bool isFavorite,
    String heroSuffix = '',
  }) {
    final category = DemoCatalogData.categoryById(tool.categoryId);
    final heroTag = 'explore-tool-${tool.slug}$heroSuffix';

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
      favoriteTooltip: isFavorite ? l10n.removeFavorite : l10n.favorites,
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
