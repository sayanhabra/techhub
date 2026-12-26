import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_document_lab/data/services/resume_pdf_generator.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/resume_entities.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/controllers/resume_builder_controller.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/widgets/resume_builder_widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

const List<String> _kAccentSwatches = [
  '#243B80',
  '#0F766E',
  '#4F46E5',
  '#1F2937',
  '#B45309',
  '#991B1B',
];

/// Phase 14.5 AI Resume Builder screen inside AI Document Lab.
///
/// Works fully offline for manual creation, customization, preview, and
/// text-based A4 PDF export. AI writing assistance is optional and explicit.
class AiResumeBuilderScreen extends ConsumerStatefulWidget {
  const AiResumeBuilderScreen({super.key});

  @override
  ConsumerState<AiResumeBuilderScreen> createState() =>
      _AiResumeBuilderScreenState();
}

class _AiResumeBuilderScreenState extends ConsumerState<AiResumeBuilderScreen> {
  int _tabIndex = 0; // 0 = Edit, 1 = Design, 2 = Preview & Export
  bool _showList = true;
  bool _isExporting = false;

  Future<void> _showCreateDialog() async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.aiResumeCreateNew),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: l10n.aiResumeTitleField,
            hintText: l10n.aiResumeTitleHint,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.aiResumeCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: Text(l10n.aiResumeCreate),
          ),
        ],
      ),
    );
    controller.dispose();
    if (title != null) {
      await ref
          .read(resumeBuilderControllerProvider.notifier)
          .createDraft(title: title);
      if (mounted) {
        setState(() {
          _showList = false;
          _tabIndex = 0;
        });
      }
    }
  }

  Future<void> _showRenameDialog(ResumeDraft draft) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: draft.title);
    final next = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.aiResumeRename),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.aiResumeCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: Text(l10n.aiResumeSave),
          ),
        ],
      ),
    );
    controller.dispose();
    if (next != null && next.trim().isNotEmpty) {
      await ref
          .read(resumeBuilderControllerProvider.notifier)
          .renameDraft(draft.id, next);
    }
  }

  Future<void> _exportAndShare(ResumeDraft draft) async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final file = await ResumePdfGenerator.exportToTempFile(draft);
      await ref
          .read(resumeBuilderControllerProvider.notifier)
          .recordExportHistory(draft);
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], text: draft.title),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).aiResumeExportFailed),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(resumeBuilderControllerProvider);
    final controller = ref.read(resumeBuilderControllerProvider.notifier);
    final activeDraft = state.activeDraft;

    final showingEditor = !_showList && activeDraft != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(showingEditor ? activeDraft.title : l10n.aiResumeTitle),
        leading: showingEditor
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => setState(() => _showList = true),
              )
            : null,
        actions: [
          if (!showingEditor)
            IconButton(
              tooltip: l10n.aiResumeCreateNew,
              onPressed: _showCreateDialog,
              icon: const Icon(Icons.add_rounded),
            ),
          if (showingEditor)
            IconButton(
              tooltip: l10n.aiResumeExportPdf,
              onPressed: _isExporting
                  ? null
                  : () => _exportAndShare(activeDraft),
              icon: _isExporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.picture_as_pdf_outlined),
            ),
        ],
      ),
      body: showingEditor
          ? IndexedStack(
              index: _tabIndex,
              children: [
                _ResumeEditTab(
                  draft: activeDraft,
                  isAiLoading: state.isAiLoading,
                  errorMessage: state.errorMessage,
                  onUpdate: controller.updateActiveDraft,
                  onRequestAi:
                      (action, text, role, contextHint) =>
                          controller.requestAiAssist(
                            action: action,
                            inputText: text,
                            outputLanguageCode: Localizations.localeOf(
                              context,
                            ).languageCode,
                            targetRole: role,
                            contextHint: contextHint,
                          ),
                ),
                _ResumeDesignTab(
                  draft: activeDraft,
                  onUpdateDesign: controller.updateDesign,
                  onReorderSections: controller.reorderSections,
                  onToggleVisibility: controller.toggleSectionVisibility,
                ),
                _ResumePreviewTab(
                  draft: activeDraft,
                  isExporting: _isExporting,
                  onExport: () => _exportAndShare(activeDraft),
                ),
              ],
            )
          : _MyResumesView(
              drafts: state.drafts,
              onCreate: _showCreateDialog,
              onOpen: (id) {
                controller.openDraft(id);
                setState(() {
                  _showList = false;
                  _tabIndex = 0;
                });
              },
              onRename: _showRenameDialog,
              onDuplicate: controller.duplicateDraft,
              onDelete: controller.deleteDraft,
            ),
      bottomNavigationBar: showingEditor
          ? NavigationBar(
              selectedIndex: _tabIndex,
              onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.edit_note_rounded),
                  label: l10n.aiResumeTabEdit,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.palette_outlined),
                  label: l10n.aiResumeTabDesign,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.visibility_outlined),
                  label: l10n.aiResumeTabExport,
                ),
              ],
            )
          : null,
    );
  }
}

