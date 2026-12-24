import 'package:techhub_app/features/daily_vibe/data/datasources/daily_vibe_local_datasource.dart';
import 'package:techhub_app/features/daily_vibe/data/datasources/daily_vibe_remote_datasource.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_design_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_interaction_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/enums/daily_vibe_enums.dart';
import 'package:techhub_app/features/daily_vibe/domain/repositories/daily_vibe_repository.dart';

/// Offline-first repository implementation for DailyVibe.
class DailyVibeRepositoryImpl implements DailyVibeRepository {
  const DailyVibeRepositoryImpl({
    required DailyVibeRemoteDatasource remote,
    required DailyVibeLocalDatasource local,
  }) : _remote = remote,
       _local = local;

  final DailyVibeRemoteDatasource _remote;
  final DailyVibeLocalDatasource _local;

  @override
  Future<List<QuoteCategory>> fetchCategories({
    QuoteLanguage language = QuoteLanguage.en,
  }) async {
    try {
      final remote = await _remote.fetchCategories(language: language);
      await _local.cacheCategories(language, remote);
      return remote;
    } catch (_) {
      final cached = await _local.readCachedCategories(language);
      if (cached.isNotEmpty) return cached;
      rethrow;
    }
  }

  @override
  Future<QuoteFeedPage> fetchFeed({
    required QuoteLanguage language,
    String? categorySlug,
    QuoteTone? tone,
    String? query,
    int limit = 20,
    int offset = 0,
  }) async {
    final cleanedQuery = (query ?? '').trim();
    try {
      final page = await _remote.fetchFeed(
        language: language,
        categorySlug: categorySlug,
        tone: tone,
        query: cleanedQuery.isEmpty ? null : cleanedQuery,
        limit: limit,
        offset: offset,
      );
      if (offset == 0 && cleanedQuery.isEmpty) {
        await _local.cacheFeed(page, categorySlug);
      }
      return page;
    } catch (_) {
      final cached = await _local.readCachedFeed(language, categorySlug);
      if (cached != null) {
        if (cleanedQuery.isEmpty) return cached;
        final lower = cleanedQuery.toLowerCase();
        final matches = cached.items
            .where((q) => q.text.toLowerCase().contains(lower))
            .toList(growable: false);
        return QuoteFeedPage(
          language: cached.language,
          dateKey: cached.dateKey,
          dailyQuote: cached.dailyQuote,
          items: matches,
          total: matches.length,
          limit: limit,
          offset: 0,
          isFromCache: true,
        );
      }
      rethrow;
    }
  }

  @override
  Future<Quote?> fetchRandomQuote({
    required QuoteLanguage language,
    String? categorySlug,
  }) async {
    try {
      return await _remote.fetchRandomQuote(
        language: language,
        categorySlug: categorySlug,
      );
    } catch (_) {
      final cached = await _local.readCachedFeed(language, categorySlug);
      final pool = (cached != null && cached.items.isNotEmpty)
          ? cached.items
          : await _local.readFavorites();
      if (pool.isEmpty) rethrow;
      final idx = DateTime.now().microsecondsSinceEpoch % pool.length;
      return pool[idx];
    }
  }

  @override
  Future<Quote?> fetchQuoteById(
    String quoteId, {
    QuoteLanguage? language,
  }) async {
    try {
      return await _remote.fetchQuoteById(quoteId, language: language);
    } catch (_) {
      final favorites = await _local.readFavorites();
      for (final q in favorites) {
        if (q.id == quoteId) return q;
      }
      final history = await _local.readHistory();
      for (final h in history) {
        if (h.quoteId == quoteId) return h.quote;
      }
      rethrow;
    }
  }

  @override
  Future<QuoteGenerationResult> requestAiQuote(
    QuoteGenerationRequest request,
  ) {
    return _remote.generateQuote(request);
  }

  @override
  Future<QuoteReport> reportQuote(QuoteReport report) {
    return _remote.reportQuote(report);
  }

  @override
  Future<List<Quote>> getFavorites() => _local.readFavorites();

  @override
  Future<void> toggleFavorite(Quote quote) => _local.toggleFavorite(quote);

  @override
  Future<List<QuoteHistory>> getRecentHistory() => _local.readHistory();

  @override
  Future<void> recordViewedQuote(Quote quote) => _local.recordViewed(quote);

  @override
  Future<void> removeHistoryEntry(String quoteId) =>
      _local.removeHistoryEntry(quoteId);

  @override
  Future<void> clearHistory() => _local.clearHistory();

  @override
  Future<List<QuoteDesign>> getDesignDrafts() => _local.readDrafts();

  @override
  Future<void> saveDesignDraft(QuoteDesign draft) => _local.saveDraft(draft);

  @override
  Future<void> deleteDesignDraft(String draftId) => _local.deleteDraft(draftId);

  @override
  Future<QuotePreferences> getPreferences() => _local.readPreferences();

  @override
  Future<void> savePreferences(QuotePreferences preferences) =>
      _local.savePreferences(preferences);
}
