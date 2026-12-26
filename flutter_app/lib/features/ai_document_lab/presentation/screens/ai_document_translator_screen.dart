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
import 'package:techhub_app/features/ai_document_lab/domain/entities/pdf_summary_entities.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/translator_meeting_entities.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/controllers/pdf_summary_controller.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Feature A (Phase 14.9): AI Document Translator (`/ai-document-lab/translator`).
class AiDocumentTranslatorScreen extends ConsumerStatefulWidget {
  const AiDocumentTranslatorScreen({super.key});

  @override
  ConsumerState<AiDocumentTranslatorScreen> createState() =>
      _AiDocumentTranslatorScreenState();
}

class _AiDocumentTranslatorScreenState
    extends ConsumerState<AiDocumentTranslatorScreen> {
  final _textC = TextEditingController();
  final _customC = TextEditingController();
  String _sourceLang = 'auto';
  String _targetLang = 'en';
  TranslationFormality _formality = TranslationFormality.neutral;
  bool _preserveTerms = true;
  bool _preserveStructure = true;
  SelectedPdfDocument? _selectedPdf;
  bool _isLoading = false;
  String? _error;
  DocumentTranslateResult? _result;

  @override
  void dispose() {
    _textC.dispose();
    _customC.dispose();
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

  void _swapLanguages() {
    if (_sourceLang == 'auto') return;
    setState(() {
      final tmp = _sourceLang;
      _sourceLang = _targetLang;
      _targetLang = tmp;
    });
  }

  Future<void> _translate() async {
    final l10n = AppLocalizations.of(context);
    if (!ref.read(authControllerProvider).isAuthenticated) {
      context.push(AppRoutes.login);
      return;
    }
    if (_selectedPdf == null && _textC.text.trim().isEmpty) {
      setState(() => _error = l10n.aiTranslateInputRequired);
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final res = await ref
          .read(documentLabRemoteDatasourceProvider)
          .translateDocument(
            sourceLanguage: _sourceLang,
            targetLanguage: _targetLang,
            formality: _formality,
            preserveTerms: _preserveTerms,
            preserveStructure: _preserveStructure,
            customInstruction: _customC.text.trim(),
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
            slug: 'ai-doc-translator',
            toolName: 'AI Document Translator',
            summary:
                '${res.sourceName} — ${res.detectedSourceLanguage} → ${res.targetLanguage}',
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
        title: Text(l10n.aiTranslateTitle),
        actions: [
          if (res != null) ...[
            IconButton(
              icon: const Icon(Icons.copy_all_rounded),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: res.translatedText));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.aiCareerCopied)),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.share_outlined),
              onPressed: () =>
                  SharePlus.instance.share(ShareParams(text: res.translatedText)),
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
                  Text(l10n.aiTranslateProcessing),
                ],
              ),
            )
          : res != null
          ? ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                if (res.domainReviewWarning != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: scheme.errorContainer,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Text(
                      res.domainReviewWarning!,
                      style: TextStyle(color: scheme.onErrorContainer),
                    ),
                  ),
                Text(
                  '${res.detectedSourceLanguage} → ${res.targetLanguage.toUpperCase()}',
                  style: theme.textTheme.labelLarge,
                ),
                if (res.isMock) ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.aiCareerMockBanner,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.tertiary,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: AppRadii.card,
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: SelectableText(res.translatedText),
                ),
                if (res.sections.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  for (final sec in res.sections)
                    Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: ExpansionTile(
                        title: Text(sec.heading.isEmpty ? 'Section' : sec.heading),
                        childrenPadding: const EdgeInsets.all(AppSpacing.md),
                        children: [
                          if (sec.originalExcerpt.isNotEmpty)
                            Text(
                              sec.originalExcerpt,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: SelectableText(sec.translatedText),
                          ),
                        ],
                      ),
                    ),
                ],
                if (res.importantTerminology.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: res.importantTerminology
                        .map((t) => Chip(label: Text(t)))
                        .toList(growable: false),
                  ),
                ],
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
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _sourceLang,
                        decoration: InputDecoration(
                          labelText: l10n.aiTranslateSourceLang,
                          border: const OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'auto', child: Text('Auto')),
                          DropdownMenuItem(value: 'en', child: Text('English')),
                          DropdownMenuItem(value: 'bn', child: Text('বাংলা')),
                          DropdownMenuItem(value: 'hi', child: Text('हिन्दी')),
                        ],
                        onChanged: (v) =>
                            setState(() => _sourceLang = v ?? 'auto'),
                      ),
                    ),
                    IconButton(
                      onPressed: _sourceLang == 'auto' ? null : _swapLanguages,
                      icon: const Icon(Icons.swap_horiz_rounded),
                    ),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _targetLang,
                        decoration: InputDecoration(
                          labelText: l10n.aiTranslateTargetLang,
                          border: const OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'en', child: Text('English')),
                          DropdownMenuItem(value: 'bn', child: Text('বাংলা')),
                          DropdownMenuItem(value: 'hi', child: Text('हिन्दी')),
                        ],
                        onChanged: (v) => setState(() => _targetLang = v ?? 'en'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _textC,
                  minLines: 4,
                  maxLines: 9,
                  decoration: InputDecoration(
                    labelText: l10n.aiTranslateTextLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.aiTranslateFormality, style: theme.textTheme.labelLarge),
                Wrap(
                  spacing: 6,
                  children: TranslationFormality.values
                      .map(
                        (f) => ChoiceChip(
                          label: Text(f.apiValue),
                          selected: _formality == f,
                          onSelected: (_) => setState(() => _formality = f),
                        ),
                      )
                      .toList(growable: false),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.aiTranslatePreserveTerms),
                  value: _preserveTerms,
                  onChanged: (v) => setState(() => _preserveTerms = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.aiTranslatePreserveStructure),
                  value: _preserveStructure,
                  onChanged: (v) => setState(() => _preserveStructure = v),
                ),
                TextField(
                  controller: _customC,
                  decoration: InputDecoration(
                    labelText: l10n.aiKeyPtsCustomLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                TechHubPrimaryButton(
                  label: l10n.aiTranslateAction,
                  onPressed: _translate,
                ),
              ],
            ),
    );
  }
}
