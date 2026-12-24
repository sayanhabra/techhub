import 'package:techhub_app/features/daily_vibe/domain/entities/quote_design_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_interaction_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/enums/daily_vibe_enums.dart';

/// Offline-first repository contract for TechHub+ DailyVibe.
///
/// Favorites, recently viewed history, design drafts, and preferences stay
/// local on-device during MVP (no cloud synchronization).
abstract interface class DailyVibeRepository {
  Future<List<QuoteCategory>> fetchCategories({
    QuoteLanguage language = QuoteLanguage.en,
  });

  Future<QuoteFeedPage> fetchFeed({
    required QuoteLanguage language,
    String? categorySlug,
    QuoteTone? tone,
    String? query,
    int limit = 20,
    int offset = 0,
  });

  Future<Quote?> fetchRandomQuote({
    required QuoteLanguage language,
    String? categorySlug,
  });

  Future<Quote?> fetchQuoteById(String quoteId, {QuoteLanguage? language});

  Future<QuoteGenerationResult> requestAiQuote(
    QuoteGenerationRequest request,
  );

  Future<QuoteReport> reportQuote(QuoteReport report);

  // Local-first MVP storage
  Future<List<Quote>> getFavorites();

  Future<void> toggleFavorite(Quote quote);

  Future<List<QuoteHistory>> getRecentHistory();

  Future<void> recordViewedQuote(Quote quote);

  Future<void> removeHistoryEntry(String quoteId);

  Future<void> clearHistory();

  Future<List<QuoteDesign>> getDesignDrafts();

  Future<void> saveDesignDraft(QuoteDesign draft);

  Future<void> deleteDesignDraft(String draftId);

  Future<QuotePreferences> getPreferences();

  Future<void> savePreferences(QuotePreferences preferences);
}
