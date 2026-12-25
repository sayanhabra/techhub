import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/network/api_exceptions.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/career_tools_entities.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/controllers/resume_builder_controller.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Feature C: AI Cover Letter Generator (`/ai-document-lab/cover-letter`).
class AiCoverLetterScreen extends ConsumerStatefulWidget {
  const AiCoverLetterScreen({super.key});

  @override
  ConsumerState<AiCoverLetterScreen> createState() =>
      _AiCoverLetterScreenState();
}

class _AiCoverLetterScreenState extends ConsumerState<AiCoverLetterScreen> {
  final _nameC = TextEditingController();
  final _roleC = TextEditingController();
  final _companyC = TextEditingController();
  final _jdC = TextEditingController();
  final _skillsC = TextEditingController();
  final _expC = TextEditingController();
  final _outputC = TextEditingController();

  CoverLetterTone _tone = CoverLetterTone.professional;
  CoverLetterLength _length = CoverLetterLength.standard;
  String? _selectedDraftId;
  bool _isLoading = false;
  String? _error;
  CoverLetterResult? _result;

  @override
  void dispose() {
    for (final c in [_nameC, _roleC, _companyC, _jdC, _skillsC, _expC, _outputC]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _generate() async {
    final l10n = AppLocalizations.of(context);
    if (!ref.read(authControllerProvider).isAuthenticated) {
      context.push(AppRoutes.login);
      return;
    }
    if (_nameC.text.trim().isEmpty ||
        _roleC.text.trim().isEmpty ||
        _companyC.text.trim().isEmpty ||
        _jdC.text.trim().isEmpty) {
      setState(() => _error = l10n.aiCoverFieldsRequired);
      return;
    }

    var resumeContext = '';
    if (_selectedDraftId != null) {
      final draft = ref
          .read(resumeBuilderControllerProvider)
          .drafts
          .where((d) => d.id == _selectedDraftId)
          .firstOrNull;
      if (draft != null) resumeContext = resumeDraftToPlainText(draft);
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final res = await ref
          .read(documentLabRemoteDatasourceProvider)
          .generateCoverLetter(
            fullName: _nameC.text.trim(),
            targetJobTitle: _roleC.text.trim(),
            companyName: _companyC.text.trim(),
            jobDescription: _jdC.text.trim(),
            relevantSkills: _skillsC.text.trim(),
            experience: _expC.text.trim(),
            resumeContext: resumeContext,
            tone: _tone,
            length: _length,
            outputLanguageCode: Localizations.localeOf(context).languageCode,
          );
      if (!mounted) return;
      _outputC.text = res.letterText;
      setState(() {
        _result = res;
        _isLoading = false;
      });
      await ref
          .read(historyControllerProvider.notifier)
          .recordSuccess(
            slug: 'ai-doc-cover-letter',
            toolName: 'AI Cover Letter Generator',
            summary: ('${_roleC.text.trim()} @ ${_companyC.text.trim()}') + ' — ' + ('Generated ${_tone.apiValue} cover letter'),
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

  Future<void> _exportPdf() async {
    final text = _outputC.text.trim();
    if (text.isEmpty) return;
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(48),
        build: (_) => [
          if (_result?.subjectLine.isNotEmpty ?? false)
            pw.Text(
              _result!.subjectLine,
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
          pw.SizedBox(height: 16),
          pw.Text(text, style: const pw.TextStyle(fontSize: 11, lineSpacing: 3)),
        ],
      ),
    );
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/cover_letter_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
    await file.writeAsBytes(await doc.save(), flush: true);
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], text: _result?.subjectLine ?? ''),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final drafts = ref.watch(
      resumeBuilderControllerProvider.select((s) => s.drafts),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aiCoverTitle),
        actions: [
          if (_result != null) ...[
            IconButton(
              icon: const Icon(Icons.copy_rounded),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _outputC.text));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.aiCareerCopied)),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.picture_as_pdf_outlined),
              onPressed: _exportPdf,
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
                  Text(l10n.aiCoverProcessing),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                if (_error != null) ...[
                  Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                  const SizedBox(height: AppSpacing.sm),
                ],
                if (_result != null) ...[
                  Text(
                    _result!.subjectLine,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    controller: _outputC,
                    minLines: 10,
                    maxLines: 20,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _result!.disclaimer,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _generate,
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text(l10n.aiCoverRegenerate),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _exportPdf,
                          icon: const Icon(Icons.share_outlined),
                          label: Text(l10n.aiCoverExportPdf),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                ],
                TextField(
                  controller: _nameC,
                  decoration: InputDecoration(
                    labelText: l10n.aiResumeFullName,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _roleC,
                  decoration: InputDecoration(
                    labelText: l10n.aiCoverJobTitle,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _companyC,
                  decoration: InputDecoration(
                    labelText: l10n.aiCoverCompany,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _jdC,
                  minLines: 4,
                  maxLines: 7,
                  decoration: InputDecoration(
                    labelText: l10n.aiMatcherJobDescription,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _skillsC,
                  decoration: InputDecoration(
                    labelText: l10n.aiResumeSectionSkills,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _expC,
                  minLines: 3,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: l10n.aiResumeSectionExperience,
                    border: const OutlineInputBorder(),
                  ),
                ),
                if (drafts.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(l10n.aiCareerOrSelectDraft, style: theme.textTheme.labelMedium),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    children: drafts
                        .map(
                          (d) => ChoiceChip(
                            label: Text(d.title),
                            selected: _selectedDraftId == d.id,
                            onSelected: (sel) =>
                                setState(() => _selectedDraftId = sel ? d.id : null),
                          ),
                        )
                        .toList(growable: false),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Text(l10n.aiCoverToneLabel, style: theme.textTheme.labelLarge),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  children: CoverLetterTone.values
                      .map(
                        (t) => ChoiceChip(
                          label: Text(t.apiValue.replaceAll('_', ' ')),
                          selected: _tone == t,
                          onSelected: (_) => setState(() => _tone = t),
                        ),
                      )
                      .toList(growable: false),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.aiCoverLengthLabel, style: theme.textTheme.labelLarge),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  children: CoverLetterLength.values
                      .map(
                        (len) => ChoiceChip(
                          label: Text(len.apiValue),
                          selected: _length == len,
                          onSelected: (_) => setState(() => _length = len),
                        ),
                      )
                      .toList(growable: false),
                ),
                const SizedBox(height: AppSpacing.lg),
                TechHubPrimaryButton(
                  label: l10n.aiCoverGenerateAction,
                  onPressed: _generate,
                ),
              ],
            ),
    );
  }
}
