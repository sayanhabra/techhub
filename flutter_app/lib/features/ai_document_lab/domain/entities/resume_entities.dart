import 'package:flutter/foundation.dart';

/// Original resume templates supported by the text-based PDF engine.
///
/// Default is [cleanSingleColumn] — simple, readable, no decorative clutter.
enum ResumeTemplateId {
  cleanSingleColumn('clean_single_column'),
  classicMinimal('classic_minimal'),
  modernProfessional('modern_professional');

  const ResumeTemplateId(this.apiValue);
  final String apiValue;

  static ResumeTemplateId fromApi(String? value) {
    for (final id in values) {
      if (id.apiValue == value) return id;
    }
    return ResumeTemplateId.cleanSingleColumn;
  }
}

enum ResumeFontId {
  helvetica('helvetica', 'Helvetica'),
  times('times', 'Times'),
  courier('courier', 'Courier');

  const ResumeFontId(this.apiValue, this.displayName);
  final String apiValue;
  final String displayName;

  static ResumeFontId fromApi(String? value) {
    for (final f in values) {
      if (f.apiValue == value) return f;
    }
    return ResumeFontId.helvetica;
  }
}

enum ResumeSectionType {
  summary('summary'),
  experience('experience'),
  education('education'),
  skills('skills'),
  projects('projects'),
  certifications('certifications'),
  languages('languages');

  const ResumeSectionType(this.apiValue);
  final String apiValue;

  static ResumeSectionType? fromApi(String? value) {
    for (final s in values) {
      if (s.apiValue == value) return s;
    }
    return null;
  }

  static const List<ResumeSectionType> defaultOrder = [
    ResumeSectionType.summary,
    ResumeSectionType.experience,
    ResumeSectionType.education,
    ResumeSectionType.skills,
    ResumeSectionType.projects,
    ResumeSectionType.certifications,
    ResumeSectionType.languages,
  ];
}

enum ResumeAssistAction {
  generateSummary('generate_summary'),
  improveSummary('improve_summary'),
  improveExperienceBullets('improve_experience_bullets'),
  rewriteBulletsProfessionally('rewrite_bullets_professionally'),
  suggestSkills('suggest_skills'),
  generateProjectDescription('generate_project_description'),
  correctGrammar('correct_grammar');

  const ResumeAssistAction(this.apiValue);
  final String apiValue;
}

@immutable
class ResumePersonalInfo {
  const ResumePersonalInfo({
    this.fullName = '',
    this.jobTitle = '',
    this.email = '',
    this.phone = '',
    this.location = '',
    this.website = '',
    this.linkedin = '',
  });

  final String fullName;
  final String jobTitle;
  final String email;
  final String phone;
  final String location;
  final String website;
  final String linkedin;

  bool get hasBasicIdentity => fullName.trim().isNotEmpty;

  ResumePersonalInfo copyWith({
    String? fullName,
    String? jobTitle,
    String? email,
    String? phone,
    String? location,
    String? website,
    String? linkedin,
  }) => ResumePersonalInfo(
    fullName: fullName ?? this.fullName,
    jobTitle: jobTitle ?? this.jobTitle,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    location: location ?? this.location,
    website: website ?? this.website,
    linkedin: linkedin ?? this.linkedin,
  );

  Map<String, dynamic> toJson() => {
    'full_name': fullName,
    'job_title': jobTitle,
    'email': email,
    'phone': phone,
    'location': location,
    'website': website,
    'linkedin': linkedin,
  };

  factory ResumePersonalInfo.fromJson(Map<String, dynamic> json) =>
      ResumePersonalInfo(
        fullName: json['full_name'] as String? ?? '',
        jobTitle: json['job_title'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        location: json['location'] as String? ?? '',
        website: json['website'] as String? ?? '',
        linkedin: json['linkedin'] as String? ?? '',
      );
}

@immutable
class ResumeExperienceItem {
  const ResumeExperienceItem({
    required this.id,
    this.role = '',
    this.company = '',
    this.location = '',
    this.startDate = '',
    this.endDate = '',
    this.isCurrent = false,
    this.bullets = '',
  });

