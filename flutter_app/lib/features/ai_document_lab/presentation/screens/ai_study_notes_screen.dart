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
import 'package:techhub_app/features/ai_document_lab/data/datasources/study_local_store.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/pdf_summary_entities.dart';
import 'package:techhub_app/features/ai_document_lab/domain/entities/study_tools_entities.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/controllers/pdf_summary_controller.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/history/presentation/controllers/history_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';

/// Feature A (Study): AI Notes Generator (`/ai-document-lab/study-notes`).
class AiStudyNotesScreen extends ConsumerStatefulWidget {
  const AiStudyNotesScreen({super.key});

  @override
  ConsumerState<AiStudyNotesScreen> createState() => _AiStudyNotesScreenState();
}

class _AiStudyNotesScreenState extends ConsumerState<AiStudyNotesScreen> {
  final _textC = TextEditingController();
  final _topicC = TextEditingController();
  StudyNoteStyle _style = StudyNoteStyle.revision;
  SelectedPdfDocument? _selectedPdf;
  bool _isLoading = false;
  String? _error;
  SavedStudyNote? _activeNote;
  List<SavedStudyNote> _savedNotes = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSaved());
  }

  @override
  void dispose() {
    _textC.dispose();
    _topicC.dispose();
    super.dispose();
  }

  String get _ownerId => ref.read(authControllerProvider).user?.id ?? 'guest';

  void _loadSaved() {
    final notes = ref.read(studyLocalStoreProvider).loadNotes(_ownerId);
    if (mounted) setState(() => _savedNotes = notes);
  }

  Future<void> _saveNote(SavedStudyNote note) async {
    final next = [note, ..._savedNotes.where((n) => n.id != note.id)];
    await ref.read(studyLocalStoreProvider).saveNotes(_ownerId, next);
    if (mounted) {
      setState(() => _savedNotes = next);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).aiStudySaved)),
      );
    }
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
        _error = null;
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Unable to pick PDF file.');
    }
  }

  Future<void> _generate() async {
    final l10n = AppLocalizations.of(context);
    if (!ref.read(authControllerProvider).isAuthenticated) {
      context.push(AppRoutes.login);
      return;
    }
    if (_selectedPdf == null &&
        _textC.text.trim().isEmpty &&
        _topicC.text.trim().isEmpty) {
      setState(() => _error = l10n.aiStudyInputRequired);
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final note = await ref
          .read(documentLabRemoteDatasourceProvider)
          .generateStudyNotes(
            noteStyle: _style,
            outputLanguageCode: Localizations.localeOf(context).languageCode,
            document: _selectedPdf,
            text: _selectedPdf == null ? _textC.text.trim() : null,
            topic: _selectedPdf == null ? _topicC.text.trim() : null,
          );
      if (!mounted) return;
      setState(() {
        _activeNote = note;
        _isLoading = false;
      });
      await ref
          .read(historyControllerProvider.notifier)
          .recordSuccess(
            slug: 'ai-doc-notes-generator',
            toolName: 'AI Notes Generator',
            summary:
                '${note.title} — Generated ${note.noteStyle} study notes',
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
    final note = _activeNote;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aiStudyNotesTitle),
        actions: [
          if (note != null) ...[
            IconButton(
              tooltip: l10n.aiResumeSave,
              icon: const Icon(Icons.bookmark_add_outlined),
              onPressed: () => _saveNote(note),
            ),
            IconButton(
              icon: const Icon(Icons.copy_all_rounded),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: note.toPlainText()));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.aiCareerCopied)),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.share_outlined),
              onPressed: () =>
                  SharePlus.instance.share(ShareParams(text: note.toPlainText())),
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
                  Text(l10n.aiStudyNotesProcessing),
                ],
              ),
            )
          : note != null
          ? ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Text(
                  note.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(note.overview),
                if (note.isMock) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.aiCareerMockBanner,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.tertiary,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                if (note.keyConcepts.isNotEmpty)
                  _NoteExpansion(title: l10n.aiStudyKeyConcepts, items: note.keyConcepts),
                if (note.definitions.isNotEmpty)
                  _NoteExpansion(title: l10n.aiStudyDefinitions, items: note.definitions),
                if (note.importantFacts.isNotEmpty)
                  _NoteExpansion(title: l10n.aiStudyImportantFacts, items: note.importantFacts),
                if (note.examples.isNotEmpty)
                  _NoteExpansion(title: l10n.aiStudyExamples, items: note.examples),
                for (final sec in note.sections)
                  Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ExpansionTile(
                      initiallyExpanded: true,
                      title: Text(sec.heading),
                      childrenPadding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(sec.content),
                        ),
                      ],
                    ),
                  ),
                if (note.revisionChecklist.isNotEmpty)
                  _NoteExpansion(
                    title: l10n.aiStudyChecklist,
                    items: note.revisionChecklist,
                  ),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton(
                  onPressed: () => setState(() => _activeNote = null),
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
                  controller: _topicC,
                  decoration: InputDecoration(
                    labelText: l10n.aiStudyTopicLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _textC,
                  minLines: 4,
                  maxLines: 8,
                  decoration: InputDecoration(
                    labelText: l10n.aiStudyPasteLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.aiStudyStyleLabel, style: theme.textTheme.labelLarge),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: StudyNoteStyle.values
                      .map(
                        (s) => ChoiceChip(
                          label: Text(s.apiValue.replaceAll('_', ' ')),
                          selected: _style == s,
                          onSelected: (_) => setState(() => _style = s),
                        ),
                      )
                      .toList(growable: false),
                ),
                const SizedBox(height: AppSpacing.lg),
                TechHubPrimaryButton(
                  label: l10n.aiStudyGenerateNotes,
                  onPressed: _generate,
                ),
                if (_savedNotes.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text(l10n.aiStudySavedNotes, style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  for (final n in _savedNotes)
                    Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        border: Border.all(color: theme.colorScheme.outlineVariant),
                      ),
                      child: ListTile(
                        title: Text(n.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(n.noteStyle.replaceAll('_', ' ')),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => setState(() => _activeNote = n),
                      ),
                    ),
                ],
              ],
            ),
    );
  }
}

class _NoteExpansion extends StatelessWidget {
  const _NoteExpansion({required this.title, required this.items});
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
              padding: const EdgeInsets.only(bottom: 4),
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
