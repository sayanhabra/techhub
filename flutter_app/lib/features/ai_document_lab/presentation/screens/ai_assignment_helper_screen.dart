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
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/assignment_simplifier_entities.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/pdf_summary_entities.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/controllers/pdf_summary_controller.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Feature A (Phase 14.8): AI Assignment Helper (`/ai-document-lab/assignment-helper`).
class AiAssignmentHelperScreen extends ConsumerStatefulWidget {
  const AiAssignmentHelperScreen({super.key});

  @override
  ConsumerState<AiAssignmentHelperScreen> createState() =>
      _AiAssignmentHelperScreenState();
}

class _AiAssignmentHelperScreenState
    extends ConsumerState<AiAssignmentHelperScreen> {
  final _subjectC = TextEditingController();
  final _questionC = TextEditingController();
  final _draftC = TextEditingController();
  AssignmentMode _mode = AssignmentMode.explainQuestion;
  EducationLevel _level = EducationLevel.undergraduate;
  SelectedPdfDocument? _selectedPdf;
  bool _isLoading = false;
  String? _error;
  AssignmentHelpResult? _result;

  @override
  void dispose() {
    _subjectC.dispose();
    _questionC.dispose();
    _draftC.dispose();
    super.dispose();
  }

  Future<void> _pickPdf() async {
    try {
      final picked = await ref
          .read(documentLabPdfFileServiceProvider)
          .pickPdfFiles(allowMultiple: false);
      if (picked.isEmpty || !mounted) return;
      setState(() {
        _selectedPdf = SelectedPdfDocument(
          filePath: picked.first.path,
          fileName: picked.first.name,
          fileSizeBytes: picked.first.sizeBytes ?? 0,
        );
        _error = null;
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Unable to pick PDF file.');
    }
  }

  Future<void> _run() async {
    final l10n = AppLocalizations.of(context);
    if (!ref.read(authControllerProvider).isAuthenticated) {
      context.push(AppRoutes.login);
      return;
    }
    if (_selectedPdf == null && _questionC.text.trim().isEmpty) {
      setState(() => _error = l10n.aiAssignInputRequired);
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final res = await ref
          .read(documentLabRemoteDatasourceProvider)
          .requestAssignmentHelp(
            mode: _mode,
            educationLevel: _level,
            outputLanguageCode: Localizations.localeOf(context).languageCode,
            subject: _subjectC.text.trim(),
            questionText: _selectedPdf == null ? _questionC.text.trim() : null,
            userDraft: _draftC.text.trim(),
            document: _selectedPdf,
          );
      if (!mounted) return;
      setState(() {
        _result = res;
        _isLoading = false;
      });
      await ref
          .read(historyControllerProvider.notifier)
          .recordSuccess(
            slug: 'ai-doc-assignment-helper',
            toolName: 'AI Assignment Helper',
            summary: (res.title) + ' — ' + ('Mode: ${_mode.apiValue}'),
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
    final res = _result;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aiAssignTitle),
        actions: [
          if (res != null) ...[
            IconButton(
              icon: const Icon(Icons.copy_all_rounded),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: res.toPlainText()));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.aiCareerCopied)),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.share_outlined),
              onPressed: () =>
                  SharePlus.instance.share(ShareParams(text: res.toPlainText())),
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
                  Text(l10n.aiAssignProcessing),
                ],
              ),
            )
          : res != null
          ? ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                if (res.draftLabel != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.tertiaryContainer,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Text(res.draftLabel!),
                  ),
                Text(
                  res.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(res.summary),
                if (res.isMock) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.aiCareerMockBanner,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.tertiary,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                for (final s in res.sections)
                  Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ExpansionTile(
                      initiallyExpanded: true,
                      title: Text(s.heading),
                      childrenPadding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: SelectableText(s.content),
                        ),
                      ],
                    ),
                  ),
                if (res.hints.isNotEmpty)
                  Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ExpansionTile(
                      initiallyExpanded: true,
                      title: Text(l10n.aiAssignHints),
                      childrenPadding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        for (final h in res.hints)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text('• $h'),
                            ),
                          ),
                      ],
                    ),
                  ),
                if (res.nextSteps.isNotEmpty)
                  Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ExpansionTile(
                      initiallyExpanded: true,
                      title: Text(l10n.aiAssignNextSteps),
                      childrenPadding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        for (final n in res.nextSteps)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text('• $n'),
                            ),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  res.disclaimer,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton(
                  onPressed: () => setState(() => _result = null),
                  child: Text(l10n.aiCareerStartOver),
                ),
              ],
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
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _subjectC,
                  decoration: InputDecoration(
                    labelText: l10n.aiAssignSubjectOptional,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _questionC,
                  minLines: 4,
                  maxLines: 8,
                  decoration: InputDecoration(
                    labelText: l10n.aiAssignQuestionLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.aiAssignLevelLabel, style: theme.textTheme.labelLarge),
                Wrap(
                  spacing: 6,
                  children: EducationLevel.values
                      .map(
                        (lvl) => ChoiceChip(
                          label: Text(lvl.apiValue.replaceAll('_', ' ')),
                          selected: _level == lvl,
                          onSelected: (_) => setState(() => _level = lvl),
                        ),
                      )
                      .toList(growable: false),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.aiAssignModeLabel, style: theme.textTheme.labelLarge),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: AssignmentMode.values
                      .map(
                        (m) => ChoiceChip(
                          label: Text(m.apiValue.replaceAll('_', ' ')),
                          selected: _mode == m,
                          onSelected: (_) => setState(() => _mode = m),
                        ),
                      )
                      .toList(growable: false),
                ),
                if (_mode == AssignmentMode.reviewDraft) ...[
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _draftC,
                    minLines: 4,
                    maxLines: 8,
                    decoration: InputDecoration(
                      labelText: l10n.aiAssignDraftLabel,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                TechHubPrimaryButton(
                  label: l10n.aiAssignAction,
                  onPressed: _run,
                ),
              ],
            ),
    );
  }
}
