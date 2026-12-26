import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/core/providers/shared_preferences_provider.dart';
import 'package:techhub_app/features/daily_vibe/data/datasources/daily_vibe_local_datasource.dart';
import 'package:techhub_app/features/daily_vibe/data/datasources/daily_vibe_remote_datasource.dart';
import 'package:techhub_app/features/daily_vibe/data/repositories/daily_vibe_repository_impl.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_design_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_interaction_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/enums/daily_vibe_enums.dart';
import 'package:techhub_app/features/daily_vibe/domain/repositories/daily_vibe_repository.dart';

// ---------------------------------------------------------------------------
// Infrastructure DI
// ---------------------------------------------------------------------------

final dailyVibeLocalDatasourceProvider = Provider<DailyVibeLocalDatasource>((
  ref,
) {
  return SharedPrefsDailyVibeLocalDatasource(
    ref.watch(sharedPreferencesProvider),
  );
});

final dailyVibeRemoteDatasourceProvider = Provider<DailyVibeRemoteDatasource>((
  ref,
) {
  return DailyVibeRemoteDatasource(ref.watch(dioProvider));
});

final dailyVibeRepositoryProvider = Provider<DailyVibeRepository>((ref) {
  return DailyVibeRepositoryImpl(
    remote: ref.watch(dailyVibeRemoteDatasourceProvider),
    local: ref.watch(dailyVibeLocalDatasourceProvider),
  );
});

// ---------------------------------------------------------------------------
// Preferences, language, categories, and notification preferences
// ---------------------------------------------------------------------------

class DailyVibePreferencesController extends Notifier<QuotePreferences> {
  @override
  QuotePreferences build() {
    Future.microtask(_hydrate);
    return const QuotePreferences();
  }

  Future<void> _hydrate() async {
    final loaded = await ref.read(dailyVibeRepositoryProvider).getPreferences();
    if (ref.mounted) {
      state = loaded;
    }
  }

  Future<void> setLanguage(QuoteLanguage language) async {
    final next = state.copyWith(selectedLanguage: language);
    state = next;
    await ref.read(dailyVibeRepositoryProvider).savePreferences(next);
  }

  Future<void> setSelectedCategories(List<String> slugs) async {
    final next = state.copyWith(
      selectedCategories: List<String>.unmodifiable(slugs),
    );
    state = next;
    await ref.read(dailyVibeRepositoryProvider).savePreferences(next);
  }

  Future<void> toggleCategory(String slug) async {
    final current = state.selectedCategories;
    final next = current.contains(slug)
        ? current.where((s) => s != slug).toList()
        : [...current, slug];
    await setSelectedCategories(next);
  }

  Future<void> setNotificationSchedule({
    required bool enabled,
    required int hour,
    required int minute,
  }) async {
    final next = state.copyWith(
      dailyNotificationEnabled: enabled,
      notificationHour: hour,
      notificationMinute: minute,
    );
    state = next;
    await ref.read(dailyVibeRepositoryProvider).savePreferences(next);
  }

  Future<void> savePreferences(QuotePreferences next) async {
    state = next;
    await ref.read(dailyVibeRepositoryProvider).savePreferences(next);
  }

  Future<void> completeOnboarding({
    required QuoteLanguage language,
    required List<String> categories,
  }) async {
    final next = state.copyWith(
      selectedLanguage: language,
      selectedCategories: List<String>.unmodifiable(categories),
      hasCompletedOnboarding: true,
    );
    state = next;
    await ref.read(dailyVibeRepositoryProvider).savePreferences(next);
  }
}

final dailyVibePreferencesProvider =
    NotifierProvider<DailyVibePreferencesController, QuotePreferences>(
      DailyVibePreferencesController.new,
    );

final dailyVibeSelectedLanguageProvider = Provider<QuoteLanguage>((ref) {
  return ref.watch(
    dailyVibePreferencesProvider.select((p) => p.selectedLanguage),
  );
});

