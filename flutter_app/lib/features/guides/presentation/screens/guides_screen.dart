import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/guides/domain/entities/guide_entity.dart';
import 'package:techhub_app/features/guides/presentation/controllers/guides_controller.dart';
import 'package:techhub_app/features/guides/presentation/widgets/guide_card.dart';
import 'package:techhub_app/features/guides/presentation/widgets/guide_visuals.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Recovery Guides directory & category view supporting offline Drift caching,
/// platform filters, debounced search, and per-account bookmarks.
class GuidesScreen extends ConsumerStatefulWidget {
  const GuidesScreen({super.key, this.initialPlatform});

  final GuidePlatform? initialPlatform;

  @override
  ConsumerState<GuidesScreen> createState() => _GuidesScreenState();
}

class _GuidesScreenState extends ConsumerState<GuidesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;

    final provider = guidesControllerProvider(widget.initialPlatform);
    final guidesState = ref.watch(provider);
    final bookmarkedSlugs =
        ref.watch(bookmarkedGuideSlugsProvider).asData?.value ??
        const <String>{};
    final visibleGuides = guidesState.filtered(bookmarkedSlugs);

    final screenTitle = widget.initialPlatform != null
        ? '${l10n.guidesTitle} • ${GuideVisuals.platformLabel(widget.initialPlatform!, l10n)}'
        : l10n.guidesTitle;

    return Scaffold(
      appBar: AppBar(title: Text(screenTitle)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(provider.notifier).refresh(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth >= 720;

              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
                children: [
                  Text(l10n.guidesSubtitle, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: AppSpacing.md),
                  TechHubSearchBar(
                    controller: _searchController,
                    hintText: l10n.searchGuidesHint,
                    onChanged: (value) =>
                        ref.read(provider.notifier).setSearchQuery(value),
                    onClear: () {
                      _searchController.clear();
                      ref.read(provider.notifier).setSearchQuery('');
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Platform Category Chips + Saved Filter
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterChip(
                          label: Text(l10n.allPlatforms),
                          selected:
                              guidesState.selectedPlatform == null &&
                              !guidesState.bookmarkedOnly,
                          onSelected: (_) =>
                              ref.read(provider.notifier).selectPlatform(null),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        for (final platform in GuidePlatform.values) ...[
                          FilterChip(
                            avatar: Icon(
                              GuideVisuals.platformIcon(platform),
                              size: 16,
                            ),
                            label: Text(
                              GuideVisuals.platformLabel(platform, l10n),
                            ),
                            selected: guidesState.selectedPlatform == platform,
                            onSelected: (_) => ref
                                .read(provider.notifier)
                                .selectPlatform(platform),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                        ],
                        FilterChip(
                          avatar: const Icon(Icons.bookmark_rounded, size: 16),
                          label: Text(l10n.savedBookmarksFilter),
                          selected: guidesState.bookmarkedOnly,
                          onSelected: (_) => ref
                              .read(provider.notifier)
                              .toggleBookmarkedOnly(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  if (guidesState.isFromCache &&
                      guidesState.guides.isNotEmpty) ...[
                    TechHubCard(
                      backgroundColor: colors.surfaceVariant,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.offline_pin_outlined,
                            size: 18,
                            color: colors.accent,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              l10n.guideCachedOfflineBanner,
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  if (guidesState.isLoading)
                    TechHubCard(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.lg,
                        ),
                        child: TechHubLoadingIndicator(label: l10n.loading),
                      ),
                    )
                  else if (guidesState.error != null)
                    TechHubCard(
                      child: TechHubEmptyState(
                        icon: Icons.cloud_off_rounded,
                        title: l10n.catalogLoadErrorTitle,
                        subtitle: guidesState.error!.message,
                        actionLabel: l10n.retry,
                        onAction: () => ref.read(provider.notifier).refresh(),
                      ),
                    )
                  else if (visibleGuides.isEmpty &&
                      guidesState.bookmarkedOnly &&
                      guidesState.searchQuery.trim().isEmpty)
                    TechHubCard(
                      child: TechHubEmptyState(
                        icon: Icons.bookmark_border_rounded,
                        title: l10n.guidesNoBookmarksTitle,
                        subtitle: l10n.guidesNoBookmarksSubtitle,
                        actionLabel: l10n.clearFilters,
                        onAction: () {
                          _searchController.clear();
                          ref.read(provider.notifier).clearFilters();
                        },
                      ),
                    )
                  else if (visibleGuides.isEmpty && guidesState.hasActiveFilter)
                    TechHubCard(
                      child: TechHubEmptyState(
                        icon: Icons.search_off_rounded,
                        title: l10n.noResultsTitle,
                        subtitle: l10n.emptySearchSubtitle,
                        actionLabel: l10n.clearFilters,
                        onAction: () {
                          _searchController.clear();
                          ref.read(provider.notifier).clearFilters();
                        },
                      ),
                    )
                  else if (visibleGuides.isEmpty)
                    TechHubCard(
                      child: TechHubEmptyState(
                        icon: Icons.menu_book_outlined,
                        title: l10n.guidesEmptyTitle,
                        subtitle: l10n.guidesEmptySubtitle,
                        actionLabel: l10n.retry,
                        onAction: () => ref.read(provider.notifier).refresh(),
                      ),
                    )
                  else if (isTablet)
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: visibleGuides.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: AppSpacing.md,
                            mainAxisSpacing: AppSpacing.md,
                            mainAxisExtent: 224,
                          ),
                      itemBuilder: (context, index) => _buildCard(
                        context,
                        visibleGuides[index],
                        bookmarkedSlugs,
                        provider,
                        l10n,
                      ),
                    )
                  else
                    for (var i = 0; i < visibleGuides.length; i++) ...[
                      _buildCard(
                        context,
                        visibleGuides[i],
                        bookmarkedSlugs,
                        provider,
                        l10n,
                      ),
                      if (i < visibleGuides.length - 1)
                        const SizedBox(height: AppSpacing.sm),
                    ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCard(
    BuildContext context,
    GuideEntity guide,
    Set<String> bookmarkedSlugs,
    GuidesControllerProvider provider,
    AppLocalizations l10n,
  ) {
    final isBookmarked = bookmarkedSlugs.contains(guide.slug);
    return GuideCard(
      guide: guide,
      isBookmarked: isBookmarked,
      onTap: () => context.push(AppRoutes.guideDetailPath(guide.slug)),
      onBookmarkToggle: () async {
        final added = await ref.read(provider.notifier).toggleBookmark(guide);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                added
                    ? l10n.guideBookmarkedNotice
                    : l10n.guideUnbookmarkedNotice,
              ),
            ),
          );
      },
    );
  }
}
