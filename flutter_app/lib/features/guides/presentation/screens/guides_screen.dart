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
import 'package:techhub_app/techhub_icons/app_icons.dart';
import 'package:techhub_app/techhub_icons/techhub_icon.dart';

/// Recovery Guides directory & category view supporting offline Drift caching,
/// dynamic categories, featured spotlight, debounced search, pagination, and bookmarks.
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

  String _formatDate(DateTime utcTime) {
    final local = utcTime.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} $hh:$mm';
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
    final featuredGuides = !guidesState.hasActiveFilter
        ? visibleGuides.where((g) => g.isFeatured).toList(growable: false)
        : const <GuideEntity>[];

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
              final categories = guidesState.categories;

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

                  // Categories / Platform Filter Chips + Featured + Saved
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterChip(
                          avatar: TechHubIcon(
                            guidesState.selectedPlatform == null &&
                                    guidesState.selectedCategorySlug == null &&
                                    !guidesState.featuredOnly &&
                                    !guidesState.bookmarkedOnly
                                ? AppIcons.filterFilled
                                : AppIcons.filter,
                            size: 16,
                          ),
                          label: Text(l10n.allPlatforms),
                          selected:
                              guidesState.selectedPlatform == null &&
                              guidesState.selectedCategorySlug == null &&
                              !guidesState.featuredOnly &&
                              !guidesState.bookmarkedOnly,
                          onSelected: (_) =>
                              ref.read(provider.notifier).clearFilters(),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        if (categories.length > 1 &&
                            widget.initialPlatform == null)
                          for (final category in categories) ...[
                            Builder(
                              builder: (_) {
                                final isSelected =
                                    guidesState.selectedCategorySlug ==
                                    category.slug;
                                final catSvg = GuideVisuals.categorySvgAsset(
                                  category.slug,
                                  filled: isSelected,
                                );
                                return FilterChip(
                                  avatar: catSvg != null
                                      ? TechHubIcon(catSvg, size: 16)
                                      : null,
                                  label: Text(
                                    '${category.name} (${category.guideCount})',
                                  ),
                                  selected: isSelected,
                                  onSelected: (_) => ref
                                      .read(provider.notifier)
                                      .selectCategory(
                                        isSelected ? null : category.slug,
                                      ),
                                );
                              },
                            ),
                            const SizedBox(width: AppSpacing.xs),
                          ]
                        else
                          for (final platform in const [
                            GuidePlatform.whatsapp,
                            GuidePlatform.googleDrive,
                            GuidePlatform.photos,
                            GuidePlatform.android,
                            GuidePlatform.account,
                            GuidePlatform.files,
                            GuidePlatform.backup,
                            GuidePlatform.privacy,
                          ]) ...[
                            Builder(
                              builder: (_) {
                                final isSelected =
                                    guidesState.selectedPlatform == platform;
                                final platSvg = GuideVisuals.platformSvgAsset(
                                  platform,
                                  filled: isSelected,
                                );
                                return FilterChip(
                                  avatar: platSvg != null
                                      ? TechHubIcon(platSvg, size: 16)
                                      : Icon(
                                          GuideVisuals.platformIcon(platform),
                                          size: 16,
                                        ),
                                  label: Text(
                                    GuideVisuals.platformLabel(platform, l10n),
                                  ),
                                  selected: isSelected,
                                  onSelected: (_) => ref
                                      .read(provider.notifier)
                                      .selectPlatform(platform),
                                );
                              },
                            ),
                            const SizedBox(width: AppSpacing.xs),
                          ],
                        FilterChip(
                          avatar: TechHubIcon(
                            guidesState.featuredOnly
                                ? AppIcons.premiumFilled
                                : AppIcons.premium,
                            size: 16,
                          ),
                          label: Text(l10n.guideFeaturedOnlyFilter),
                          selected: guidesState.featuredOnly,
                          onSelected: (_) =>
                              ref.read(provider.notifier).toggleFeaturedOnly(),
                        ),
                        const SizedBox(width: AppSpacing.xs),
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
                          TechHubIcon(
                            AppIcons.offline,
                            size: 18,
                            color: colors.accent,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  l10n.guideCachedOfflineBanner,
                                  style: theme.textTheme.bodySmall,
                                ),
                                if (guidesState.lastUpdatedAt != null)
                                  Text(
                                    '${l10n.updatedLabel}: ${_formatDate(guidesState.lastUpdatedAt!)}',
                                    style: theme.textTheme.labelSmall,
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  if (featuredGuides.isNotEmpty && !guidesState.isLoading) ...[
                    TechHubSectionHeader(title: l10n.guidesFeaturedTitle),
                    const SizedBox(height: AppSpacing.xs),
                    SizedBox(
                      height: 152,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: featuredGuides.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.sm),
                        itemBuilder: (context, idx) {
                          final g = featuredGuides[idx];
                          final accent = GuideVisuals.platformColor(g.platform);
                          return SizedBox(
                            width: 260,
                            child: TechHubCard(
                              onTap: () => context.push(
                                AppRoutes.guideDetailPath(g.slug),
                              ),
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      if (GuideVisuals.platformSvgAsset(
                                            g.platform,
                                          ) !=
                                          null)
                                        TechHubIcon(
                                          GuideVisuals.platformSvgAsset(
                                            g.platform,
                                          )!,
                                          color: accent,
                                          size: 20,
                                        )
                                      else
                                        Icon(
                                          GuideVisuals.platformIcon(g.platform),
                                          color: accent,
                                          size: 20,
                                        ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Expanded(
                                        child: Text(
                                          g.categoryName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(color: accent),
                                        ),
                                      ),
                                      Text(
                                        l10n.guideReadTime(
                                          g.estimatedReadMinutes,
                                        ),
                                        style: theme.textTheme.labelSmall,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    g.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  const Spacer(),
                                  Text(
                                    g.summary,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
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
                        svgIcon: AppIcons.offline,
                        title: l10n.catalogLoadErrorTitle,
                        subtitle: guidesState.error!.message,
                        actionLabel: l10n.retry,
                        actionSvgIcon: AppIcons.refresh,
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
                        actionSvgIcon: AppIcons.close,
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
                        svgIcon: AppIcons.search,
                        illustration: guidesState.selectedPlatform != null
                            ? GuideVisuals.platformIllustration(
                                guidesState.selectedPlatform!,
                              )
                            : AppIllustrations.featureRecovery,
                        title: l10n.noResultsTitle,
                        subtitle: l10n.emptySearchSubtitle,
                        actionLabel: l10n.clearFilters,
                        actionSvgIcon: AppIcons.close,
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
                        illustration: AppIllustrations.featureRecovery,
                        title: l10n.guidesEmptyTitle,
                        subtitle: l10n.guidesEmptySubtitle,
                        actionLabel: l10n.retry,
                        actionSvgIcon: AppIcons.refresh,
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
                            mainAxisExtent: 256,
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

                  if (guidesState.hasMore && !guidesState.isLoading) ...[
                    const SizedBox(height: AppSpacing.md),
                    TechHubSecondaryButton(
                      label: guidesState.isLoadingMore
                          ? l10n.loading
                          : l10n.guideLoadMore,
                      svgIcon: guidesState.isLoadingMore
                          ? null
                          : AppIcons.refresh,
                      isExpanded: true,
                      onPressed: guidesState.isLoadingMore
                          ? null
                          : () => ref.read(provider.notifier).loadMore(),
                    ),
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