final dailyVibeSelectedCategoriesProvider = Provider<List<String>>((ref) {
  return ref.watch(
    dailyVibePreferencesProvider.select((p) => p.selectedCategories),
  );
});

final dailyVibeNotificationPreferencesProvider =
    Provider<({bool enabled, int hour, int minute})>((ref) {
      return ref.watch(
        dailyVibePreferencesProvider.select(
          (p) => (
            enabled: p.dailyNotificationEnabled,
            hour: p.notificationHour,
            minute: p.notificationMinute,
          ),
        ),
      );
    });

// ---------------------------------------------------------------------------
// Categories, Quote Feed, and Daily Quote
// ---------------------------------------------------------------------------

final dailyVibeCategoriesProvider = FutureProvider<List<QuoteCategory>>((ref) {
  final lang = ref.watch(dailyVibeSelectedLanguageProvider);
  return ref.watch(dailyVibeRepositoryProvider).fetchCategories(language: lang);
});

final dailyVibeFeedProvider = FutureProvider<QuoteFeedPage>((ref) {
  final lang = ref.watch(dailyVibeSelectedLanguageProvider);
  final selectedCats = ref.watch(dailyVibeSelectedCategoriesProvider);
  final categoryFilter = selectedCats.length == 1 ? selectedCats.first : null;
  return ref
      .watch(dailyVibeRepositoryProvider)
      .fetchFeed(language: lang, categorySlug: categoryFilter);
});

final dailyVibeDailyQuoteProvider = Provider<AsyncValue<Quote?>>((ref) {
  return ref.watch(dailyVibeFeedProvider).whenData((page) => page.dailyQuote);
});

// ---------------------------------------------------------------------------
// Interactive Paginated Feed State (Search, Category, Refresh, Random)
// ---------------------------------------------------------------------------

@immutable
class DailyVibeFeedState {
  const DailyVibeFeedState({
    this.items = const [],
    this.dailyQuote,
    this.total = 0,
    this.activeCategorySlug,
    this.searchQuery = '',
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isFromCache = false,
    this.errorMessage,
  });

  static const int pageSize = 20;

  final List<Quote> items;
  final Quote? dailyQuote;
  final int total;
  final String? activeCategorySlug;
  final String searchQuery;
  final bool isLoading;
  final bool isLoadingMore;
  final bool isFromCache;
  final String? errorMessage;

  bool get hasMore => items.length < total && !isFromCache;

