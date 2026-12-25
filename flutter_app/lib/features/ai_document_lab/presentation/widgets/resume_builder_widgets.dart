import 'package:flutter/material.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/resume_entities.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

Color parseResumeAccent(String hex) {
  final cleaned = hex.replaceAll('#', '').trim();
  if (cleaned.length == 6) {
    final value = int.tryParse(cleaned, radix: 16);
    if (value != null) return Color(0xFF000000 | value);
  }
  return AppColors.primary;
}

String resumeSectionLabel(AppLocalizations l10n, ResumeSectionType section) =>
    switch (section) {
      ResumeSectionType.summary => l10n.aiResumeSectionSummary,
      ResumeSectionType.experience => l10n.aiResumeSectionExperience,
      ResumeSectionType.education => l10n.aiResumeSectionEducation,
      ResumeSectionType.skills => l10n.aiResumeSectionSkills,
      ResumeSectionType.projects => l10n.aiResumeSectionProjects,
      ResumeSectionType.certifications => l10n.aiResumeSectionCertifications,
      ResumeSectionType.languages => l10n.aiResumeSectionLanguages,
    };

String resumeTemplateLabel(AppLocalizations l10n, ResumeTemplateId id) =>
    switch (id) {
      ResumeTemplateId.cleanSingleColumn => l10n.aiResumeTemplateClean,
      ResumeTemplateId.classicMinimal => l10n.aiResumeTemplateClassic,
      ResumeTemplateId.modernProfessional => l10n.aiResumeTemplateModern,
    };

/// Draft card shown in My Resumes list with real completion progress.
class ResumeDraftCard extends StatelessWidget {
  const ResumeDraftCard({
    required this.draft,
    required this.onOpen,
    required this.onRename,
    required this.onDuplicate,
    required this.onDelete,
    super.key,
  });

