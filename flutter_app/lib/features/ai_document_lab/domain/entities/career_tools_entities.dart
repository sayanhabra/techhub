import 'package:flutter/foundation.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/resume_entities.dart';

/// Converts a user-selected [ResumeDraft] into plain text for explicit AI analysis.
String resumeDraftToPlainText(ResumeDraft draft) {
  final buffer = StringBuffer();
  final info = draft.personalInfo;
  if (info.fullName.trim().isNotEmpty) buffer.writeln(info.fullName.trim());
  if (info.jobTitle.trim().isNotEmpty) buffer.writeln(info.jobTitle.trim());
  final contacts = [
    info.email.trim(),
    info.phone.trim(),
    info.location.trim(),
  ].where((e) => e.isNotEmpty).join(' | ');
  if (contacts.isNotEmpty) buffer.writeln(contacts);
  buffer.writeln();

  if (draft.summary.trim().isNotEmpty) {
    buffer
      ..writeln('SUMMARY')
      ..writeln(draft.summary.trim())
      ..writeln();
  }
  if (draft.experience.isNotEmpty) {
    buffer.writeln('EXPERIENCE');
    for (final exp in draft.experience) {
      buffer.writeln('${exp.role} at ${exp.company} (${exp.startDate} - ${exp.isCurrent ? 'Present' : exp.endDate})');
      for (final b in exp.bulletLines) {
        buffer.writeln('- $b');
      }
    }
    buffer.writeln();
  }
  if (draft.education.isNotEmpty) {
    buffer.writeln('EDUCATION');
    for (final edu in draft.education) {
      buffer.writeln('${edu.degree} — ${edu.institution} (${edu.endDate})');
    }
    buffer.writeln();
  }
  if (draft.skills.isNotEmpty) {
    buffer
      ..writeln('SKILLS')
      ..writeln(draft.skills.map((s) => s.name).join(', '))
      ..writeln();
  }
  if (draft.projects.isNotEmpty) {
    buffer.writeln('PROJECTS');
    for (final p in draft.projects) {
      buffer.writeln('${p.title}: ${p.description}');
    }
  }
  return buffer.toString().trim();
}

@immutable
class ResumeAnalysisSection {
  const ResumeAnalysisSection({
    required this.key,
    required this.title,
    required this.status,
    required this.feedback,
    this.recommendations = const [],
  });

  final String key;
  final String title;
  final String status; // strong | needs_attention | missing
  final String feedback;
  final List<String> recommendations;

  factory ResumeAnalysisSection.fromJson(Map<String, dynamic> json) =>
      ResumeAnalysisSection(
        key: json['key'] as String? ?? 'section',
        title: json['title'] as String? ?? 'Section',
        status: json['status'] as String? ?? 'needs_attention',
        feedback: json['feedback'] as String? ?? '',
        recommendations: _readStrings(json['recommendations']),
      );
}

@immutable
class ResumeAnalysisResult {
  const ResumeAnalysisResult({
    required this.sourceName,
    required this.scoreLabel,
    required this.scoreMethodology,
    required this.disclaimer,
    this.approximateReviewScore,
    this.strengths = const [],
    this.improvementOpportunities = const [],
    this.priorityRecommendations = const [],
    this.formattingNotes = const [],
    this.sections = const [],
    this.isMock = false,
  });

  final String sourceName;
  final int? approximateReviewScore;
  final String scoreLabel;
  final String scoreMethodology;
  final List<String> strengths;
  final List<String> improvementOpportunities;
  final List<String> priorityRecommendations;
  final List<String> formattingNotes;
  final List<ResumeAnalysisSection> sections;
  final String disclaimer;
  final bool isMock;

  String toReportText() {
    final buffer = StringBuffer()
      ..writeln('Resume Review — $sourceName')
      ..writeln(
        approximateReviewScore != null
            ? '$scoreLabel: $approximateReviewScore/100'
            : scoreLabel,
      )
      ..writeln(scoreMethodology)
      ..writeln();
    if (strengths.isNotEmpty) {
      buffer.writeln('Strengths:');
      for (final s in strengths) {
        buffer.writeln('- $s');
      }
      buffer.writeln();
    }
    if (priorityRecommendations.isNotEmpty) {
      buffer.writeln('Priority Recommendations:');
      for (final r in priorityRecommendations) {
        buffer.writeln('- $r');
      }
      buffer.writeln();
    }
    if (improvementOpportunities.isNotEmpty) {
      buffer.writeln('Improvement Opportunities:');
      for (final r in improvementOpportunities) {
        buffer.writeln('- $r');
      }
    }
    return buffer.toString().trim();
  }

