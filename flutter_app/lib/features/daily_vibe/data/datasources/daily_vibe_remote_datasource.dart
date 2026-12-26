import 'package:dio/dio.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/retry_interceptor.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_interaction_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/enums/daily_vibe_enums.dart';

/// Dio-based remote API client contract for TechHub+ DailyVibe endpoints.
class DailyVibeRemoteDatasource {
  const DailyVibeRemoteDatasource(this._dio);

  final Dio _dio;

  Future<List<QuoteCategory>> fetchCategories({
    QuoteLanguage language = QuoteLanguage.en,
  }) async {
    final response = await _dio.get<List<dynamic>>(
      ApiEndpoints.dailyVibeCategories,
      queryParameters: {'lang': language.code},
    );
    final raw = response.data ?? const [];
    return raw
        .whereType<Map>()
        .map((e) => QuoteCategory.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  Future<QuoteFeedPage> fetchFeed({
    required QuoteLanguage language,
    String? categorySlug,
    QuoteTone? tone,
    String? query,
    int limit = 20,
    int offset = 0,
  }) async {
    final cleanedQuery = (query ?? '').trim();
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.dailyVibeFeed,
      queryParameters: {
        'lang': language.code,
        if (categorySlug != null && categorySlug.isNotEmpty)
          'category': categorySlug,
        if (tone != null) 'tone': tone.apiValue,
        if (cleanedQuery.isNotEmpty) 'q': cleanedQuery,
        'limit': limit,
        'offset': offset,
      },
    );
    return QuoteFeedPage.fromJson(response.data ?? const {});
  }

  Future<Quote> fetchRandomQuote({
    required QuoteLanguage language,
    String? categorySlug,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.dailyVibeRandom,
      queryParameters: {
        'lang': language.code,
        if (categorySlug != null && categorySlug.isNotEmpty)
          'category': categorySlug,
      },
    );
    return Quote.fromJson(response.data ?? const {});
  }

  Future<Quote> fetchQuoteById(
    String quoteId, {
    QuoteLanguage? language,
  }) async {
    final path = ApiEndpoints.dailyVibeQuoteById.replaceAll('{id}', quoteId);
    final response = await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: {if (language != null) 'lang': language.code},
    );
    return Quote.fromJson(response.data ?? const {});
  }

  Future<QuoteGenerationResult> generateQuote(
    QuoteGenerationRequest request,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiEndpoints.dailyVibeGenerate,
      data: request.toJson(),
      options: Options(
        receiveTimeout: const Duration(seconds: 45),
        sendTimeout: const Duration(seconds: 30),
        extra: const {RetryInterceptor.disableRetryExtra: true},
      ),
    );
    return QuoteGenerationResult.fromJson(response.data ?? const {});
  }

  Future<QuoteReport> reportQuote(QuoteReport report) async {
    final path = ApiEndpoints.dailyVibeQuoteReport.replaceAll(
      '{id}',
      report.quoteId,
    );
    final response = await _dio.post<Map<String, dynamic>>(
      path,
      data: report.toJson(),
    );
    final data = response.data ?? const {};
    return QuoteReport(
      quoteId: report.quoteId,
      reason: report.reason,
      details: report.details,
      reportId: data['id']?.toString(),
      status: data['status'] as String?,
      createdAt: DateTime.tryParse(data['created_at'] as String? ?? ''),
    );
  }
}
