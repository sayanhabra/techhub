import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_design_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_interaction_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/enums/daily_vibe_enums.dart';

/// Local-first storage contract for DailyVibe offline cache, favorites,
/// recently viewed history, design drafts, and preferences.
abstract interface class DailyVibeLocalDatasource {
  Future<List<QuoteCategory>> readCachedCategories(QuoteLanguage language);

  Future<void> cacheCategories(
    QuoteLanguage language,
    List<QuoteCategory> categories,
  );

  Future<QuoteFeedPage?> readCachedFeed(QuoteLanguage language, String? cat);

  Future<void> cacheFeed(QuoteFeedPage page, String? cat);

  Future<List<Quote>> readFavorites();

  Future<void> toggleFavorite(Quote quote);

  Future<List<QuoteHistory>> readHistory();

  Future<void> recordViewed(Quote quote);

  Future<void> removeHistoryEntry(String quoteId);

  Future<void> clearHistory();

  Future<List<QuoteDesign>> readDrafts();

  Future<void> saveDraft(QuoteDesign draft);

  Future<void> deleteDraft(String draftId);

  Future<QuotePreferences> readPreferences();

  Future<void> savePreferences(QuotePreferences preferences);
}

/// Active local datasource backed by existing `sharedPreferencesProvider`
/// until Drift v6 tables are generated via `build_runner`.
class SharedPrefsDailyVibeLocalDatasource implements DailyVibeLocalDatasource {
  const SharedPrefsDailyVibeLocalDatasource(this._prefs);

  static const String _categoriesPrefix = 'dv_categories_v1_';
  static const String _feedPrefix = 'dv_feed_v1_';
  static const String _favoritesKey = 'dv_favorites_v1';
  static const String _historyKey = 'dv_history_v1';
  static const String _draftsKey = 'dv_drafts_v1';
  static const String _prefsKey = 'dv_preferences_v1';
  static const int _maxHistoryItems = 100;
  static const int _maxDrafts = 50;

  final SharedPreferences _prefs;

  @override
  Future<List<QuoteCategory>> readCachedCategories(
    QuoteLanguage language,
  ) async {
    final raw = _prefs.getString('$_categoriesPrefix${language.code}');
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => QuoteCategory.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> cacheCategories(
    QuoteLanguage language,
    List<QuoteCategory> categories,
  ) {
    return _prefs.setString(
      '$_categoriesPrefix${language.code}',
      jsonEncode(categories.map((e) => e.toJson()).toList()),
    );
  }

  @override
  Future<QuoteFeedPage?> readCachedFeed(
    QuoteLanguage language,
    String? cat,
  ) async {
    final key = '$_feedPrefix${language.code}_${cat ?? 'all'}';
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final page = QuoteFeedPage.fromJson(Map<String, dynamic>.from(decoded));
      return QuoteFeedPage(
        language: page.language,
        dateKey: page.dateKey,
        dailyQuote: page.dailyQuote,
        items: page.items,
        total: page.total,
        limit: page.limit,
        offset: page.offset,
        isFromCache: true,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> cacheFeed(QuoteFeedPage page, String? cat) {
    final key = '$_feedPrefix${page.language.code}_${cat ?? 'all'}';
    final payload = {
      'language': page.language.code,
      'date_key': page.dateKey,
      if (page.dailyQuote != null) 'daily_quote': page.dailyQuote!.toJson(),
      'items': page.items.map((e) => e.toJson()).toList(),
      'total': page.total,
      'limit': page.limit,
      'offset': page.offset,
    };
    return _prefs.setString(key, jsonEncode(payload));
  }

  @override
  Future<List<Quote>> readFavorites() async {
    final raw = _prefs.getString(_favoritesKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => Quote.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> toggleFavorite(Quote quote) async {
    final current = await readFavorites();
    final exists = current.any((q) => q.id == quote.id);
    final next = exists
        ? current.where((q) => q.id != quote.id).toList(growable: false)
        : [quote, ...current];
    await _prefs.setString(
      _favoritesKey,
      jsonEncode(next.map((e) => e.toJson()).toList()),
    );
  }

  @override
  Future<List<QuoteHistory>> readHistory() async {
    final raw = _prefs.getString(_historyKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => QuoteHistory.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> recordViewed(Quote quote) async {
    final current = await readHistory();
    final entry = QuoteHistory(
      quoteId: quote.id,
      quote: quote,
      viewedAt: DateTime.now().toUtc(),
    );
    final next = [
      entry,
      ...current.where((e) => e.quoteId != quote.id),
    ].take(_maxHistoryItems).toList(growable: false);
    await _prefs.setString(
      _historyKey,
      jsonEncode(next.map((e) => e.toJson()).toList()),
    );
  }

  @override
  Future<void> removeHistoryEntry(String quoteId) async {
    final current = await readHistory();
    final next = current
        .where((e) => e.quoteId != quoteId)
        .toList(growable: false);
    await _prefs.setString(
      _historyKey,
      jsonEncode(next.map((e) => e.toJson()).toList()),
    );
  }

  @override
  Future<void> clearHistory() => _prefs.remove(_historyKey);

  @override
  Future<List<QuoteDesign>> readDrafts() async {
    final raw = _prefs.getString(_draftsKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => QuoteDesign.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> saveDraft(QuoteDesign draft) async {
    final current = await readDrafts();
    final next = [
      draft,
      ...current.where((d) => d.id != draft.id),
    ].take(_maxDrafts).toList(growable: false);
    await _prefs.setString(
      _draftsKey,
      jsonEncode(next.map((e) => e.toJson()).toList()),
    );
  }

  @override
  Future<void> deleteDraft(String draftId) async {
    final current = await readDrafts();
    final next = current.where((d) => d.id != draftId).toList(growable: false);
    await _prefs.setString(
      _draftsKey,
      jsonEncode(next.map((e) => e.toJson()).toList()),
    );
  }

  @override
  Future<QuotePreferences> readPreferences() async {
    final raw = _prefs.getString(_prefsKey);
    if (raw == null || raw.isEmpty) return const QuotePreferences();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const QuotePreferences();
      return QuotePreferences.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return const QuotePreferences();
    }
  }

  @override
  Future<void> savePreferences(QuotePreferences preferences) {
    return _prefs.setString(_prefsKey, jsonEncode(preferences.toJson()));
  }
}
