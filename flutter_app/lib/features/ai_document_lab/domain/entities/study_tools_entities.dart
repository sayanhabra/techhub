import 'package:flutter/foundation.dart';

enum StudyNoteStyle {
  short('short'),
  detailed('detailed'),
  revision('revision'),
  bulletPoints('bullet_points'),
  chapterWise('chapter_wise'),
  simpleExplanation('simple_explanation'),
  examPrep('exam_prep');

  const StudyNoteStyle(this.apiValue);
  final String apiValue;
}

enum QuizQuestionType {
  multipleChoice('multiple_choice'),
  trueFalse('true_false'),
  fillInBlank('fill_in_blank'),
  shortAnswer('short_answer');

  const QuizQuestionType(this.apiValue);
  final String apiValue;

  static QuizQuestionType fromApi(String? value) {
    for (final t in values) {
      if (t.apiValue == value) return t;
    }
    return QuizQuestionType.multipleChoice;
  }
}

enum QuizDifficulty {
  easy('easy'),
  medium('medium'),
  hard('hard');

  const QuizDifficulty(this.apiValue);
  final String apiValue;
}

enum FlashcardType {
  termDefinition('term_definition'),
  questionAnswer('question_answer'),
  conceptExplanation('concept_explanation'),
  vocabularyMeaning('vocabulary_meaning');

  const FlashcardType(this.apiValue);
  final String apiValue;
}

@immutable
class StudyNoteSection {
  const StudyNoteSection({required this.heading, required this.content});
  final String heading;
  final String content;

  Map<String, dynamic> toJson() => {'heading': heading, 'content': content};
  factory StudyNoteSection.fromJson(Map<String, dynamic> json) =>
      StudyNoteSection(
        heading: json['heading'] as String? ?? 'Section',
        content: json['content'] as String? ?? '',
      );
}

@immutable
class SavedStudyNote {
  const SavedStudyNote({
    required this.id,
    required this.title,
    required this.overview,
    required this.createdAt,
    this.noteStyle = 'revision',
    this.keyConcepts = const [],
    this.definitions = const [],
    this.importantFacts = const [],
    this.examples = const [],
    this.sections = const [],
    this.revisionChecklist = const [],
    this.disclaimer = '',
    this.isMock = false,
  });

  final String id;
  final String title;
  final String overview;
  final String noteStyle;
  final List<String> keyConcepts;
  final List<String> definitions;
  final List<String> importantFacts;
  final List<String> examples;
  final List<StudyNoteSection> sections;
  final List<String> revisionChecklist;
  final String disclaimer;
  final bool isMock;
  final DateTime createdAt;

  String toPlainText() {
    final b = StringBuffer()
      ..writeln(title)
      ..writeln()
      ..writeln(overview)
      ..writeln();
    void addList(String label, List<String> items) {
      if (items.isEmpty) return;
      b.writeln(label);
      for (final i in items) {
        b.writeln('- $i');
      }
      b.writeln();
    }

    addList('Key Concepts:', keyConcepts);
    addList('Definitions:', definitions);
    addList('Important Facts:', importantFacts);
    addList('Examples:', examples);
    for (final s in sections) {
      b
        ..writeln(s.heading)
        ..writeln(s.content)
        ..writeln();
    }
    addList('Revision Checklist:', revisionChecklist);
    return b.toString().trim();
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'overview': overview,
    'note_style': noteStyle,
    'key_concepts': keyConcepts,
    'definitions': definitions,
    'important_facts': importantFacts,
    'examples': examples,
    'sections': sections.map((s) => s.toJson()).toList(),
    'revision_checklist': revisionChecklist,
    'disclaimer': disclaimer,
    'is_mock': isMock,
    'created_at': createdAt.toIso8601String(),
  };

