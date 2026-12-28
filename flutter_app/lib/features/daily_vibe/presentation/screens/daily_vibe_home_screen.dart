import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/daily_vibe/data/services/daily_vibe_analytics.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_design_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/enums/daily_vibe_enums.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/daily_vibe_notification_provider.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/daily_vibe_providers.dart';
import 'package:techhub_app/features/daily_vibe/presentation/utils/daily_vibe_strings.dart';
import 'package:techhub_app/features/daily_vibe/presentation/widgets/daily_vibe_feed_ad_slot.dart';
import 'package:techhub_app/features/daily_vibe/presentation/widgets/daily_vibe_onboarding_sheet.dart';

/// DailyVibe Home & Quote Feed screen.
/// Publicly browsable without login and consumes zero AI credits.
class DailyVibeHomeScreen extends ConsumerStatefulWidget {
  const DailyVibeHomeScreen({super.key});

  @override
  ConsumerState<DailyVibeHomeScreen> createState() =>
      _DailyVibeHomeScreenState();
}

class _DailyVibeHomeScreenState extends ConsumerState<DailyVibeHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _checkedOnboarding = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      ref
          .read(dailyVibeAnalyticsServiceProvider)
          .record(DailyVibeAnalyticsEvent.dailyVibeOpened);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _maybeShowOnboarding(QuotePreferences prefs) {
    if (_checkedOnboarding || prefs.hasCompletedOnboarding) return;
    _checkedOnboarding = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _openPreferences();
    });
  }

  Future<void> _openPreferences() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const DailyVibeOnboardingSheet(),
    );
  }

  Future<void> _openQuote(Quote quote) async {
    ref
        .read(dailyVibeAnalyticsServiceProvider)
        .record(
          DailyVibeAnalyticsEvent.quoteViewed,
          safeAttributes: {'lang': quote.language.code},
        );
    await ref.read(dailyVibeHistoryProvider.notifier).recordViewed(quote);
    if (!mounted) return;
    context.push(AppRoutes.dailyVibeQuoteDetailPath(quote.id), extra: quote);
  }

  Future<void> _copyQuote(Quote quote, DailyVibeStrings s) async {
    final attribution =
        (quote.authorName != null && quote.authorName!.trim().isNotEmpty)
        ? '\n— ${quote.authorName!.trim()}'
        : '';
    await Clipboard.setData(ClipboardData(text: '${quote.text}$attribution'));
    ref
        .read(dailyVibeAnalyticsServiceProvider)
        .record(DailyVibeAnalyticsEvent.quoteCopied);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(s.copiedFeedback)));
  }

  Future<void> _shareQuote(Quote quote) async {
    ref
        .read(dailyVibeAnalyticsServiceProvider)
        .record(DailyVibeAnalyticsEvent.quoteShared);
    final attribution =
        (quote.authorName != null && quote.authorName!.trim().isNotEmpty)
        ? '\n— ${quote.authorName!.trim()}'
        : '';
    await SharePlus.instance.share(
      ShareParams(text: '${quote.text}$attribution'),
    );
  }

  Future<void> _saveDraftAndNotice(Quote? quote, DailyVibeStrings s) async {
    context.push(AppRoutes.dailyVibeDesigner, extra: quote);
  }

  Future<void> _showAiComingSoon(DailyVibeStrings s) async {
    context.push(AppRoutes.dailyVibeAi);
  }

  Future<void> _openRandomQuote(DailyVibeStrings s) async {
    try {
      final quote = await ref
          .read(dailyVibeFeedControllerProvider.notifier)
          .pickRandomQuote();
      if (quote != null && mounted) {
        await _openQuote(quote);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(s.emptyFeedTitle)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final prefs = ref.watch(dailyVibePreferencesProvider);
    _maybeShowOnboarding(prefs);
    final s = DailyVibeStrings.forLanguage(prefs.selectedLanguage);
    final feed = ref.watch(dailyVibeFeedControllerProvider);
    final feedCtrl = ref.read(dailyVibeFeedControllerProvider.notifier);
    final categoriesAsync = ref.watch(dailyVibeCategoriesProvider);
    final favorites = ref.watch(dailyVibeFavoritesProvider).value ?? [];
    final favIds = favorites.map((q) => q.id).toSet();

    return Scaffold(
      appBar: AppBar(
        title: Text(s.title),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.dailyVibeFavorites),
            tooltip: s.favoritesAction,
            icon: const Icon(Icons.favorite_outline_rounded),
          ),
          IconButton(
            onPressed: () => context.push(AppRoutes.dailyVibeSettings),
            tooltip: s.preferencesTooltip,
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: feedCtrl.refresh,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
          children: [
            if (feed.isFromCache) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: colors.warning.withValues(alpha: 0.14),
                  borderRadius: AppRadii.input,
                  border: Border.all(
                    color: colors.warning.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.cloud_off_rounded,
                      size: 18,
                      color: colors.warning,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        s.offlineBanner,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            // Today's Quote Hero Card
            if (feed.dailyQuote != null) ...[
              _DailyQuoteHeroCard(
                quote: feed.dailyQuote!,
                strings: s,
                isFavorite: favIds.contains(feed.dailyQuote!.id),
                onTap: () => _openQuote(feed.dailyQuote!),
                onFavorite: () {
                  ref
                      .read(dailyVibeAnalyticsServiceProvider)
                      .record(DailyVibeAnalyticsEvent.quoteFavorited);
                  ref
                      .read(dailyVibeFavoritesProvider.notifier)
                      .toggle(feed.dailyQuote!);
                },
                onCopy: () => _copyQuote(feed.dailyQuote!, s),
                onShare: () => _shareQuote(feed.dailyQuote!),
                onDesign: () => _saveDraftAndNotice(feed.dailyQuote, s),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            // Quick actions
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => _openRandomQuote(s),
                  icon: const Icon(Icons.shuffle_rounded, size: 18),
                  label: Text(s.randomQuoteAction),
                ),
                OutlinedButton.icon(
                  onPressed: () => _saveDraftAndNotice(feed.dailyQuote, s),
                  icon: const Icon(Icons.brush_outlined, size: 18),
                  label: Text(s.createQuoteAction),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.push(AppRoutes.dailyVibeFavorites),
                  icon: const Icon(Icons.favorite_outline_rounded, size: 18),
                  label: Text(s.favoritesAction),
                ),
                OutlinedButton.icon(
                  onPressed: () => _showAiComingSoon(s),
                  icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                  label: Text(s.aiQuoteAction),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.push(AppRoutes.dailyVibeTemplates),
                  icon: const Icon(Icons.style_outlined, size: 18),
                  label: Text(s.templatesAction),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            // Language selector
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final lang in QuoteLanguage.values)
                  ChoiceChip(
                    label: Text(lang.nativeLabel),
                    selected: prefs.selectedLanguage == lang,
                    onSelected: (_) => ref
                        .read(dailyVibePreferencesProvider.notifier)
                        .setLanguage(lang),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            // Category selector
            categoriesAsync.when(
              loading: () => const SizedBox(height: 40),
              error: (_, _) => const SizedBox.shrink(),
              data: (categories) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: ChoiceChip(
                        label: Text(s.allCategoriesLabel),
                        selected: feed.activeCategorySlug == null,
                        onSelected: (_) => feedCtrl.selectCategory(null),
                      ),
                    ),
                    for (final cat in categories)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                        child: ChoiceChip(
                          label: Text(
                            cat.localizedName(prefs.selectedLanguage),
                          ),
                          selected: feed.activeCategorySlug == cat.slug,
                          onSelected: (_) {
                            ref
                                .read(dailyVibeAnalyticsServiceProvider)
                                .record(
                                  DailyVibeAnalyticsEvent.categorySelected,
                                  safeAttributes: {'category': cat.slug},
                                );
                            feedCtrl.selectCategory(cat.slug);
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            // Search input (never logged)
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: s.searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          feedCtrl.setSearchQuery('');
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
              textInputAction: TextInputAction.search,
              onSubmitted: feedCtrl.setSearchQuery,
              onChanged: (v) {
                setState(() {});
                if (v.trim().isEmpty) feedCtrl.setSearchQuery('');
              },
            ),
            const SizedBox(height: AppSpacing.md),
            Text(s.recentQuotesLabel, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            if (feed.isLoading && feed.items.isEmpty)
              const Column(
                children: [
                  TechHubSkeleton(height: 168, borderRadius: AppRadii.hero),
                  SizedBox(height: AppSpacing.sm),
                  TechHubSkeleton(height: 112, borderRadius: AppRadii.card),
                  SizedBox(height: AppSpacing.sm),
                  TechHubSkeleton(height: 112, borderRadius: AppRadii.card),
                ],
              )
            else if (feed.errorMessage != null && feed.items.isEmpty)
              TechHubCard(
                child: Column(
                  children: [
                    Text(
                      s.errorLoadFeed,
                      style: theme.textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    FilledButton(
                      onPressed: feedCtrl.refresh,
                      child: Text(s.retryAction),
                    ),
                  ],
                ),
              )
            else if (feed.items.isEmpty)
              TechHubCard(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Column(
                    children: [
                      Icon(
                        Icons.format_quote_rounded,
                        size: 40,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(s.emptyFeedTitle, style: theme.textTheme.titleSmall),
                      const SizedBox(height: 4),
                      Text(
                        s.emptyFeedSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              for (var i = 0; i < feed.items.length; i++) ...[
                _QuoteListCard(
                  quote: feed.items[i],
                  strings: s,
                  isFavorite: favIds.contains(feed.items[i].id),
                  onTap: () => _openQuote(feed.items[i]),
                  onFavorite: () => ref
                      .read(dailyVibeFavoritesProvider.notifier)
                      .toggle(feed.items[i]),
                  onCopy: () => _copyQuote(feed.items[i], s),
                  onShare: () => _shareQuote(feed.items[i]),
                ),
                const SizedBox(height: AppSpacing.sm),
                if ((i + 1) % 5 == 0) const DailyVibeFeedAdSlot(),
              ],
              if (feed.hasMore)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: OutlinedButton(
                    onPressed: feed.isLoadingMore ? null : feedCtrl.loadMore,
                    child: feed.isLoadingMore
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(s.loadMoreAction),
                  ),
                ),
            ],
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

class _DailyQuoteHeroCard extends StatelessWidget {
  const _DailyQuoteHeroCard({
    required this.quote,
    required this.strings,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
    required this.onCopy,
    required this.onShare,
    required this.onDesign,
  });

  final Quote quote;
  final DailyVibeStrings strings;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final VoidCallback onDesign;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = AppModuleColors.of(AppModule.dailyVibe);
    final hasAuthor =
        quote.authorName != null && quote.authorName!.trim().isNotEmpty;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.hero,
        gradient: accent.gradient,
        boxShadow: AppShadows.heroGlow(accent.primary, theme.brightness),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadii.hero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.hero,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      strings.todaysQuoteLabel,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: accent.foregroundOnGradient.withValues(
                          alpha: 0.85,
                        ),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: AppRadii.chip,
                      ),
                      child: Text(
                        quote.categoryName,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accent.foregroundOnGradient,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  quote.text,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: accent.foregroundOnGradient,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (hasAuthor) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '— ${quote.authorName!.trim()}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: accent.foregroundOnGradient.withValues(
                        alpha: 0.88,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    IconButton(
                      onPressed: onFavorite,
                      color: isFavorite
                          ? const Color(0xFFFFE4E6)
                          : accent.foregroundOnGradient,
                      icon: Icon(
                        isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_outline_rounded,
                      ),
                    ),
                    IconButton(
                      onPressed: onCopy,
                      color: accent.foregroundOnGradient,
                      icon: const Icon(Icons.copy_rounded, size: 20),
                    ),
                    IconButton(
                      onPressed: onShare,
                      color: accent.foregroundOnGradient,
                      icon: const Icon(Icons.share_rounded, size: 20),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: onDesign,
                      style: TextButton.styleFrom(
                        foregroundColor: accent.foregroundOnGradient,
                      ),
                      icon: const Icon(Icons.brush_outlined, size: 18),
                      label: Text(strings.designerAction),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuoteListCard extends StatelessWidget {
  const _QuoteListCard({
    required this.quote,
    required this.strings,
    required this.isFavorite,
    required this.onTap,
    required this.onFavorite,
    required this.onCopy,
    required this.onShare,
  });

  final Quote quote;
  final DailyVibeStrings strings;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  final VoidCallback onCopy;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final accent = AppModuleColors.of(AppModule.dailyVibe);
    final hasAuthor =
        quote.authorName != null && quote.authorName!.trim().isNotEmpty;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.card,
        boxShadow: AppShadows.card(theme.brightness),
      ),
      child: TechHubCard(
        backgroundColor: colors.elevatedSurface,
        borderColor: colors.border,
        padding: const EdgeInsets.all(AppSpacing.md),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              quote.text,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
            ),
            if (hasAuthor) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                '— ${quote.authorName!.trim()}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                TechHubBadge(
                  label: quote.categoryName,
                  variant: TechHubBadgeVariant.module,
                  module: AppModule.dailyVibe,
                ),
                const Spacer(),
                IconButton(
                  onPressed: onFavorite,
                  icon: Icon(
                    isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_outline_rounded,
                    color: isFavorite ? accent.secondary : colors.textSecondary,
                    size: 20,
                  ),
                ),
                IconButton(
                  onPressed: onCopy,
                  icon: Icon(
                    Icons.copy_rounded,
                    color: colors.textSecondary,
                    size: 20,
                  ),
                ),
                IconButton(
                  onPressed: onShare,
                  icon: Icon(
                    Icons.share_rounded,
                    color: colors.textSecondary,
                    size: 20,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
