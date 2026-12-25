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

/// Feature A: AI Resume Analyzer (`/ai-document-lab/resume-analyzer`).
class AiResumeAnalyzerScreen extends ConsumerStatefulWidget {
  const AiResumeAnalyzerScreen({super.key});

  @override
  ConsumerState<AiResumeAnalyzerScreen> createState() =>
      _AiResumeAnalyzerScreenState();
}

class _AiResumeAnalyzerScreenState
    extends ConsumerState<AiResumeAnalyzerScreen> {
  final TextEditingController _resumeTextC = TextEditingController();
  final TextEditingController _roleC = TextEditingController();
  SelectedPdfDocument? _selectedPdf;
  String? _selectedDraftId;
  bool _isLoading = false;
  String? _error;
  ResumeAnalysisResult? _result;

  @override
  void dispose() {
    _resumeTextC.dispose();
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
      if (mounted) {
        setState(() => _error = 'Unable to select PDF file.');
      }
    }
  }

  Future<void> _runAnalysis() async {
    final l10n = AppLocalizations.of(context);
    if (!ref.read(authControllerProvider).isAuthenticated) {
      context.push(AppRoutes.login);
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
          .analyzeResume(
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
            slug: 'ai-doc-resume-analyzer',
            toolName: 'AI Resume Analyzer',
            summary: (res.sourceName) + ' — ' + (res.approximateReviewScore != null
                ? 'Approx. review score: ${res.approximateReviewScore}/100'
                : 'Completed structured resume review'),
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
        title: Text(l10n.aiAnalyzerTitle),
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
              onPressed: () =>
                  SharePlus.instance.share(ShareParams(text: result.toReportText())),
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
                  Text(l10n.aiAnalyzerProcessing),
                ],
              ),
            )
          : result != null
          ? _AnalysisResultView(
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
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.aiCareerOrSelectDraft,
                    style: theme.textTheme.labelMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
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
                  minLines: 5,
                  maxLines: 9,
                  onChanged: (_) {
                    if (_selectedPdf != null || _selectedDraftId != null) {
                      setState(() {
                        _selectedPdf = null;
                        _selectedDraftId = null;
                      });
                    }
                  },
                  decoration: InputDecoration(
                    labelText: l10n.aiCareerPasteResume,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _roleC,
                  decoration: InputDecoration(
                    labelText: l10n.aiCareerTargetRoleOptional,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                TechHubPrimaryButton(
                  label: l10n.aiAnalyzerAction,
                  onPressed: _runAnalysis,
                ),
              ],
            ),
    );
  }
}

class _AnalysisResultView extends StatelessWidget {
  const _AnalysisResultView({required this.result, required this.onRetry});

  final ResumeAnalysisResult result;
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
                result.approximateReviewScore != null
                    ? '${result.approximateReviewScore}/100'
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
        if (result.strengths.isNotEmpty)
          _BulletCard(title: l10n.aiAnalyzerStrengths, items: result.strengths),
        if (result.priorityRecommendations.isNotEmpty)
          _BulletCard(
            title: l10n.aiAnalyzerPriorities,
            items: result.priorityRecommendations,
          ),
        if (result.improvementOpportunities.isNotEmpty)
          _BulletCard(
            title: l10n.aiAnalyzerImprovements,
            items: result.improvementOpportunities,
          ),
        if (result.formattingNotes.isNotEmpty)
          _BulletCard(
            title: l10n.aiAnalyzerFormatting,
            items: result.formattingNotes,
          ),
        ...result.sections.map(
          (sec) => Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: ExpansionTile(
              title: Text(sec.title),
              subtitle: Text(sec.status.replaceAll('_', ' ').toUpperCase()),
              childrenPadding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Text(sec.feedback),
                for (final rec in sec.recommendations)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('• $rec'),
                    ),
                  ),
              ],
            ),
          ),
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

class _BulletCard extends StatelessWidget {
  const _BulletCard({required this.title, required this.items});

  final String title;
  final List<String> items;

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
          const SizedBox(height: 6),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text('• $item'),
            ),
        ],
      ),
    );
  }
}
