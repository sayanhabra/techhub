import 'dart:math';

String _requestId() {
  final random = Random.secure();
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replaceAllMapped(
    RegExp('[xy]'),
    (m) => (m[0] == 'x' ? random.nextInt(16) : 8 + random.nextInt(4))
        .toRadixString(16),
  );
}

class WritingRequest {
  WritingRequest({
    required this.toolId,
    required this.inputText,
    required this.language,
    required this.tone,
    required this.length,
    required Map<String, String> options,
  }) : options = Map.unmodifiable(options),
       requestId = _requestId();
  final String toolId, inputText, language, tone, length, requestId;
  final Map<String, String> options;
  int? expectedCredits;
  Map<String, dynamic> toJson() => {
    'tool_id': toolId,
    'input_text': inputText,
    'language': language,
    'tone': tone,
    'length': length,
    'options': options,
    'request_id': requestId,
    'expected_credits': ?expectedCredits,
  };
}

class WritingCorrection {
  WritingCorrection.fromJson(Map<String, dynamic> data)
    : original = data['original'] as String,
      corrected = data['corrected'] as String,
      explanation = data['explanation'] as String;
  final String original, corrected, explanation;
}

Map<String, String>? _marketingSections(Map<String, dynamic> json) {
  final data = json['marketing'] as Map<String, dynamic>?;
  if (data == null) return null;
  if (const {
    'product_description',
    'blog_outline',
    'youtube_metadata',
  }.contains(json['tool_id'])) {
    final parts = <String, String>{};
    for (final entry in data.entries) {
      if (entry.key == 'titles') {
        final titles = List<String>.from(entry.value as List);
        if (titles.length != 5) throw const FormatException();
        for (var i = 0; i < 5; i++) {
          parts['title${i + 1}'] = titles[i];
        }
      } else if (entry.value is List) {
        final items = List<String>.from(entry.value as List);
        parts[entry.key] = const {'tags', 'search_keywords'}.contains(entry.key)
            ? items.join(', ')
            : items.map((item) => '• $item').join('\n');
      } else {
        parts[entry.key] = entry.value as String;
      }
    }
    return parts;
  }
  if (data['variations'] case final List values) {
    if (values.length != 3) throw const FormatException();
    return {
      for (var i = 0; i < values.length; i++)
        'caption${i + 1}': values[i] as String,
    };
  }
  if (data['groups'] case final Map<String, dynamic> groups) {
    return {
      for (final group in groups.entries)
        group.key: List<String>.from(group.value as List).join(' '),
    };
  }
  return Map<String, String>.from(data);
}

const creativeTools = {
  'translator',
  'story_script',
  'speech_presentation',
  'bio_generator',
};

Map<String, String>? _creativeSections(Map<String, dynamic> json) {
  if (!creativeTools.contains(json['tool_id'])) return null;
  final data = json['creative'] as Map<String, dynamic>;
  final parts = {
    for (final e in data.entries)
      if (e.value != null) e.key: e.value as String,
  };
  if (parts.isEmpty || parts.values.any((v) => v.trim().isEmpty)) {
    throw const FormatException();
  }
  return parts;
}

class WritingResult {
  WritingResult.fromJson(Map<String, dynamic> json)
    : generationId = json['generation_id'] as String,
      toolId = json['tool_id'] as String,
      marketing = _marketingSections(json),
      creative = _creativeSections(json),
      subject = json['subject'] as String?,
      alternativeSubject = json['alternative_subject'] as String?,
      suggestedTitle = json['suggested_title'] as String?,
      alternativeTitle = json['alternative_title'] as String?,
      title = json['title'] as String?,
      keyPoints = List<String>.from(json['key_points'] as List? ?? const []),
      suggestedActions = List<String>.from(
        json['suggested_actions'] as List? ?? const [],
      ),
      corrections = [
        for (final entry in json['corrections'] as List? ?? const [])
          WritingCorrection.fromJson(entry as Map<String, dynamic>),
      ],
      result = (json['result'] as String).trim(),
      suggestions = List<String>.from(json['suggestions'] as List),
      provider = json['provider'] as String,
      model = json['model'] as String,
      isMock = json['is_mock'] as bool,
      replayed = json['idempotent_replay'] == true,
      language = json['language'] as String? ?? 'en',
      promptVersion = json['prompt_version'] as String? ?? 'v1',
      truncated = json['truncated'] == true,
      inputTokens = json['input_tokens'] as int?,
      outputTokens = json['output_tokens'] as int?,
      creditsUsed = json['credits_used'] as int,
      remainingCredits = json['remaining_credits'] as int,
      createdAt = DateTime.parse(json['created_at'] as String) {
    if (result.isEmpty ||
        (const {
              'caption_generator',
              'hashtag_generator',
              'ad_copy',
              'product_description',
              'blog_outline',
              'youtube_metadata',
            }.contains(toolId) &&
            (marketing == null ||
                marketing!.isEmpty ||
                marketing!.values.any((v) => v.trim().isEmpty))) ||
        ((toolId == 'email_writer' || toolId == 'letter_writer') &&
            (subject?.trim().isEmpty ?? true)) ||
        (json['body'] != null && json['body'] != result) ||
        (toolId == 'text_summarizer' &&
            ((title?.trim().isEmpty ?? true) || json['summary'] != result)) ||
        (toolId == 'content_writer' &&
            (suggestedTitle?.trim().isEmpty ?? true)) ||
        generationId.isEmpty ||
        creditsUsed < 0 ||
        remainingCredits < 0) {
      throw const FormatException();
    }
  }
  final String generationId, toolId, result, provider, model;
  final Map<String, String>? marketing;
  final Map<String, String>? creative;
  final String? suggestedTitle, alternativeTitle;
  final String? subject, alternativeSubject;
  final String? title;
  final List<String> keyPoints, suggestedActions;
  final List<String> suggestions;
  final List<WritingCorrection> corrections;
  final bool isMock, replayed, truncated;
  final String language, promptVersion;
  final int? inputTokens, outputTokens;
  final int creditsUsed, remainingCredits;
  final DateTime createdAt;
}

enum WritingFailure {
  insufficient,
  premium,
  priceChanged,
  dailyLimit,
  sameLanguage,
  unauthorized,
  unavailable,
  duplicate,
  invalid,
  limit,
  timeout,
  offline,
  cancelled,
  failed,
}

abstract interface class WritingRepository {
  Future<WritingResult> generate(WritingRequest request);
}