  DailyVibeFeedState copyWith({
    List<Quote>? items,
    Quote? dailyQuote,
    bool clearDailyQuote = false,
    int? total,
    String? activeCategorySlug,
    bool clearCategory = false,
    String? searchQuery,
    bool? isLoading,
    bool? isLoadingMore,
    bool? isFromCache,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DailyVibeFeedState(
      items: items ?? this.items,
      dailyQuote: clearDailyQuote ? null : (dailyQuote ?? this.dailyQuote),
      total: total ?? this.total,
      activeCategorySlug: clearCategory
          ? null
          : (activeCategorySlug ?? this.activeCategorySlug),
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isFromCache: isFromCache ?? this.isFromCache,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class DailyVibeFeedController extends Notifier<DailyVibeFeedState> {
  @override
  DailyVibeFeedState build() {
    ref.watch(dailyVibeSelectedLanguageProvider);
    Future.microtask(refresh);
    return const DailyVibeFeedState(isLoading: true);
  }

  Future<void> refresh() async {
    final lang = ref.read(dailyVibeSelectedLanguageProvider);
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final page = await ref
          .read(dailyVibeRepositoryProvider)
          .fetchFeed(
            language: lang,
            categorySlug: state.activeCategorySlug,
            query: state.searchQuery.trim().isEmpty ? null : state.searchQuery,
            limit: DailyVibeFeedState.pageSize,
            offset: 0,
          );
      if (!ref.mounted) return;
      state = state.copyWith(
        items: page.items,
        dailyQuote: page.dailyQuote,
        clearDailyQuote: page.dailyQuote == null,
        total: page.total,
        isFromCache: page.isFromCache,
        isLoading: false,
        isLoadingMore: false,
        clearError: true,
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        errorMessage: ApiException.fromObject(error).message,
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;
    final lang = ref.read(dailyVibeSelectedLanguageProvider);
    state = state.copyWith(isLoadingMore: true, clearError: true);
    try {
      final page = await ref
          .read(dailyVibeRepositoryProvider)
          .fetchFeed(
            language: lang,
            categorySlug: state.activeCategorySlug,
            query: state.searchQuery.trim().isEmpty ? null : state.searchQuery,
            limit: DailyVibeFeedState.pageSize,
            offset: state.items.length,
          );
      if (!ref.mounted) return;
      final seen = state.items.map((e) => e.id).toSet();
      final merged = [
        ...state.items,
        ...page.items.where((e) => seen.add(e.id)),
      ];
      state = state.copyWith(
        items: merged,
        total: page.total,
        isFromCache: page.isFromCache,
        isLoadingMore: false,
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoadingMore: false,
        errorMessage: ApiException.fromObject(error).message,
      );
    }
  }

  Future<void> selectCategory(String? slug) async {
    if (state.activeCategorySlug == slug) return;
    state = state.copyWith(
      activeCategorySlug: slug,
      clearCategory: slug == null,
    );
    await refresh();
  }

  Future<void> setSearchQuery(String query) async {
    state = state.copyWith(searchQuery: query);
    await refresh();
  }

  Future<Quote?> pickRandomQuote() async {
    final lang = ref.read(dailyVibeSelectedLanguageProvider);
    return ref
        .read(dailyVibeRepositoryProvider)
        .fetchRandomQuote(
          language: lang,
          categorySlug: state.activeCategorySlug,
        );
  }
}

final dailyVibeFeedControllerProvider =
    NotifierProvider<DailyVibeFeedController, DailyVibeFeedState>(
      DailyVibeFeedController.new,
    );

// ---------------------------------------------------------------------------
// Local-only Favorites & Recently Viewed Quote History
// ---------------------------------------------------------------------------

class DailyVibeFavoritesController extends AsyncNotifier<List<Quote>> {
  @override
  Future<List<Quote>> build() {
    return ref.watch(dailyVibeRepositoryProvider).getFavorites();
  }

  Future<void> toggle(Quote quote) async {
    final repo = ref.read(dailyVibeRepositoryProvider);
    await repo.toggleFavorite(quote);
    if (ref.mounted) {
      state = AsyncData(await repo.getFavorites());
    }
  }
}

final dailyVibeFavoritesProvider =
    AsyncNotifierProvider<DailyVibeFavoritesController, List<Quote>>(
      DailyVibeFavoritesController.new,
    );

class DailyVibeHistoryController extends AsyncNotifier<List<QuoteHistory>> {
  @override
  Future<List<QuoteHistory>> build() {
    return ref.watch(dailyVibeRepositoryProvider).getRecentHistory();
  }

  Future<void> recordViewed(Quote quote) async {
    final repo = ref.read(dailyVibeRepositoryProvider);
    await repo.recordViewedQuote(quote);
    if (ref.mounted) {
      state = AsyncData(await repo.getRecentHistory());
    }
  }

  Future<void> removeEntry(String quoteId) async {
    final repo = ref.read(dailyVibeRepositoryProvider);
    await repo.removeHistoryEntry(quoteId);
    if (ref.mounted) {
      state = AsyncData(await repo.getRecentHistory());
    }
  }

  Future<void> clearAll() async {
    final repo = ref.read(dailyVibeRepositoryProvider);
    await repo.clearHistory();
    if (ref.mounted) {
      state = const AsyncData([]);
    }
  }
}

final dailyVibeHistoryProvider =
    AsyncNotifierProvider<DailyVibeHistoryController, List<QuoteHistory>>(
      DailyVibeHistoryController.new,
    );

// ---------------------------------------------------------------------------
// Designer State (Drafts kept locally on-device)
// ---------------------------------------------------------------------------

@immutable
class DailyVibeDesignerState {
  const DailyVibeDesignerState({
    this.activeDraft,
    this.savedDrafts = const [],
    this.isSaving = false,
  });

  final QuoteDesign? activeDraft;
  final List<QuoteDesign> savedDrafts;
  final bool isSaving;

  DailyVibeDesignerState copyWith({
    QuoteDesign? activeDraft,
    bool clearActiveDraft = false,
    List<QuoteDesign>? savedDrafts,
    bool? isSaving,
  }) {
    return DailyVibeDesignerState(
      activeDraft: clearActiveDraft ? null : (activeDraft ?? this.activeDraft),
      savedDrafts: savedDrafts ?? this.savedDrafts,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

class DailyVibeDesignerController extends Notifier<DailyVibeDesignerState> {
  @override
  DailyVibeDesignerState build() {
    Future.microtask(_loadDrafts);
    return const DailyVibeDesignerState();
  }

  Future<void> _loadDrafts() async {
    final drafts = await ref
        .read(dailyVibeRepositoryProvider)
        .getDesignDrafts();
    if (ref.mounted) {
      state = state.copyWith(savedDrafts: drafts);
    }
  }

  void setActiveDraft(QuoteDesign draft) {
    state = state.copyWith(activeDraft: draft);
  }

  Future<void> saveActiveDraft() async {
    final draft = state.activeDraft;
    if (draft == null || state.isSaving) return;
    state = state.copyWith(isSaving: true);
    try {
      final repo = ref.read(dailyVibeRepositoryProvider);
      await repo.saveDesignDraft(draft);
      final updated = await repo.getDesignDrafts();
      if (ref.mounted) {
        state = state.copyWith(savedDrafts: updated, isSaving: false);
      }
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isSaving: false);
      }
    }
  }

  Future<void> deleteDraft(String draftId) async {
    final repo = ref.read(dailyVibeRepositoryProvider);
    await repo.deleteDesignDraft(draftId);
    final updated = await repo.getDesignDrafts();
    if (ref.mounted) {
      state = state.copyWith(savedDrafts: updated);
    }
  }
}

final dailyVibeDesignerProvider =
    NotifierProvider<DailyVibeDesignerController, DailyVibeDesignerState>(
      DailyVibeDesignerController.new,
    );

// ---------------------------------------------------------------------------
// AI Generation State (Foundation — server endpoint returns HTTP 501 in 13.1)
// ---------------------------------------------------------------------------

@immutable
class DailyVibeGenerationState {
  const DailyVibeGenerationState({
    this.isGenerating = false,
    this.lastResult,
    this.errorMessage,
  });

  final bool isGenerating;
  final QuoteGenerationResult? lastResult;
  final String? errorMessage;
}

class DailyVibeGenerationController extends Notifier<DailyVibeGenerationState> {
  @override
  DailyVibeGenerationState build() => const DailyVibeGenerationState();

  Future<void> generate(QuoteGenerationRequest request) async {
    if (state.isGenerating) return;
    state = const DailyVibeGenerationState(isGenerating: true);
    try {
      final result = await ref
          .read(dailyVibeRepositoryProvider)
          .requestAiQuote(request);
      if (!ref.mounted) return;
      state = DailyVibeGenerationState(lastResult: result);
    } catch (error) {
      if (!ref.mounted) return;
      state = DailyVibeGenerationState(
        errorMessage: ApiException.fromObject(error).message,
      );
    }
  }

  void clear() {
    state = const DailyVibeGenerationState();
  }
}

final dailyVibeGenerationProvider =
    NotifierProvider<DailyVibeGenerationController, DailyVibeGenerationState>(
      DailyVibeGenerationController.new,
    );
