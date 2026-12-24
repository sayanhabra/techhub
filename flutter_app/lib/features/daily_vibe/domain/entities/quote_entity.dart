import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/daily_vibe/domain/enums/daily_vibe_enums.dart';

/// Immutable DailyVibe quote category model.
@immutable
class QuoteCategory {
  const QuoteCategory({
    required this.id,
    required this.slug,
    required this.name,
    required this.nameEn,
    required this.nameBn,
    required this.nameHi,
    this.description,
    this.iconName = 'format_quote',
    this.accentHex = '#2563EB',
    this.sortOrder = 0,
    this.quoteCount = 0,
  });

  final String id;
  final String slug;
  final String name;
  final String nameEn;
  final String nameBn;
  final String nameHi;
  final String? description;
  final String iconName;
  final String accentHex;
  final int sortOrder;
  final int quoteCount;

  String localizedName(QuoteLanguage language) => switch (language) {
    QuoteLanguage.bn => nameBn,
    QuoteLanguage.hi => nameHi,
    QuoteLanguage.en => nameEn,
  };

  Map<String, dynamic> toJson() => {
    'id': id,
    'slug': slug,
    'name': name,
    'name_en': nameEn,
    'name_bn': nameBn,
    'name_hi': nameHi,
    if (description != null) 'description': description,
    'icon_name': iconName,
    'accent_hex': accentHex,
    'sort_order': sortOrder,
    'quote_count': quoteCount,
  };

  factory QuoteCategory.fromJson(Map<String, dynamic> json) {
    final en = json['name_en'] as String? ?? json['name'] as String? ?? '';
    return QuoteCategory(
      id: json['id']?.toString() ?? '',
      slug: json['slug'] as String? ?? '',
      name: json['name'] as String? ?? en,
      nameEn: en,
      nameBn: json['name_bn'] as String? ?? en,
      nameHi: json['name_hi'] as String? ?? en,
      description: json['description'] as String?,
      iconName: json['icon_name'] as String? ?? 'format_quote',
      accentHex: json['accent_hex'] as String? ?? '#2563EB',
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      quoteCount: (json['quote_count'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Immutable DailyVibe quote domain model.
@immutable
class Quote {
  const Quote({
    required this.id,
    required this.text,
    required this.language,
    required this.categorySlug,
    required this.categoryName,
    required this.tone,
    this.authorName,
    this.sourceType = QuoteSourceType.seed,
    this.publicationStatus = QuotePublicationStatus.published,
    this.publishedAt,
    required this.createdAt,
  });

  final String id;
  final String text;
  final QuoteLanguage language;
  final String categorySlug;
  final String categoryName;
  final QuoteTone tone;
  final String? authorName;
  final QuoteSourceType sourceType;
  final QuotePublicationStatus publicationStatus;
  final DateTime? publishedAt;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'language': language.code,
    'category_slug': categorySlug,
    'category_name': categoryName,
    'tone': tone.apiValue,
    if (authorName != null) 'author_name': authorName,
    'source_type': sourceType.apiValue,
    'publication_status': publicationStatus.apiValue,
    if (publishedAt != null)
      'published_at': publishedAt!.toUtc().toIso8601String(),
    'created_at': createdAt.toUtc().toIso8601String(),
  };

  factory Quote.fromJson(Map<String, dynamic> json) {
    return Quote(
      id: json['id']?.toString() ?? '',
      text: json['text'] as String? ?? '',
      language: QuoteLanguage.fromCode(json['language'] as String?),
      categorySlug: json['category_slug'] as String? ?? '',
      categoryName: json['category_name'] as String? ?? '',
      tone: QuoteTone.fromApi(json['tone'] as String?),
      authorName: json['author_name'] as String?,
      sourceType: QuoteSourceType.fromApi(json['source_type'] as String?),
      publicationStatus: QuotePublicationStatus.fromApi(
        json['publication_status'] as String?,
      ),
      publishedAt: DateTime.tryParse(json['published_at'] as String? ?? ''),
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is Quote &&
            other.id == id &&
            other.text == text &&
            other.language == language &&
            other.categorySlug == categorySlug &&
            other.tone == tone &&
            other.authorName == authorName &&
            other.sourceType == sourceType &&
            other.publicationStatus == publicationStatus);
  }

  @override
  int get hashCode => Object.hash(
    id,
    text,
    language,
    categorySlug,
    tone,
    authorName,
    sourceType,
    publicationStatus,
  );
}

/// Paginated DailyVibe feed payload returned from backend or offline cache.
@immutable
class QuoteFeedPage {
  const QuoteFeedPage({
    required this.language,
    required this.dateKey,
    this.dailyQuote,
    required this.items,
    required this.total,
    this.limit = 20,
    this.offset = 0,
    this.isFromCache = false,
  });

  final QuoteLanguage language;
  final String dateKey;
  final Quote? dailyQuote;
  final List<Quote> items;
  final int total;
  final int limit;
  final int offset;
  final bool isFromCache;

  factory QuoteFeedPage.fromJson(Map<String, dynamic> json) {
    final rawDaily = json['daily_quote'];
    final rawItems = json['items'];
    return QuoteFeedPage(
      language: QuoteLanguage.fromCode(json['language'] as String?),
      dateKey: json['date_key'] as String? ?? '',
      dailyQuote: rawDaily is Map
          ? Quote.fromJson(Map<String, dynamic>.from(rawDaily))
          : null,
      items: rawItems is List
          ? rawItems
                .whereType<Map>()
                .map((e) => Quote.fromJson(Map<String, dynamic>.from(e)))
                .toList(growable: false)
          : const [],
      total: (json['total'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
      offset: (json['offset'] as num?)?.toInt() ?? 0,
    );
  }
}
