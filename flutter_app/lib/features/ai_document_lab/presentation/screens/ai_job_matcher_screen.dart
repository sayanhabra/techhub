import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/career_tools_entities.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/pdf_summary_entities.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/controllers/pdf_summary_controller.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/controllers/resume_builder_controller.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Feature B: Job Description Matcher (`/ai-document-lab/job-matcher`).
class AiJobMatcherScreen extends ConsumerStatefulWidget {
  const AiJobMatcherScreen({super.key});

  @override
  ConsumerState<AiJobMatcherScreen> createState() => _AiJobMatcherScreenState();
}

class _AiJobMatcherScreenState extends ConsumerState<AiJobMatcherScreen> {
  final TextEditingController _resumeTextC = TextEditingController();
  final TextEditingController _jdC = TextEditingController();
  final TextEditingController _roleC = TextEditingController();
  SelectedPdfDocument? _selectedPdf;
  String? _selectedDraftId;
  bool _isLoading = false;
  String? _error;
  JobMatchResult? _result;

  @override
  void dispose() {
    _resumeTextC.dispose();
    _jdC.dispose();
    _roleC.dispose();
    super.dispose();
  }

  Future<void> _pickPdf() async {
    try {
      final picked = await ref
          .read(documentLabPdfFileServiceProvider)
          .pickPdfFiles(allowMultiple: false);
      if (picked.isEmpty || !mounted) return;
      final file = picked.first;
      setState(() {
        _selectedPdf = SelectedPdfDocument(
          filePath: file.path,
          fileName: file.name,
          fileSizeBytes: file.sizeBytes ?? 0,
        );
        _selectedDraftId = null;
        _error = null;
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Unable to select PDF file.');
    }
  }

  Future<void> _runMatch() async {
    final l10n = AppLocalizations.of(context);
    if (!ref.read(authControllerProvider).isAuthenticated) {
      context.push(AppRoutes.login);
      return;
    }
    if (_jdC.text.trim().isEmpty) {
      setState(() => _error = l10n.aiMatcherJdRequired);
      return;
    }

    String? text = _resumeTextC.text.trim().isNotEmpty
        ? _resumeTextC.text.trim()
        : null;
    if (_selectedDraftId != null) {
      final draft = ref
          .read(resumeBuilderControllerProvider)
          .drafts
          .where((d) => d.id == _selectedDraftId)
          .firstOrNull;
      if (draft != null) text = resumeDraftToPlainText(draft);
    }
    if (_selectedPdf == null && (text == null || text.isEmpty)) {
      setState(() => _error = l10n.aiCareerResumeInputRequired);
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final res = await ref
          .read(documentLabRemoteDatasourceProvider)
          .matchResumeToJob(
            jobDescription: _jdC.text.trim(),
            outputLanguageCode: Localizations.localeOf(context).languageCode,
            document: _selectedPdf,
            resumeText: _selectedPdf == null ? text : null,
            targetRole: _roleC.text.trim(),
          );
      if (!mounted) return;
      setState(() {
        _result = res;
        _isLoading = false;
      });
      await ref
          .read(historyControllerProvider.notifier)
          .recordSuccess(
            slug: 'ai-doc-job-matcher',
            toolName: 'Job Description Matcher',
            summary: (res.targetRole ?? res.sourceName) + ' — ' + (res.estimatedRelevanceScore != null
                ? 'Estimated relevance: ${res.estimatedRelevanceScore}/100'
                : 'Completed job description comparison'),
          );
    } on DioException catch (err) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = err.error is ApiException
            ? (err.error! as ApiException).message
            : l10n.aiCareerGenericError;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = l10n.aiCareerGenericError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final drafts = ref.watch(
      resumeBuilderControllerProvider.select((s) => s.drafts),
    );
    final result = _result;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aiMatcherTitle),
        actions: [
          if (result != null) ...[
            IconButton(
              icon: const Icon(Icons.copy_all_rounded),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: result.toReportText()));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.aiCareerCopied)),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.share_outlined),
              onPressed: () => SharePlus.instance.share(
                ShareParams(text: result.toReportText()),
              ),
            ),
          ],
        ],
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: AppSpacing.md),
                  Text(l10n.aiMatcherProcessing),
                ],
              ),
            )
          : result != null
          ? _MatchResultView(
              result: result,
              onRetry: () => setState(() => _result = null),
            )
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                if (_error != null) ...[
                  Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                  const SizedBox(height: AppSpacing.sm),
                ],
                OutlinedButton.icon(
                  onPressed: _pickPdf,
                  icon: const Icon(Icons.upload_file_rounded),
                  label: Text(_selectedPdf?.fileName ?? l10n.aiCareerUploadPdf),
                ),
                if (drafts.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: drafts
                        .map(
                          (d) => ChoiceChip(
                            label: Text(d.title),
                            selected: _selectedDraftId == d.id,
                            onSelected: (sel) => setState(() {
                              _selectedDraftId = sel ? d.id : null;
                              if (sel) _selectedPdf = null;
                            }),
                          ),
                        )
                        .toList(growable: false),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _resumeTextC,
                  minLines: 4,
                  maxLines: 7,
                  decoration: InputDecoration(
                    labelText: l10n.aiCareerPasteResume,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _jdC,
                  minLines: 5,
                  maxLines: 9,
                  maxLength: 8000,
                  decoration: InputDecoration(
                    labelText: l10n.aiMatcherJobDescription,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _roleC,
                  decoration: InputDecoration(
                    labelText: l10n.aiCareerTargetRoleOptional,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                TechHubPrimaryButton(
                  label: l10n.aiMatcherAction,
                  onPressed: _runMatch,
                ),
              ],
            ),
    );
  }
}