class _MyResumesView extends StatelessWidget {
  const _MyResumesView({
    required this.drafts,
    required this.onCreate,
    required this.onOpen,
    required this.onRename,
    required this.onDuplicate,
    required this.onDelete,
  });

  final List<ResumeDraft> drafts;
  final VoidCallback onCreate;
  final ValueChanged<String> onOpen;
  final ValueChanged<ResumeDraft> onRename;
  final ValueChanged<String> onDuplicate;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: AppRadii.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.badge_outlined,
                size: 36,
                color: AppColors.primary,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.aiResumeHeroTitle,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.aiResumeHeroSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TechHubPrimaryButton(
                label: l10n.aiResumeCreateNew,
                onPressed: onCreate,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.aiResumeMyResumes,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (drafts.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: Center(
              child: Text(
                l10n.aiResumeEmptyList,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          ...drafts.map(
            (d) => ResumeDraftCard(
              draft: d,
              onOpen: () => onOpen(d.id),
              onRename: () => onRename(d),
              onDuplicate: () => onDuplicate(d.id),
              onDelete: () => onDelete(d.id),
            ),
          ),
      ],
    );
  }
}

class _ResumeEditTab extends StatelessWidget {
  const _ResumeEditTab({
    required this.draft,
    required this.isAiLoading,
    required this.onUpdate,
    required this.onRequestAi,
    this.errorMessage,
  });

  final ResumeDraft draft;
  final bool isAiLoading;
  final String? errorMessage;
  final ValueChanged<ResumeDraft> onUpdate;
  final Future<ResumeAssistSuggestion?> Function(
    ResumeAssistAction action,
    String text,
    String? role,
    String? contextHint,
  ) onRequestAi;

  String _uid(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}';

