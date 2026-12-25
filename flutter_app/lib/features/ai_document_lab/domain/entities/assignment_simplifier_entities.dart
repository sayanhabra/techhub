import 'package:flutter/foundation.dart';

enum AssignmentMode {
  explainQuestion('explain_question'),
  breakDownProblem('break_down_problem'),
  provideHints('provide_hints'),
  explainConcepts('explain_concepts'),
  suggestApproach('suggest_approach'),
  reviewDraft('review_draft'),
  studyOutline('study_outline'),
  completeDraft('complete_draft');

  const AssignmentMode(this.apiValue);
  final String apiValue;
}

enum EducationLevel {
  school('school'),
  highSchool('high_school'),
  undergraduate('undergraduate'),
  postgraduate('postgraduate'),
  general('general');

  const EducationLevel(this.apiValue);
  final String apiValue;
}

@immutable
class AssignmentSection {
  const AssignmentSection({required this.heading, required this.content});
  final String heading;
  final String content;

  factory AssignmentSection.fromJson(Map<String, dynamic> json) =>
      AssignmentSection(
        heading: json['heading'] as String? ?? 'Section',
        content: json['content'] as String? ?? '',
      );
}

@immutable
class AssignmentHelpResult {
  const AssignmentHelpResult({
    required this.title,
    required this.summary,
    required this.disclaimer,
    this.sections = const [],
    this.hints = const [],
    this.nextSteps = const [],
    this.draftLabel,
    this.isMock = false,
  });

  final String title;
  final String summary;
  final List<AssignmentSection> sections;
  final List<String> hints;
  final List<String> nextSteps;
  final String? draftLabel;
  final String disclaimer;
  final bool isMock;

  String toPlainText() {
    final b = StringBuffer()
      ..writeln(title)
      ..writeln();
    if (draftLabel != null && draftLabel!.isNotEmpty) {
      b
        ..writeln('[$draftLabel]')
        ..writeln();
    }
    b
      ..writeln(summary)
      ..writeln();
    for (final s in sections) {
      b
        ..writeln(s.heading)
        ..writeln(s.content)
        ..writeln();
    }
    if (hints.isNotEmpty) {
      b.writeln('Hints:');
      for (final h in hints) {
        b.writeln('- $h');
      }
      b.writeln();
    }
    if (nextSteps.isNotEmpty) {
      b.writeln('Next Steps:');
      for (final n in nextSteps) {
        b.writeln('- $n');
      }
    }
    return b.toString().trim();
  }

  factory AssignmentHelpResult.fromJson(Map<String, dynamic> json) =>
      AssignmentHelpResult(
        title: json['title'] as String? ?? 'Assignment Help',
        summary: json['summary'] as String? ?? '',
        sections: (json['sections'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(AssignmentSection.fromJson)
            .toList(growable: false),
        hints: _strList(json['hints']),
        nextSteps: _strList(json['next_steps']),
        draftLabel: json['draft_label'] as String?,
        disclaimer: json['disclaimer'] as String? ?? '',
        isMock: json['is_mock'] as bool? ?? false,
      );
}

enum SimplificationLevel {
  simpleLanguage('simple_language'),
  beginnerFriendly('beginner_friendly'),
  studentFriendly('student_friendly'),
  professionalPlain('professional_plain'),
  explainTechnicalTerms('explain_technical_terms'),
  paragraphByParagraph('paragraph_by_paragraph'),
  shortSimplified('short_simplified');

  const SimplificationLevel(this.apiValue);
  final String apiValue;
}

@immutable
class SimplifiedGlossaryTerm {
  const SimplifiedGlossaryTerm({required this.term, required this.explanation});
  final String term;
  final String explanation;

  factory SimplifiedGlossaryTerm.fromJson(Map<String, dynamic> json) =>
      SimplifiedGlossaryTerm(
        term: json['term'] as String? ?? '',
        explanation: json['explanation'] as String? ?? '',
      );
}

@immutable
class SimplifiedSection {
  const SimplifiedSection({
    required this.heading,
    required this.simplifiedText,
    this.originalExcerpt = '',
  });
  final String heading;
  final String originalExcerpt;
  final String simplifiedText;

  factory SimplifiedSection.fromJson(Map<String, dynamic> json) =>
      SimplifiedSection(
        heading: json['heading'] as String? ?? 'Section',
        originalExcerpt: json['original_excerpt'] as String? ?? '',
        simplifiedText: json['simplified_text'] as String? ?? '',
      );
}

@immutable
class DocumentSimplifyResult {
  const DocumentSimplifyResult({
    required this.title,
    required this.simplifiedSummary,
    required this.disclaimer,
    this.sections = const [],
    this.importantTerms = const [],
    this.glossary = const [],
    this.preservedWarnings = const [],
    this.domainLimitationNote,
    this.isMock = false,
  });

  final String title;
  final String simplifiedSummary;
  final List<SimplifiedSection> sections;
  final List<String> importantTerms;
  final List<SimplifiedGlossaryTerm> glossary;
  final List<String> preservedWarnings;
  final String? domainLimitationNote;
  final String disclaimer;
  final bool isMock;

  String toPlainText() {
    final b = StringBuffer()
      ..writeln(title)
      ..writeln()
      ..writeln(simplifiedSummary)
      ..writeln();
    for (final s in sections) {
      b
        ..writeln(s.heading)
        ..writeln(s.simplifiedText)
        ..writeln();
    }
    if (preservedWarnings.isNotEmpty) {
      b.writeln('Preserved Warnings & Conditions:');
      for (final w in preservedWarnings) {
        b.writeln('- $w');
      }
      b.writeln();
    }
    if (glossary.isNotEmpty) {
      b.writeln('Glossary:');
      for (final g in glossary) {
        b.writeln('- ${g.term}: ${g.explanation}');
      }
    }
    return b.toString().trim();
  }

  factory DocumentSimplifyResult.fromJson(Map<String, dynamic> json) =>
      DocumentSimplifyResult(
        title: json['title'] as String? ?? 'Simplified Document',
        simplifiedSummary: json['simplified_summary'] as String? ?? '',
        sections: (json['sections'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(SimplifiedSection.fromJson)
            .toList(growable: false),
        importantTerms: _strList(json['important_terms']),
        glossary: (json['glossary'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(SimplifiedGlossaryTerm.fromJson)
            .toList(growable: false),
        preservedWarnings: _strList(json['preserved_warnings']),
        domainLimitationNote: json['domain_limitation_note'] as String?,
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
