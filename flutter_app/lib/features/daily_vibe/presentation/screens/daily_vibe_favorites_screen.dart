import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_entity.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/daily_vibe_providers.dart';
import 'package:techhub_app/features/daily_vibe/presentation/utils/daily_vibe_strings.dart';

/// Offline-first DailyVibe Favorites & Recently Viewed Quotes screen.
class DailyVibeFavoritesScreen extends ConsumerStatefulWidget {
  const DailyVibeFavoritesScreen({super.key});

  @override
  ConsumerState<DailyVibeFavoritesScreen> createState() =>
      _DailyVibeFavoritesScreenState();
}

class _DailyVibeFavoritesScreenState
    extends ConsumerState<DailyVibeFavoritesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openQuote(Quote quote) {
    context.push(AppRoutes.dailyVibeQuoteDetailPath(quote.id), extra: quote);
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(dailyVibePreferencesProvider);
    final s = DailyVibeStrings.forLanguage(prefs.selectedLanguage);
    final query = _searchController.text.trim().toLowerCase();
    final favoritesAsync = ref.watch(dailyVibeFavoritesProvider);
    final historyAsync = ref.watch(dailyVibeHistoryProvider);
    final colors = context.techHubColors;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(s.favoritesAction),
          bottom: TabBar(
            tabs: [
              Tab(text: s.favoritesAction),
              Tab(text: s.historyTabLabel),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenHorizontal,
                AppSpacing.sm,
                AppSpacing.screenHorizontal,
                AppSpacing.xs,
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: s.searchSavedHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: query.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  favoritesAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Center(child: Text('$err')),
                    data: (items) {
                      final filtered = query.isEmpty
                          ? items
                          : items
                                .where(
                                  (q) =>
                                      q.text.toLowerCase().contains(query) ||
                                      q.categoryName.toLowerCase().contains(
                                        query,
                                      ),
                                )
                                .toList(growable: false);
                      if (filtered.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.favorite_outline_rounded,
                                  size: 44,
                                  color: colors.textSecondary,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(s.emptyFavoritesTitle),
                                const SizedBox(height: 4),
                                Text(
                                  s.emptyFavoritesSubtitle,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.all(
                          AppSpacing.screenHorizontal,
                        ),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.xs),
                        itemBuilder: (_, idx) {
                          final q = filtered[idx];
                          return DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: AppRadii.card,
                              boxShadow: AppShadows.card(
                                Theme.of(context).brightness,
                              ),
                            ),
                            child: TechHubCard(
                              backgroundColor: colors.elevatedSurface,
                              borderColor: colors.border,
                              padding: EdgeInsets.zero,
                              child: ListTile(
                                onTap: () => _openQuote(q),
                                title: Text(
                                  q.text,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  '${q.categoryName} • ${q.language.nativeLabel}',
                                ),
                                trailing: IconButton(
                                  icon: Icon(
                                    Icons.favorite_rounded,
                                    color: AppModuleColors.of(
                                      AppModule.dailyVibe,
                                    ).secondary,
                                  ),
                                  onPressed: () => ref
                                      .read(dailyVibeFavoritesProvider.notifier)
                                      .toggle(q),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  historyAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Center(child: Text('$err')),
                    data: (entries) {
                      final filtered = query.isEmpty
                          ? entries
                          : entries
                                .where(
                                  (h) => h.quote.text.toLowerCase().contains(
                                    query,
                                  ),
                                )
                                .toList(growable: false);
                      if (filtered.isEmpty) {
                        return Center(child: Text(s.emptyHistoryTitle));
                      }
                      return Column(
                        children: [
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () => ref
                                  .read(dailyVibeHistoryProvider.notifier)
                                  .clearAll(),
                              icon: const Icon(Icons.delete_sweep_outlined),
                              label: Text(s.clearHistoryAction),
                            ),
                          ),
                          Expanded(
                            child: ListView.separated(
                              padding: const EdgeInsets.all(
                                AppSpacing.screenHorizontal,
                              ),
                              itemCount: filtered.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: AppSpacing.xs),
                              itemBuilder: (_, idx) {
                                final h = filtered[idx];
                                return DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: AppRadii.card,
                                    boxShadow: AppShadows.card(
                                      Theme.of(context).brightness,
                                    ),
                                  ),
                                  child: TechHubCard(
                                    backgroundColor: colors.elevatedSurface,
                                    borderColor: colors.border,
                                    padding: EdgeInsets.zero,
                                    child: ListTile(
                                      onTap: () => _openQuote(h.quote),
                                      title: Text(
                                        h.quote.text,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      subtitle: Text(h.quote.categoryName),
                                      trailing: IconButton(
                                        icon: const Icon(Icons.close_rounded),
                                        onPressed: () => ref
                                            .read(
                                              dailyVibeHistoryProvider.notifier,
                                            )
                                            .removeEntry(h.quoteId),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
