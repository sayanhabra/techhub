import 'package:flutter/foundation.dart';

enum TranslationFormality {
  neutral('neutral'),
  formal('formal'),
  informal('informal');

  const TranslationFormality(this.apiValue);
  final String apiValue;
}

@immutable
class TranslatedSectionItem {
  const TranslatedSectionItem({
    required this.translatedText,
    this.heading = '',
    this.originalExcerpt = '',
  });
  final String heading;
  final String originalExcerpt;
  final String translatedText;

  factory TranslatedSectionItem.fromJson(Map<String, dynamic> json) =>
      TranslatedSectionItem(
        heading: json['heading'] as String? ?? '',
        originalExcerpt: json['original_excerpt'] as String? ?? '',
        translatedText: json['translated_text'] as String? ?? '',
      );
}

@immutable
class DocumentTranslateResult {
  const DocumentTranslateResult({
    required this.sourceName,
    required this.detectedSourceLanguage,
    required this.targetLanguage,
    required this.translatedText,
    required this.disclaimer,
    this.sections = const [],
    this.importantTerminology = const [],
    this.warnings = const [],
    this.domainReviewWarning,
    this.isMock = false,
  });

  final String sourceName;
  final String detectedSourceLanguage;
  final String targetLanguage;
  final String translatedText;
  final List<TranslatedSectionItem> sections;
  final List<String> importantTerminology;
  final List<String> warnings;
  final String? domainReviewWarning;
  final String disclaimer;
  final bool isMock;

  factory DocumentTranslateResult.fromJson(Map<String, dynamic> json) =>
      DocumentTranslateResult(
        sourceName: json['source_name'] as String? ?? 'Document',
        detectedSourceLanguage:
            json['detected_source_language'] as String? ?? 'Unknown',
        targetLanguage: json['target_language'] as String? ?? 'en',
        translatedText: json['translated_text'] as String? ?? '',
        sections: (json['sections'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(TranslatedSectionItem.fromJson)
            .toList(growable: false),
        importantTerminology: _strList(json['important_terminology']),
        warnings: _strList(json['warnings']),
        domainReviewWarning: json['domain_review_warning'] as String?,
        disclaimer: json['disclaimer'] as String? ?? '',
        isMock: json['is_mock'] as bool? ?? false,
      );
}

@immutable
class MeetingActionItem {
  const MeetingActionItem({
    required this.task,
    this.owner,
    this.deadline,
    this.isExplicit = true,
  });
  final String task;
  final String? owner;
  final String? deadline;
  final bool isExplicit;

  String toCopyText() {
    final meta = <String>[
      if (owner != null && owner!.isNotEmpty) 'Owner: $owner',
      if (deadline != null && deadline!.isNotEmpty) 'Due: $deadline',
      isExplicit ? 'Explicit' : 'Suggested',
    ];
    return '$task (${meta.join(' • ')})';
  }

  factory MeetingActionItem.fromJson(Map<String, dynamic> json) =>
      MeetingActionItem(
        task: json['task'] as String? ?? '',
        owner: json['owner'] as String?,
        deadline: json['deadline'] as String?,
        isExplicit: json['is_explicit'] as bool? ?? true,
      );
}

@immutable
class MeetingSummaryResult {
  const MeetingSummaryResult({
    required this.meetingTitle,
    required this.overview,
    required this.disclaimer,
    this.meetingDate,
    this.discussionTopics = const [],
    this.keyDecisions = const [],
    this.actionItems = const [],
    this.openQuestions = const [],
    this.followUpItems = const [],
    this.nextMeetingInfo,
    this.isMock = false,
  });

  final String meetingTitle;
  final String? meetingDate;
  final String overview;
  final List<String> discussionTopics;
  final List<String> keyDecisions;
  final List<MeetingActionItem> actionItems;
  final List<String> openQuestions;
  final List<String> followUpItems;
  final String? nextMeetingInfo;
  final String disclaimer;
  final bool isMock;

  String toPlainText() {
    final b = StringBuffer()..writeln(meetingTitle);
    if (meetingDate != null && meetingDate!.isNotEmpty) {
      b.writeln('Date: $meetingDate');
    }
    b
      ..writeln()
      ..writeln(overview)
      ..writeln();
    void addList(String title, List<String> items) {
      if (items.isEmpty) return;
      b.writeln(title);
      for (final i in items) {
        b.writeln('- $i');
      }
      b.writeln();
    }

    addList('Discussion Topics:', discussionTopics);
    addList('Key Decisions:', keyDecisions);
    if (actionItems.isNotEmpty) {
      b.writeln('Action Items:');
      for (final a in actionItems) {
        b.writeln('- ${a.toCopyText()}');
      }
      b.writeln();
    }
    addList('Open Questions:', openQuestions);
    addList('Follow-up Items:', followUpItems);
    if (nextMeetingInfo != null && nextMeetingInfo!.isNotEmpty) {
      b.writeln('Next Meeting: $nextMeetingInfo');
    }
    return b.toString().trim();
  }

  factory MeetingSummaryResult.fromJson(Map<String, dynamic> json) =>
      MeetingSummaryResult(
        meetingTitle: json['meeting_title'] as String? ?? 'Meeting Minutes',
        meetingDate: json['meeting_date'] as String?,
        overview: json['overview'] as String? ?? '',
        discussionTopics: _strList(json['discussion_topics']),
        keyDecisions: _strList(json['key_decisions']),
        actionItems: (json['action_items'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(MeetingActionItem.fromJson)
            .toList(growable: false),
        openQuestions: _strList(json['open_questions']),
        followUpItems: _strList(json['follow_up_items']),
        nextMeetingInfo: json['next_meeting_info'] as String?,
        disclaimer: json['disclaimer'] as String? ?? '',
        isMock: json['is_mock'] as bool? ?? false,
      );
}

List<String> _strList(Object? raw) {
  if (raw is! List) return const [];
  return raw
      .whereType<String>()
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList(growable: false);
}