  factory SavedStudyNote.fromJson(Map<String, dynamic> json) => SavedStudyNote(
    id:
        json['id'] as String? ??
        'note-${DateTime.now().microsecondsSinceEpoch}',
    title: json['title'] as String? ?? 'Study Notes',
    overview: json['overview'] as String? ?? '',
    noteStyle: json['note_style'] as String? ?? 'revision',
    keyConcepts: _strList(json['key_concepts']),
    definitions: _strList(json['definitions']),
    importantFacts: _strList(json['important_facts']),
    examples: _strList(json['examples']),
    sections: (json['sections'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(StudyNoteSection.fromJson)
        .toList(growable: false),
    revisionChecklist: _strList(json['revision_checklist']),
    disclaimer: json['disclaimer'] as String? ?? '',
    isMock: json['is_mock'] as bool? ?? false,
    createdAt:
        DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
  );
}

@immutable
class QuizQuestionItem {
  const QuizQuestionItem({
    required this.questionId,
    required this.questionType,
    required this.question,
    required this.correctAnswer,
    this.options = const [],
    this.correctOptionIndex,
    this.explanation = '',
    this.isUncertain = false,
  });

  final String questionId;
  final QuizQuestionType questionType;
  final String question;
  final List<String> options;
  final int? correctOptionIndex;
  final String correctAnswer;
  final String explanation;
  final bool isUncertain;

  factory QuizQuestionItem.fromJson(Map<String, dynamic> json) =>
      QuizQuestionItem(
        questionId: json['question_id'] as String? ?? '',
        questionType: QuizQuestionType.fromApi(json['question_type'] as String?),
        question: json['question'] as String? ?? '',
        options: _strList(json['options']),
        correctOptionIndex: (json['correct_option_index'] as num?)?.toInt(),
        correctAnswer: json['correct_answer'] as String? ?? '',
        explanation: json['explanation'] as String? ?? '',
        isUncertain: json['is_uncertain'] as bool? ?? false,
      );
}

@immutable
class QuizSetResult {
  const QuizSetResult({
    required this.title,
    required this.difficulty,
    required this.questionType,
    required this.questions,
    required this.disclaimer,
    this.isMock = false,
  });

  final String title;
  final String difficulty;
  final String questionType;
  final List<QuizQuestionItem> questions;
  final String disclaimer;
  final bool isMock;

  factory QuizSetResult.fromJson(Map<String, dynamic> json) => QuizSetResult(
    title: json['title'] as String? ?? 'Quiz',
    difficulty: json['difficulty'] as String? ?? 'medium',
    questionType: json['question_type'] as String? ?? 'multiple_choice',
    questions: (json['questions'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(QuizQuestionItem.fromJson)
        .toList(growable: false),
    disclaimer: json['disclaimer'] as String? ?? '',
    isMock: json['is_mock'] as bool? ?? false,
  );
}

@immutable
class StudyFlashcard {
  const StudyFlashcard({
    required this.id,
    required this.front,
    required this.back,
    this.isKnown = false,
    this.needsReview = false,
  });

  final String id;
  final String front;
  final String back;
  final bool isKnown;
  final bool needsReview;

  StudyFlashcard copyWith({
    String? front,
    String? back,
    bool? isKnown,
    bool? needsReview,
  }) => StudyFlashcard(
    id: id,
    front: front ?? this.front,
    back: back ?? this.back,
    isKnown: isKnown ?? this.isKnown,
    needsReview: needsReview ?? this.needsReview,
  );

  Map<String, dynamic> toJson() => {
    'card_id': id,
    'front': front,
    'back': back,
    'is_known': isKnown,
    'needs_review': needsReview,
  };

  factory StudyFlashcard.fromJson(Map<String, dynamic> json) => StudyFlashcard(
    id:
        json['card_id'] as String? ??
        json['id'] as String? ??
        'card-${DateTime.now().microsecondsSinceEpoch}',
    front: json['front'] as String? ?? '',
    back: json['back'] as String? ?? '',
    isKnown: json['is_known'] as bool? ?? false,
    needsReview: json['needs_review'] as bool? ?? false,
  );
}

@immutable
class FlashcardDeck {
  const FlashcardDeck({
    required this.id,
    required this.title,
    required this.cards,
    required this.updatedAt,
    this.description = '',
  });

  final String id;
  final String title;
  final String description;
  final List<StudyFlashcard> cards;
  final DateTime updatedAt;

  int get knownCount => cards.where((c) => c.isKnown).length;
  double get progress => cards.isEmpty ? 0 : knownCount / cards.length;

  FlashcardDeck copyWith({
    String? title,
    String? description,
    List<StudyFlashcard>? cards,
    DateTime? updatedAt,
  }) => FlashcardDeck(
    id: id,
    title: title ?? this.title,
    description: description ?? this.description,
    cards: cards ?? this.cards,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'cards': cards.map((c) => c.toJson()).toList(),
    'updated_at': updatedAt.toIso8601String(),
  };

  factory FlashcardDeck.fromJson(Map<String, dynamic> json) => FlashcardDeck(
    id: json['id'] as String? ?? '',
    title: json['title'] as String? ?? 'Untitled Deck',
    description: json['description'] as String? ?? '',
    cards: (json['cards'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(StudyFlashcard.fromJson)
        .toList(growable: false),
    updatedAt:
        DateTime.tryParse(json['updated_at'] as String? ?? '') ?? DateTime.now(),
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