  final String id;
  final String role;
  final String company;
  final String location;
  final String startDate;
  final String endDate;
  final bool isCurrent;
  final String bullets;

  ResumeExperienceItem copyWith({
    String? role,
    String? company,
    String? location,
    String? startDate,
    String? endDate,
    bool? isCurrent,
    String? bullets,
  }) => ResumeExperienceItem(
    id: id,
    role: role ?? this.role,
    company: company ?? this.company,
    location: location ?? this.location,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    isCurrent: isCurrent ?? this.isCurrent,
    bullets: bullets ?? this.bullets,
  );

  List<String> get bulletLines => bullets
      .split('\n')
      .map((line) => line.replaceFirst(RegExp(r'^[\s•\-*]+'), '').trim())
      .where((line) => line.isNotEmpty)
      .toList(growable: false);

  Map<String, dynamic> toJson() => {
    'id': id,
    'role': role,
    'company': company,
    'location': location,
    'start_date': startDate,
    'end_date': endDate,
    'is_current': isCurrent,
    'bullets': bullets,
  };

  factory ResumeExperienceItem.fromJson(Map<String, dynamic> json) =>
      ResumeExperienceItem(
        id: json['id'] as String? ?? '',
        role: json['role'] as String? ?? '',
        company: json['company'] as String? ?? '',
        location: json['location'] as String? ?? '',
        startDate: json['start_date'] as String? ?? '',
        endDate: json['end_date'] as String? ?? '',
        isCurrent: json['is_current'] as bool? ?? false,
        bullets: json['bullets'] as String? ?? '',
      );
}

@immutable
class ResumeEducationItem {
  const ResumeEducationItem({
    required this.id,
    this.degree = '',
    this.institution = '',
    this.location = '',
    this.startDate = '',
    this.endDate = '',
    this.score = '',
  });

  final String id;
  final String degree;
  final String institution;
  final String location;
  final String startDate;
  final String endDate;
  final String score;

  ResumeEducationItem copyWith({
    String? degree,
    String? institution,
    String? location,
    String? startDate,
    String? endDate,
    String? score,
  }) => ResumeEducationItem(
    id: id,
    degree: degree ?? this.degree,
    institution: institution ?? this.institution,
    location: location ?? this.location,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    score: score ?? this.score,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'degree': degree,
    'institution': institution,
    'location': location,
    'start_date': startDate,
    'end_date': endDate,
    'score': score,
  };

  factory ResumeEducationItem.fromJson(Map<String, dynamic> json) =>
      ResumeEducationItem(
        id: json['id'] as String? ?? '',
        degree: json['degree'] as String? ?? '',
        institution: json['institution'] as String? ?? '',
        location: json['location'] as String? ?? '',
        startDate: json['start_date'] as String? ?? '',
        endDate: json['end_date'] as String? ?? '',
        score: json['score'] as String? ?? '',
      );
}

@immutable
class ResumeSkillItem {
  const ResumeSkillItem({
    required this.id,
    required this.name,
    this.level = '',
  });

  final String id;
  final String name;
  final String level;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'level': level};

  factory ResumeSkillItem.fromJson(Map<String, dynamic> json) =>
      ResumeSkillItem(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        level: json['level'] as String? ?? '',
      );
}

@immutable
class ResumeProjectItem {
  const ResumeProjectItem({
    required this.id,
    this.title = '',
    this.techStack = '',
    this.link = '',
    this.description = '',
  });

  final String id;
  final String title;
  final String techStack;
  final String link;
  final String description;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'tech_stack': techStack,
    'link': link,
    'description': description,
  };

  factory ResumeProjectItem.fromJson(Map<String, dynamic> json) =>
      ResumeProjectItem(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        techStack: json['tech_stack'] as String? ?? '',
        link: json['link'] as String? ?? '',
        description: json['description'] as String? ?? '',
      );
}

@immutable
class ResumeCertificationItem {
  const ResumeCertificationItem({
    required this.id,
    this.name = '',
    this.issuer = '',
    this.date = '',
  });

  final String id;
  final String name;
  final String issuer;
  final String date;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'issuer': issuer,
    'date': date,
  };

  factory ResumeCertificationItem.fromJson(Map<String, dynamic> json) =>
      ResumeCertificationItem(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        issuer: json['issuer'] as String? ?? '',
        date: json['date'] as String? ?? '',
      );
}

