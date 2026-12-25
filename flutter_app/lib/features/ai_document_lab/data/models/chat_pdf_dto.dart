import 'package:techhub_app/features/ai_document_lab/domain/entities/chat_pdf_entities.dart';

/// Defensive JSON parser for Phase 14.3 Chat with PDF backend responses.
abstract final class ChatPdfDto {
  static ChatPdfSession sessionFromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    return ChatPdfSession(
      sessionId: json['session_id'] as String? ?? '',
      fileName: json['file_name'] as String? ?? 'document.pdf',
      fileSizeBytes: (json['file_size_bytes'] as num?)?.toInt() ?? 0,
      pageCount: (json['page_count'] as num?)?.toInt() ?? 0,
      extractedChars: (json['extracted_chars'] as num?)?.toInt() ?? 0,
      chunkCount: (json['chunk_count'] as num?)?.toInt() ?? 0,
      retrievalMode: json['retrieval_mode'] as String? ?? 'lexical_keyword',
      isScannedLikely: json['is_scanned_likely'] as bool? ?? false,
      ocrUsed: json['ocr_used'] as bool? ?? false,
      wasTruncated: json['was_truncated'] as bool? ?? false,
      warnings: _readStringList(json['warnings']),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? now,
      expiresAt:
          DateTime.tryParse(json['expires_at'] as String? ?? '') ??
          now.add(const Duration(hours: 1)),
    );
  }

  static ChatPdfSession createSessionFromJson(Map<String, dynamic> json) {
    final sessionMap =
        json['session'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    return sessionFromJson(sessionMap);
  }

  static ChatPdfSessionDetail sessionDetailFromJson(Map<String, dynamic> json) {
    final sessionMap =
        json['session'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    final rawMessages = json['messages'] as List<dynamic>? ?? const [];
    return ChatPdfSessionDetail(
      session: sessionFromJson(sessionMap),
      messages: rawMessages
          .whereType<Map<String, dynamic>>()
          .map(messageFromJson)
          .toList(growable: false),
    );
  }

  static ChatPdfSourceReference sourceFromJson(Map<String, dynamic> json) {
    final startPage = (json['start_page'] as num?)?.toInt() ?? 1;
    final endPage = (json['end_page'] as num?)?.toInt() ?? startPage;
    return ChatPdfSourceReference(
      startPage: startPage,
      endPage: endPage,
      pageNumbers: _readIntList(json['page_numbers']),
      snippet: json['snippet'] as String? ?? '',
    );
  }

  static ChatPdfMessage messageFromJson(Map<String, dynamic> json) {
    final rawSources = json['sources'] as List<dynamic>? ?? const [];
    return ChatPdfMessage(
      messageId: json['message_id'] as String? ?? '',
      role: ChatPdfMessageRole.fromApi(json['role'] as String?),
      content: json['content'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      sources: rawSources
          .whereType<Map<String, dynamic>>()
          .map(sourceFromJson)
          .toList(growable: false),
      citedPages: _readIntList(json['cited_pages']),
      insufficientContext: json['insufficient_context'] as bool? ?? false,
      isMock: json['is_mock'] as bool? ?? false,
    );
  }

  static ChatPdfUsage usageFromJson(Map<String, dynamic> json) {
    return ChatPdfUsage(
      provider: json['provider'] as String? ?? 'unknown',
      modelName: json['model_name'] as String? ?? '',
      isMock: json['is_mock'] as bool? ?? false,
      promptVersion: json['prompt_version'] as String? ?? '1.0.0',
      retrievalMode: json['retrieval_mode'] as String? ?? 'lexical_keyword',
      chunksRetrieved: (json['chunks_retrieved'] as num?)?.toInt() ?? 0,
      creditsCharged: (json['credits_charged'] as num?)?.toInt() ?? 0,
      creditsRemaining: (json['credits_remaining'] as num?)?.toInt() ?? 0,
    );
  }

  static ChatPdfTurnResult turnResultFromJson(Map<String, dynamic> json) {
    final userMap =
        json['user_message'] as Map<String, dynamic>? ??
        const <String, dynamic>{};
    final assistantMap =
        json['assistant_message'] as Map<String, dynamic>? ??
        const <String, dynamic>{};
    final usageMap =
        json['usage'] as Map<String, dynamic>? ?? const <String, dynamic>{};
    return ChatPdfTurnResult(
      sessionId: json['session_id'] as String? ?? '',
      userMessage: messageFromJson(userMap),
      assistantMessage: messageFromJson(assistantMap),
      usage: usageFromJson(usageMap),
    );
  }

  static List<String> _readStringList(Object? value) {
    if (value is! List) return const [];
    return value
        .whereType<String>()
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
  }

  static List<int> _readIntList(Object? value) {
    if (value is! List) return const [];
    return value.whereType<num>().map((e) => e.toInt()).toList(growable: false);
  }
}
