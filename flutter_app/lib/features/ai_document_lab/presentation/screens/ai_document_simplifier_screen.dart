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

/// Feature B (Phase 14.8): AI Document Simplifier (`/ai-document-lab/simplifier`).
class AiDocumentSimplifierScreen extends ConsumerStatefulWidget {
  const AiDocumentSimplifierScreen({super.key});

  @override
  ConsumerState<AiDocumentSimplifierScreen> createState() =>
      _AiDocumentSimplifierScreenState();
}

class _AiDocumentSimplifierScreenState
    extends ConsumerState<AiDocumentSimplifierScreen> {
  final _textC = TextEditingController();
  SimplificationLevel _level = SimplificationLevel.simpleLanguage;
  SelectedPdfDocument? _selectedPdf;
  bool _isLoading = false;
  String? _error;
  DocumentSimplifyResult? _result;

  @override
  void dispose() {
    _textC.dispose();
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

  Future<void> _simplify() async {
    final l10n = AppLocalizations.of(context);
    if (!ref.read(authControllerProvider).isAuthenticated) {
      context.push(AppRoutes.login);
      return;
    }
    if (_selectedPdf == null && _textC.text.trim().isEmpty) {
      setState(() => _error = l10n.aiSimplifyInputRequired);
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final res = await ref
          .read(documentLabRemoteDatasourceProvider)
          .simplifyDocument(
            simplificationLevel: _level,
            outputLanguageCode: Localizations.localeOf(context).languageCode,
            text: _selectedPdf == null ? _textC.text.trim() : null,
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
            slug: 'ai-doc-simplifier',
            toolName: 'AI Document Simplifier',
            summary: '${res.title} — Simplified (${_level.apiValue})',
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
    final scheme = theme.colorScheme;
    final res = _result;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aiSimplifyTitle),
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
                  Text(l10n.aiSimplifyProcessing),
                ],
              ),
            )
          : res != null
          ? ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                if (res.domainLimitationNote != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: scheme.errorContainer,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Text(
                      res.domainLimitationNote!,
                      style: TextStyle(color: scheme.onErrorContainer),
                    ),
                  ),
                Text(
                  res.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                SelectableText(res.simplifiedSummary),
                if (res.isMock) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.aiCareerMockBanner,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.tertiary,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                for (final sec in res.sections)
                  Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ExpansionTile(
                      initiallyExpanded: true,
                      title: Text(sec.heading),
                      childrenPadding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        if (sec.originalExcerpt.isNotEmpty) ...[
                          Text(
                            'Original: ${sec.originalExcerpt}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          const SizedBox(height: 6),
                        ],
                        Align(
                          alignment: Alignment.centerLeft,
                          child: SelectableText(sec.simplifiedText),
                        ),
                      ],
                    ),
                  ),
                if (res.preservedWarnings.isNotEmpty)
                  Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ExpansionTile(
                      initiallyExpanded: true,
                      title: Text(l10n.aiSimplifyWarnings),
                      childrenPadding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        for (final w in res.preservedWarnings)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text('• $w'),
                            ),
                          ),
                      ],
                    ),
                  ),
                if (res.glossary.isNotEmpty)
                  Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ExpansionTile(
                      title: Text(l10n.aiSimplifyGlossary),
                      childrenPadding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        for (final g in res.glossary)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text('${g.term}: ${g.explanation}'),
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
                    color: scheme.onSurfaceVariant,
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
                  Text(_error!, style: TextStyle(color: scheme.error)),
                  const SizedBox(height: AppSpacing.sm),
                ],
                OutlinedButton.icon(
                  onPressed: _pickPdf,
                  icon: const Icon(Icons.upload_file_rounded),
                  label: Text(_selectedPdf?.fileName ?? l10n.aiCareerUploadPdf),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _textC,
                  minLines: 5,
                  maxLines: 10,
                  decoration: InputDecoration(
                    labelText: l10n.aiSimplifyPasteLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.aiSimplifyLevelLabel, style: theme.textTheme.labelLarge),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: SimplificationLevel.values
                      .map(
                        (lvl) => ChoiceChip(
                          label: Text(lvl.apiValue.replaceAll('_', ' ')),
                          selected: _level == lvl,
                          onSelected: (_) => setState(() => _level = lvl),
                        ),
                      )
                      .toList(growable: false),
                ),
                const SizedBox(height: AppSpacing.lg),
                TechHubPrimaryButton(
                  label: l10n.aiSimplifyAction,
                  onPressed: _simplify,
                ),
              ],
            ),
    );
  }
}