  factory ResumeAnalysisResult.fromJson(Map<String, dynamic> json) {
    final rawSections = json['sections'] as List<dynamic>? ?? const [];
    return ResumeAnalysisResult(
      sourceName: json['source_name'] as String? ?? 'Resume',
      approximateReviewScore:
          (json['approximate_review_score'] as num?)?.toInt(),
      scoreLabel: json['score_label'] as String? ?? 'Approximate AI Review Score',
      scoreMethodology: json['score_methodology'] as String? ?? '',
      strengths: _readStrings(json['strengths']),
      improvementOpportunities: _readStrings(json['improvement_opportunities']),
      priorityRecommendations: _readStrings(json['priority_recommendations']),
      formattingNotes: _readStrings(json['formatting_notes']),
      sections: rawSections
          .whereType<Map<String, dynamic>>()
          .map(ResumeAnalysisSection.fromJson)
          .toList(growable: false),
      disclaimer: json['disclaimer'] as String? ?? '',
      isMock: json['is_mock'] as bool? ?? false,
    );
  }
}

@immutable
class JobMatchResult {
  const JobMatchResult({
    required this.sourceName,
    required this.scoreLabel,
    required this.scoreMethodology,
    required this.disclaimer,
    this.targetRole,
    this.estimatedRelevanceScore,
    this.matchingSkills = const [],
    this.missingSkills = const [],
    this.relevantExperience = const [],
    this.unevidencedRequirements = const [],
    this.supportedKeywords = const [],
    this.suggestedImprovements = const [],
    this.interviewPrepTopics = const [],
    this.isMock = false,
  });

  final String sourceName;
  final String? targetRole;
  final int? estimatedRelevanceScore;
  final String scoreLabel;
  final String scoreMethodology;
  final List<String> matchingSkills;
  final List<String> missingSkills;
  final List<String> relevantExperience;
  final List<String> unevidencedRequirements;
  final List<String> supportedKeywords;
  final List<String> suggestedImprovements;
  final List<String> interviewPrepTopics;
  final String disclaimer;
  final bool isMock;

  String toReportText() {
    final buffer = StringBuffer()
      ..writeln('Job Match — $sourceName')
      ..writeln(
        estimatedRelevanceScore != null
            ? '$scoreLabel: $estimatedRelevanceScore/100'
            : scoreLabel,
      )
      ..writeln(scoreMethodology)
      ..writeln();
    if (matchingSkills.isNotEmpty) {
      buffer.writeln('Matching Skills: ${matchingSkills.join(', ')}');
    }
    if (missingSkills.isNotEmpty) {
      buffer.writeln('Missing Skills: ${missingSkills.join(', ')}');
    }
    if (suggestedImprovements.isNotEmpty) {
      buffer.writeln('\nSuggested Improvements:');
      for (final s in suggestedImprovements) {
        buffer.writeln('- $s');
      }
    }
    return buffer.toString().trim();
  }

  factory JobMatchResult.fromJson(Map<String, dynamic> json) => JobMatchResult(
    sourceName: json['source_name'] as String? ?? 'Resume',
    targetRole: json['target_role'] as String?,
    estimatedRelevanceScore:
        (json['estimated_relevance_score'] as num?)?.toInt(),
    scoreLabel: json['score_label'] as String? ?? 'Estimated Relevance Score',
    scoreMethodology: json['score_methodology'] as String? ?? '',
    matchingSkills: _readStrings(json['matching_skills']),
    missingSkills: _readStrings(json['missing_skills']),
    relevantExperience: _readStrings(json['relevant_experience']),
    unevidencedRequirements: _readStrings(json['unevidenced_requirements']),
    supportedKeywords: _readStrings(json['supported_keywords']),
    suggestedImprovements: _readStrings(json['suggested_improvements']),
    interviewPrepTopics: _readStrings(json['interview_prep_topics']),
    disclaimer: json['disclaimer'] as String? ?? '',
    isMock: json['is_mock'] as bool? ?? false,
  );
}

enum CoverLetterTone {
  professional('professional'),
  formal('formal'),
  friendlyProfessional('friendly_professional'),
  concise('concise');

  const CoverLetterTone(this.apiValue);
  final String apiValue;
}

enum CoverLetterLength {
  short('short'),
  standard('standard'),
  detailed('detailed');

  const CoverLetterLength(this.apiValue);
  final String apiValue;
}

@immutable
class CoverLetterResult {
  const CoverLetterResult({
    required this.subjectLine,
    required this.letterText,
    required this.disclaimer,
    this.isMock = false,
  });

  final String subjectLine;
  final String letterText;
  final String disclaimer;
  final bool isMock;

  factory CoverLetterResult.fromJson(Map<String, dynamic> json) =>
      CoverLetterResult(
        subjectLine: json['subject_line'] as String? ?? '',
        letterText: json['letter_text'] as String? ?? '',
        disclaimer: json['disclaimer'] as String? ?? '',
        isMock: json['is_mock'] as bool? ?? false,
      );
}

List<String> _readStrings(Object? raw) {
  if (raw is! List) return const [];
  return raw
      .whereType<String>()
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList(growable: false);
}