@immutable
class ResumeLanguageItem {
  const ResumeLanguageItem({
    required this.id,
    required this.name,
    this.proficiency = '',
  });

  final String id;
  final String name;
  final String proficiency;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'proficiency': proficiency,
  };

  factory ResumeLanguageItem.fromJson(Map<String, dynamic> json) =>
      ResumeLanguageItem(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        proficiency: json['proficiency'] as String? ?? '',
      );
}

@immutable
class ResumeDesignSettings {
  const ResumeDesignSettings({
    this.templateId = ResumeTemplateId.cleanSingleColumn,
    this.accentHex = '#243B80',
    this.fontId = ResumeFontId.helvetica,
    this.sectionOrder = ResumeSectionType.defaultOrder,
    this.hiddenSections = const {},
  });

  final ResumeTemplateId templateId;
  final String accentHex;
  final ResumeFontId fontId;
  final List<ResumeSectionType> sectionOrder;
  final Set<ResumeSectionType> hiddenSections;

  bool isVisible(ResumeSectionType section) =>
      !hiddenSections.contains(section);

  ResumeDesignSettings copyWith({
    ResumeTemplateId? templateId,
    String? accentHex,
    ResumeFontId? fontId,
    List<ResumeSectionType>? sectionOrder,
    Set<ResumeSectionType>? hiddenSections,
  }) => ResumeDesignSettings(
    templateId: templateId ?? this.templateId,
    accentHex: accentHex ?? this.accentHex,
    fontId: fontId ?? this.fontId,
    sectionOrder: sectionOrder ?? this.sectionOrder,
    hiddenSections: hiddenSections ?? this.hiddenSections,
  );

  Map<String, dynamic> toJson() => {
    'template_id': templateId.apiValue,
    'accent_hex': accentHex,
    'font_id': fontId.apiValue,
    'section_order': sectionOrder.map((s) => s.apiValue).toList(),
    'hidden_sections': hiddenSections.map((s) => s.apiValue).toList(),
  };

  factory ResumeDesignSettings.fromJson(Map<String, dynamic> json) {
    final rawOrder = json['section_order'] as List<dynamic>? ?? const [];
    final parsedOrder = rawOrder
        .whereType<String>()
        .map(ResumeSectionType.fromApi)
        .whereType<ResumeSectionType>()
        .toList();
    for (final section in ResumeSectionType.defaultOrder) {
      if (!parsedOrder.contains(section)) parsedOrder.add(section);
    }

    final rawHidden = json['hidden_sections'] as List<dynamic>? ?? const [];
    final parsedHidden = rawHidden
        .whereType<String>()
        .map(ResumeSectionType.fromApi)
        .whereType<ResumeSectionType>()
        .toSet();

    return ResumeDesignSettings(
      templateId: ResumeTemplateId.fromApi(json['template_id'] as String?),
      accentHex: json['accent_hex'] as String? ?? '#243B80',
      fontId: ResumeFontId.fromApi(json['font_id'] as String?),
      sectionOrder: parsedOrder,
      hiddenSections: parsedHidden,
    );
  }
}

