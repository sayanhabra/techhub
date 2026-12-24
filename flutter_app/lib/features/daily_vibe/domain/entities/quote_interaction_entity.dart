import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/enums/daily_vibe_enums.dart';

/// Immutable request payload for custom AI quote generation.
@immutable
class QuoteGenerationRequest {
  const QuoteGenerationRequest({
    required this.language,
    required this.categorySlug,
    this.tone = QuoteTone.inspiring,
    this.quoteLength = 'medium',
    this.topicHint,
    this.idempotencyKey,
  });

  final QuoteLanguage language;
  final String categorySlug;
  final QuoteTone tone;
  final String quoteLength;
  final String? topicHint;
  final String? idempotencyKey;

  Map<String, dynamic> toJson() => {
    'language': language.code,
    'category_slug': categorySlug,
    'tone': tone.apiValue,
    'quote_length': quoteLength,
    if (topicHint != null && topicHint!.trim().isNotEmpty)
      'topic_hint': topicHint!.trim(),
    if (idempotencyKey != null && idempotencyKey!.trim().isNotEmpty)
      'idempotency_key': idempotencyKey!.trim(),
  };
}

/// Immutable response envelope for AI quote generation.
@immutable
class QuoteGenerationResult {
  const QuoteGenerationResult({
    required this.jobId,
    required this.status,
    required this.creditsCharged,
    this.creditsRemaining,
    this.provider,
    this.modelName,
    this.moderationStatus = 'clean',
    this.idempotentReplay = false,
    this.quote,
    required this.message,
  });

  final String jobId;
  final String status;
  final int creditsCharged;
  final int? creditsRemaining;
  final String? provider;
  final String? modelName;
  final String moderationStatus;
  final bool idempotentReplay;
  final Quote? quote;
  final String message;

  factory QuoteGenerationResult.fromJson(Map<String, dynamic> json) {
    final rawQuote = json['quote'];
    return QuoteGenerationResult(
      jobId: json['job_id']?.toString() ?? '',
      status: json['status'] as String? ?? 'pending',
      creditsCharged: (json['credits_charged'] as num?)?.toInt() ?? 0,
      creditsRemaining: (json['credits_remaining'] as num?)?.toInt(),
      provider: json['provider'] as String?,
      modelName: json['model_name'] as String?,
      moderationStatus: json['moderation_status'] as String? ?? 'clean',
      idempotentReplay: json['idempotent_replay'] as bool? ?? false,
      quote: rawQuote is Map
          ? Quote.fromJson(Map<String, dynamic>.from(rawQuote))
          : null,
      message: json['message'] as String? ?? '',
    );
  }
}

/// Immutable local record of a recently viewed DailyVibe quote.
@immutable
class QuoteHistory {
  const QuoteHistory({
    required this.quoteId,
    required this.quote,
    required this.viewedAt,
  });

  final String quoteId;
  final Quote quote;
  final DateTime viewedAt;

  Map<String, dynamic> toJson() => {
    'quote_id': quoteId,
    'quote': quote.toJson(),
    'viewed_at': viewedAt.toUtc().toIso8601String(),
  };

  factory QuoteHistory.fromJson(Map<String, dynamic> json) {
    final rawQuote = json['quote'];
    return QuoteHistory(
      quoteId: json['quote_id']?.toString() ?? '',
      quote: rawQuote is Map
          ? Quote.fromJson(Map<String, dynamic>.from(rawQuote))
          : Quote(
              id: json['quote_id']?.toString() ?? '',
              text: '',
              language: QuoteLanguage.en,
              categorySlug: '',
              categoryName: '',
              tone: QuoteTone.inspiring,
              createdAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
            ),
      viewedAt:
          DateTime.tryParse(json['viewed_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

/// Immutable content-quality report submitted for a quote.
@immutable
class QuoteReport {
  const QuoteReport({
    required this.quoteId,
    required this.reason,
    this.details,
    this.reportId,
    this.status,
    this.createdAt,
  });

  final String quoteId;
  final QuoteReportReason reason;
  final String? details;
  final String? reportId;
  final String? status;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => {
    'reason': reason.apiValue,
    if (details != null && details!.trim().isNotEmpty)
      'details': details!.trim(),
  };
}