  Future<void> _editPersonal(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final info = draft.personalInfo;
    final nameC = TextEditingController(text: info.fullName);
    final titleC = TextEditingController(text: info.jobTitle);
    final emailC = TextEditingController(text: info.email);
    final phoneC = TextEditingController(text: info.phone);
    final locC = TextEditingController(text: info.location);
    final linkC = TextEditingController(text: info.linkedin);
    final webC = TextEditingController(text: info.website);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.aiResumePersonalInfo),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameC, decoration: InputDecoration(labelText: l10n.aiResumeFullName)),
              TextField(controller: titleC, decoration: InputDecoration(labelText: l10n.aiResumeJobTitle)),
              TextField(controller: emailC, decoration: InputDecoration(labelText: l10n.aiResumeEmail)),
              TextField(controller: phoneC, decoration: InputDecoration(labelText: l10n.aiResumePhone)),
              TextField(controller: locC, decoration: InputDecoration(labelText: l10n.aiResumeLocation)),
              TextField(controller: linkC, decoration: InputDecoration(labelText: l10n.aiResumeLinkedIn)),
              TextField(controller: webC, decoration: InputDecoration(labelText: l10n.aiResumeWebsite)),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.aiResumeCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.aiResumeSave)),
        ],
      ),
    );
    if (saved == true) {
      onUpdate(
        draft.copyWith(
          personalInfo: info.copyWith(
            fullName: nameC.text.trim(),
            jobTitle: titleC.text.trim(),
            email: emailC.text.trim(),
            phone: phoneC.text.trim(),
            location: locC.text.trim(),
            linkedin: linkC.text.trim(),
            website: webC.text.trim(),
          ),
        ),
      );
    }
    for (final c in [nameC, titleC, emailC, phoneC, locC, linkC, webC]) {
      c.dispose();
    }
  }

  Future<void> _editSummary(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final summaryC = TextEditingController(text: draft.summary);
    var usedAi = draft.summaryIsAiDraft;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.aiResumeSectionSummary),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: summaryC,
                minLines: 4,
                maxLines: 8,
                decoration: InputDecoration(
                  hintText: l10n.aiResumeSummaryHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 6,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.auto_awesome_outlined, size: 16),
                    label: Text(l10n.aiResumeAiImprove),
                    onPressed: () async {
                      final seed = summaryC.text.trim().isEmpty
                          ? '${draft.personalInfo.jobTitle} | ${draft.skills.map((s) => s.name).join(', ')}'
                          : summaryC.text.trim();
                      final action = summaryC.text.trim().isEmpty
                          ? ResumeAssistAction.generateSummary
                          : ResumeAssistAction.improveSummary;
                      final suggestion = await onRequestAi(
                        action,
                        seed,
                        draft.personalInfo.jobTitle,
                        null,
                      );
                      if (suggestion != null && suggestion.suggestionText.isNotEmpty) {
                        summaryC.text = suggestion.suggestionText;
                        usedAi = true;
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.aiResumeCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.aiResumeSave)),
        ],
      ),
    );
    if (saved == true) {
      onUpdate(
        draft.copyWith(summary: summaryC.text.trim(), summaryIsAiDraft: usedAi),
      );
    }
    summaryC.dispose();
  }

  Future<void> _editExperience(
    BuildContext context, [
    ResumeExperienceItem? existing,
  ]) async {
    final l10n = AppLocalizations.of(context);
    final roleC = TextEditingController(text: existing?.role ?? '');
    final compC = TextEditingController(text: existing?.company ?? '');
    final startC = TextEditingController(text: existing?.startDate ?? '');
    final endC = TextEditingController(text: existing?.endDate ?? '');
    final bulletsC = TextEditingController(text: existing?.bullets ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.aiResumeSectionExperience),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: roleC, decoration: InputDecoration(labelText: l10n.aiResumeRole)),
              TextField(controller: compC, decoration: InputDecoration(labelText: l10n.aiResumeCompany)),
              TextField(controller: startC, decoration: InputDecoration(labelText: l10n.aiResumeStartDate)),
              TextField(controller: endC, decoration: InputDecoration(labelText: l10n.aiResumeEndDate)),
              const SizedBox(height: AppSpacing.xs),
              TextField(
                controller: bulletsC,
                minLines: 3,
                maxLines: 6,
                decoration: InputDecoration(
                  labelText: l10n.aiResumeBullets,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Align(
                alignment: Alignment.centerLeft,
                child: ActionChip(
                  avatar: const Icon(Icons.auto_awesome_outlined, size: 16),
                  label: Text(l10n.aiResumeAiImprove),
                  onPressed: () async {
                    if (bulletsC.text.trim().isEmpty) return;
                    final res = await onRequestAi(
                      ResumeAssistAction.improveExperienceBullets,
                      bulletsC.text.trim(),
                      roleC.text.trim(),
                      compC.text.trim(),
                    );
                    if (res != null && res.suggestionText.isNotEmpty) {
                      bulletsC.text = res.suggestionText;
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.aiResumeCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.aiResumeSave)),
        ],
      ),
    );
    if (saved == true) {
      final item = ResumeExperienceItem(
        id: existing?.id ?? _uid('exp'),
        role: roleC.text.trim(),
        company: compC.text.trim(),
        startDate: startC.text.trim(),
        endDate: endC.text.trim(),
        bullets: bulletsC.text.trim(),
      );
      final list = existing == null
          ? [...draft.experience, item]
          : draft.experience
                .map((e) => e.id == existing.id ? item : e)
                .toList(growable: false);
      onUpdate(draft.copyWith(experience: list));
    }
    for (final c in [roleC, compC, startC, endC, bulletsC]) {
      c.dispose();
    }
  }

  Future<void> _addSimpleEntry(
    BuildContext context, {
    required String title,
    required String primaryLabel,
    required String secondaryLabel,
    required void Function(String a, String b) onSave,
  }) async {
    final l10n = AppLocalizations.of(context);
    final aC = TextEditingController();
    final bC = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: aC, autofocus: true, decoration: InputDecoration(labelText: primaryLabel)),
            TextField(controller: bC, decoration: InputDecoration(labelText: secondaryLabel)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.aiResumeCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.aiResumeSave)),
        ],
      ),
    );
    if (saved == true && aC.text.trim().isNotEmpty) {
      onSave(aC.text.trim(), bC.text.trim());
    }
    aC.dispose();
    bC.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pct = (draft.completionProgress * 100).round();

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        if (errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(
              errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: LinearProgressIndicator(
                value: draft.completionProgress,
                minHeight: 7,
                borderRadius: AppRadii.chip,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text('$pct%', style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _SectionCard(
          title: l10n.aiResumePersonalInfo,
          subtitle: draft.personalInfo.fullName.isEmpty
              ? l10n.aiResumeTapToEdit
              : draft.personalInfo.fullName,
          onTap: () => _editPersonal(context),
        ),
        _SectionCard(
          title: l10n.aiResumeSectionSummary,
          subtitle: draft.summary.isEmpty
              ? l10n.aiResumeTapToEdit
              : '${draft.summaryIsAiDraft ? '[AI draft] ' : ''}${draft.summary}',
          onTap: () => _editSummary(context),
        ),
        _SectionCard(
          title: '${l10n.aiResumeSectionExperience} (${draft.experience.length})',
          subtitle: draft.experience.isEmpty
              ? l10n.aiResumeTapToAdd
              : draft.experience.map((e) => e.role).join(', '),
          onTap: () => _editExperience(context),
        ),
        _SectionCard(
          title: '${l10n.aiResumeSectionEducation} (${draft.education.length})',
          subtitle: draft.education.isEmpty
              ? l10n.aiResumeTapToAdd
              : draft.education.map((e) => e.degree).join(', '),
          onTap: () => _addSimpleEntry(
            context,
            title: l10n.aiResumeSectionEducation,
            primaryLabel: l10n.aiResumeDegree,
            secondaryLabel: l10n.aiResumeInstitution,
            onSave: (deg, inst) => onUpdate(
              draft.copyWith(
                education: [
                  ...draft.education,
                  ResumeEducationItem(
                    id: _uid('edu'),
                    degree: deg,
                    institution: inst,
                  ),
                ],
              ),
            ),
          ),
        ),
        _SectionCard(
          title: '${l10n.aiResumeSectionSkills} (${draft.skills.length})',
          subtitle: draft.skills.isEmpty
              ? l10n.aiResumeTapToAdd
              : draft.skills.map((s) => s.name).join(', '),
          onTap: () => _addSimpleEntry(
            context,
            title: l10n.aiResumeSectionSkills,
            primaryLabel: l10n.aiResumeSkillName,
            secondaryLabel: l10n.aiResumeLevelOptional,
            onSave: (name, lvl) => onUpdate(
              draft.copyWith(
                skills: [
                  ...draft.skills,
                  ResumeSkillItem(id: _uid('sk'), name: name, level: lvl),
                ],
              ),
            ),
          ),
        ),
        _SectionCard(
          title: '${l10n.aiResumeSectionProjects} (${draft.projects.length})',
          subtitle: draft.projects.isEmpty
              ? l10n.aiResumeTapToAdd
              : draft.projects.map((p) => p.title).join(', '),
          onTap: () => _addSimpleEntry(
            context,
            title: l10n.aiResumeSectionProjects,
            primaryLabel: l10n.aiResumeProjectTitle,
            secondaryLabel: l10n.aiResumeProjectDesc,
            onSave: (t, d) => onUpdate(
              draft.copyWith(
                projects: [
                  ...draft.projects,
                  ResumeProjectItem(id: _uid('pr'), title: t, description: d),
                ],
              ),
            ),
          ),
        ),
        _SectionCard(
          title:
              '${l10n.aiResumeSectionCertifications} (${draft.certifications.length})',
          subtitle: draft.certifications.isEmpty
              ? l10n.aiResumeTapToAdd
              : draft.certifications.map((c) => c.name).join(', '),
          onTap: () => _addSimpleEntry(
            context,
            title: l10n.aiResumeSectionCertifications,
            primaryLabel: l10n.aiResumeCertName,
            secondaryLabel: l10n.aiResumeIssuer,
            onSave: (n, iss) => onUpdate(
              draft.copyWith(
                certifications: [
                  ...draft.certifications,
                  ResumeCertificationItem(
                    id: _uid('cert'),
                    name: n,
                    issuer: iss,
                  ),
                ],
              ),
            ),
          ),
        ),
        _SectionCard(
          title: '${l10n.aiResumeSectionLanguages} (${draft.languages.length})',
          subtitle: draft.languages.isEmpty
              ? l10n.aiResumeTapToAdd
              : draft.languages.map((l) => l.name).join(', '),
          onTap: () => _addSimpleEntry(
            context,
            title: l10n.aiResumeSectionLanguages,
            primaryLabel: l10n.aiResumeLanguageName,
            secondaryLabel: l10n.aiResumeProficiency,
            onSave: (n, p) => onUpdate(
              draft.copyWith(
                languages: [
                  ...draft.languages,
                  ResumeLanguageItem(
                    id: _uid('lang'),
                    name: n,
                    proficiency: p,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (isAiLoading)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: AppRadii.card,
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: ListTile(
        onTap: onTap,
        title: Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}

class _ResumeDesignTab extends StatelessWidget {
  const _ResumeDesignTab({
    required this.draft,
    required this.onUpdateDesign,
    required this.onReorderSections,
    required this.onToggleVisibility,
  });

  final ResumeDraft draft;
  final ValueChanged<ResumeDesignSettings> onUpdateDesign;
  final void Function(int oldIndex, int newIndex) onReorderSections;
  final ValueChanged<ResumeSectionType> onToggleVisibility;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final design = draft.design;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text(
          l10n.aiResumeTemplatesLabel,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: ResumeTemplateId.values
              .map(
                (tpl) => ChoiceChip(
                  label: Text(resumeTemplateLabel(l10n, tpl)),
                  selected: design.templateId == tpl,
                  onSelected: (_) =>
                      onUpdateDesign(design.copyWith(templateId: tpl)),
                ),
              )
              .toList(growable: false),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.aiResumeAccentColor,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          children: _kAccentSwatches
              .map((hex) {
                final color = parseResumeAccent(hex);
                final selected =
                    design.accentHex.toUpperCase() == hex.toUpperCase();
                return GestureDetector(
                  onTap: () => onUpdateDesign(design.copyWith(accentHex: hex)),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: selected
                          ? Border.all(
                              color: theme.colorScheme.onSurface,
                              width: 2.5,
                            )
                          : null,
                    ),
                  ),
                );
              })
              .toList(growable: false),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.aiResumeFontLabel,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          children: ResumeFontId.values
              .map(
                (font) => ChoiceChip(
                  label: Text(font.displayName),
                  selected: design.fontId == font,
                  onSelected: (_) =>
                      onUpdateDesign(design.copyWith(fontId: font)),
                ),
              )
              .toList(growable: false),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.aiResumeSectionOrderLabel,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          onReorderItem: (oldIndex, newIndex) => onReorderSections(
            oldIndex,
            newIndex > oldIndex ? newIndex + 1 : newIndex,
          ),
          children: [
            for (final section in design.sectionOrder)
              ListTile(
                key: ValueKey(section),
                leading: const Icon(Icons.drag_handle_rounded),
                title: Text(resumeSectionLabel(l10n, section)),
                trailing: Switch(
                  value: design.isVisible(section),
                  onChanged: (_) => onToggleVisibility(section),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ResumePreviewTab extends StatelessWidget {
  const _ResumePreviewTab({
    required this.draft,
    required this.isExporting,
    required this.onExport,
  });

  final ResumeDraft draft;
  final bool isExporting;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        ResumePreviewPaper(draft: draft),
        const SizedBox(height: AppSpacing.lg),
        TechHubPrimaryButton(
          label: l10n.aiResumeExportPdf,
          onPressed: isExporting ? null : onExport,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.aiResumeLocalPrivacyNote,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