/// Complete typed local-first Resume document.
@immutable
class ResumeDraft {
  const ResumeDraft({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.personalInfo = const ResumePersonalInfo(),
    this.summary = '',
    this.summaryIsAiDraft = false,
    this.experience = const [],
    this.education = const [],
    this.skills = const [],
    this.projects = const [],
    this.certifications = const [],
    this.languages = const [],
    this.design = const ResumeDesignSettings(),
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ResumePersonalInfo personalInfo;
  final String summary;
  final bool summaryIsAiDraft;
  final List<ResumeExperienceItem> experience;
  final List<ResumeEducationItem> education;
  final List<ResumeSkillItem> skills;
  final List<ResumeProjectItem> projects;
  final List<ResumeCertificationItem> certifications;
  final List<ResumeLanguageItem> languages;
  final ResumeDesignSettings design;

  /// Actual completion score (0.0 – 1.0) calculated strictly from filled fields.
  double get completionProgress {
    var filled = 0;
    const total = 7;
    if (personalInfo.fullName.trim().isNotEmpty &&
        personalInfo.email.trim().isNotEmpty) {
      filled++;
    }
    if (summary.trim().isNotEmpty) filled++;
    if (experience.isNotEmpty) filled++;
    if (education.isNotEmpty) filled++;
    if (skills.isNotEmpty) filled++;
    if (projects.isNotEmpty) filled++;
    if (certifications.isNotEmpty || languages.isNotEmpty) filled++;
    return filled / total;
  }

  ResumeDraft copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
    ResumePersonalInfo? personalInfo,
    String? summary,
    bool? summaryIsAiDraft,
    List<ResumeExperienceItem>? experience,
    List<ResumeEducationItem>? education,
    List<ResumeSkillItem>? skills,
    List<ResumeProjectItem>? projects,
    List<ResumeCertificationItem>? certifications,
    List<ResumeLanguageItem>? languages,
    ResumeDesignSettings? design,
  }) => ResumeDraft(
    id: id ?? this.id,
    title: title ?? this.title,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    personalInfo: personalInfo ?? this.personalInfo,
    summary: summary ?? this.summary,
    summaryIsAiDraft: summaryIsAiDraft ?? this.summaryIsAiDraft,
    experience: experience ?? this.experience,
    education: education ?? this.education,
    skills: skills ?? this.skills,
    projects: projects ?? this.projects,
    certifications: certifications ?? this.certifications,
    languages: languages ?? this.languages,
    design: design ?? this.design,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'personal_info': personalInfo.toJson(),
    'summary': summary,
    'summary_is_ai_draft': summaryIsAiDraft,
    'experience': experience.map((e) => e.toJson()).toList(),
    'education': education.map((e) => e.toJson()).toList(),
    'skills': skills.map((e) => e.toJson()).toList(),
    'projects': projects.map((e) => e.toJson()).toList(),
    'certifications': certifications.map((e) => e.toJson()).toList(),
    'languages': languages.map((e) => e.toJson()).toList(),
    'design': design.toJson(),
  };

  factory ResumeDraft.fromJson(Map<String, dynamic> json) {
    final now = DateTime.now();
    return ResumeDraft(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled Resume',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? now,
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? '') ?? now,
      personalInfo: ResumePersonalInfo.fromJson(
        json['personal_info'] as Map<String, dynamic>? ?? const {},
      ),
      summary: json['summary'] as String? ?? '',
      summaryIsAiDraft: json['summary_is_ai_draft'] as bool? ?? false,
      experience: _readList(json['experience'], ResumeExperienceItem.fromJson),
      education: _readList(json['education'], ResumeEducationItem.fromJson),
      skills: _readList(json['skills'], ResumeSkillItem.fromJson),
      projects: _readList(json['projects'], ResumeProjectItem.fromJson),
      certifications: _readList(
        json['certifications'],
        ResumeCertificationItem.fromJson,
      ),
      languages: _readList(json['languages'], ResumeLanguageItem.fromJson),
      design: ResumeDesignSettings.fromJson(
        json['design'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }

  static List<T> _readList<T>(
    Object? raw,
    T Function(Map<String, dynamic>) parser,
  ) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(parser)
        .toList(growable: false);
  }
}

/// Editable suggestion returned from `POST /api/v1/ai/document/resume/assist`.
@immutable
class ResumeAssistSuggestion {
  const ResumeAssistSuggestion({
    required this.suggestionText,
    required this.disclaimer,
    this.suggestedItems = const [],
    this.isMock = false,
  });

  final String suggestionText;
  final List<String> suggestedItems;
  final String disclaimer;
  final bool isMock;

  factory ResumeAssistSuggestion.fromJson(Map<String, dynamic> json) {
    final rawItems = json['suggested_items'] as List<dynamic>? ?? const [];
    return ResumeAssistSuggestion(
      suggestionText: json['suggestion_text'] as String? ?? '',
      suggestedItems: rawItems
          .whereType<String>()
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(growable: false),
      disclaimer: json['disclaimer'] as String? ?? '',
      isMock: json['is_mock'] as bool? ?? false,
    );
  }
}