  final ResumeDraft draft;
  final VoidCallback onOpen;
  final VoidCallback onRename;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final pct = (draft.completionProgress * 100).round();

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: AppRadii.card,
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: onOpen,
        borderRadius: AppRadii.card,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: parseResumeAccent(
                        draft.design.accentHex,
                      ).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Icon(
                      Icons.badge_outlined,
                      color: parseResumeAccent(draft.design.accentHex),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          draft.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          resumeTemplateLabel(l10n, draft.design.templateId),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'rename':
                          onRename();
                        case 'duplicate':
                          onDuplicate();
                        case 'delete':
                          onDelete();
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'rename',
                        child: Text(l10n.aiResumeRename),
                      ),
                      PopupMenuItem(
                        value: 'duplicate',
                        child: Text(l10n.aiResumeDuplicate),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(l10n.aiResumeDelete),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: draft.completionProgress,
                      borderRadius: AppRadii.chip,
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    '$pct%',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Clean white paper-like live preview of the resume matching the chosen template.
class ResumePreviewPaper extends StatelessWidget {
  const ResumePreviewPaper({required this.draft, super.key});

  final ResumeDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accent = parseResumeAccent(draft.design.accentHex);
    final template = draft.design.templateId;
    final info = draft.personalInfo;
    final fontFamily = switch (draft.design.fontId) {
      ResumeFontId.times => 'serif',
      ResumeFontId.courier => 'monospace',
      ResumeFontId.helvetica => null,
    };
    final contacts = [
      info.email.trim(),
      info.phone.trim(),
      info.location.trim(),
      info.linkedin.trim(),
      info.website.trim(),
    ].where((e) => e.isNotEmpty).toList(growable: false);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadii.md),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: DefaultTextStyle(
        style: TextStyle(
          color: const Color(0xFF1F2937),
          fontSize: 12,
          height: 1.4,
          fontFamily: fontFamily,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(info, contacts, template, accent),
            const SizedBox(height: 10),
            for (final section in draft.design.sectionOrder)
              if (draft.design.isVisible(section))
                ?_buildSection(l10n, section, template, accent),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
    ResumePersonalInfo info,
    List<String> contacts,
    ResumeTemplateId template,
    Color accent,
  ) {
    final name = info.fullName.trim().isEmpty
        ? 'Your Name'
        : info.fullName.trim();
    final isModern = template == ResumeTemplateId.modernProfessional;
    final isClassic = template == ResumeTemplateId.classicMinimal;

    final content = Column(
      crossAxisAlignment: isClassic
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: isClassic ? Colors.black : accent,
          ),
        ),
        if (info.jobTitle.trim().isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            info.jobTitle.trim(),
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: isModern ? accent : const Color(0xFF374151),
            ),
          ),
        ],
        if (contacts.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            contacts.join('  •  '),
            textAlign: isClassic ? TextAlign.center : TextAlign.start,
            style: const TextStyle(fontSize: 10.5, color: Color(0xFF4B5563)),
          ),
        ],
      ],
    );

    if (isModern) {
      return Container(
        padding: const EdgeInsets.only(left: 10, top: 2, bottom: 2),
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: accent, width: 3.5)),
        ),
        child: content,
      );
    }
    return Column(
      crossAxisAlignment: isClassic
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        content,
        const SizedBox(height: 8),
        Divider(
          color: isClassic ? Colors.grey.shade500 : accent,
          thickness: 1,
          height: 1,
        ),
      ],
    );
  }

  Widget _heading(String title, ResumeTemplateId template, Color accent) {
    final isClassic = template == ResumeTemplateId.classicMinimal;
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
              color: isClassic ? Colors.black : accent,
            ),
          ),
          const SizedBox(height: 2),
          Divider(
            color: isClassic ? Colors.grey.shade400 : accent,
            thickness: 0.6,
            height: 1,
          ),
        ],
      ),
    );
  }

  Widget? _buildSection(
    AppLocalizations l10n,
    ResumeSectionType section,
    ResumeTemplateId template,
    Color accent,
  ) {
    switch (section) {
      case ResumeSectionType.summary:
        if (draft.summary.trim().isEmpty) return null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(resumeSectionLabel(l10n, section), template, accent),
            Text(draft.summary.trim()),
          ],
        );
      case ResumeSectionType.experience:
        if (draft.experience.isEmpty) return null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(resumeSectionLabel(l10n, section), template, accent),
            ...draft.experience.map(
              (exp) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            exp.role.trim().isEmpty ? 'Role' : exp.role.trim(),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          [
                            exp.startDate.trim(),
                            exp.isCurrent ? 'Present' : exp.endDate.trim(),
                          ].where((e) => e.isNotEmpty).join(' – '),
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                      ],
                    ),
                    if (exp.company.trim().isNotEmpty)
                      Text(
                        exp.company.trim(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    for (final b in exp.bulletLines)
                      Padding(
                        padding: const EdgeInsets.only(left: 8, top: 2),
                        child: Text('• $b', style: const TextStyle(fontSize: 11)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      case ResumeSectionType.education:
        if (draft.education.isEmpty) return null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(resumeSectionLabel(l10n, section), template, accent),
            ...draft.education.map(
              (edu) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  [
                    edu.degree.trim(),
                    edu.institution.trim(),
                    edu.endDate.trim(),
                    edu.score.trim(),
                  ].where((e) => e.isNotEmpty).join(' • '),
                ),
              ),
            ),
          ],
        );
      case ResumeSectionType.skills:
        if (draft.skills.isEmpty) return null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(resumeSectionLabel(l10n, section), template, accent),
            Text(
              draft.skills
                  .map(
                    (s) => s.level.trim().isNotEmpty
                        ? '${s.name} (${s.level})'
                        : s.name,
                  )
                  .join('  •  '),
            ),
          ],
        );
      case ResumeSectionType.projects:
        if (draft.projects.isEmpty) return null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(resumeSectionLabel(l10n, section), template, accent),
            ...draft.projects.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [p.title, p.techStack]
                          .where((e) => e.trim().isNotEmpty)
                          .join(' | '),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    if (p.description.trim().isNotEmpty)
                      Text(
                        p.description.trim(),
                        style: const TextStyle(fontSize: 11),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      case ResumeSectionType.certifications:
        if (draft.certifications.isEmpty) return null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(resumeSectionLabel(l10n, section), template, accent),
            ...draft.certifications.map(
              (c) => Text(
                [c.name, c.issuer, c.date]
                    .where((e) => e.trim().isNotEmpty)
                    .join(' • '),
              ),
            ),
          ],
        );
      case ResumeSectionType.languages:
        if (draft.languages.isEmpty) return null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(resumeSectionLabel(l10n, section), template, accent),
            Text(
              draft.languages
                  .map(
                    (l) => l.proficiency.trim().isNotEmpty
                        ? '${l.name} (${l.proficiency})'
                        : l.name,
                  )
                  .join('  •  '),
            ),
          ],
        );
    }
  }
}