class _MatchResultView extends StatelessWidget {
  const _MatchResultView({required this.result, required this.onRetry});

  final JobMatchResult result;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: AppRadii.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                result.estimatedRelevanceScore != null
                    ? '${result.estimatedRelevanceScore}/100'
                    : '—',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              Text(result.scoreLabel, style: theme.textTheme.labelLarge),
              const SizedBox(height: 4),
              Text(
                result.scoreMethodology,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (result.isMock) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.aiCareerMockBanner,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.tertiary,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (result.matchingSkills.isNotEmpty)
          _ChipCard(
            title: l10n.aiMatcherMatchingSkills,
            items: result.matchingSkills,
            color: const Color(0xFF0D9488),
          ),
        if (result.missingSkills.isNotEmpty)
          _ChipCard(
            title: l10n.aiMatcherMissingSkills,
            items: result.missingSkills,
            color: scheme.error,
          ),
        if (result.supportedKeywords.isNotEmpty)
          _ChipCard(
            title: l10n.aiMatcherSupportedKeywords,
            items: result.supportedKeywords,
            color: AppColors.primary,
          ),
        if (result.suggestedImprovements.isNotEmpty)
          _ExpandList(
            title: l10n.aiMatcherImprovements,
            items: result.suggestedImprovements,
          ),
        if (result.interviewPrepTopics.isNotEmpty)
          _ExpandList(
            title: l10n.aiMatcherInterviewTopics,
            items: result.interviewPrepTopics,
          ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          result.disclaimer,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton(onPressed: onRetry, child: Text(l10n.aiCareerStartOver)),
      ],
    );
  }
}

class _ChipCard extends StatelessWidget {
  const _ChipCard({
    required this.title,
    required this.items,
    required this.color,
  });

  final String title;
  final List<String> items;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: AppRadii.card,
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: items
                .map(
                  (e) => Chip(
                    label: Text(e),
                    backgroundColor: color.withValues(alpha: 0.10),
                  ),
                )
                .toList(growable: false),
          ),
        ],
      ),
    );
  }
}

class _ExpandList extends StatelessWidget {
  const _ExpandList({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ExpansionTile(
        initiallyExpanded: true,
        title: Text(title),
        childrenPadding: const EdgeInsets.all(AppSpacing.md),
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('• $item'),
              ),
            ),
        ],
      ),
    );
  }
}
