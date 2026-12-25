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

/// Feature B (Phase 14.9): AI Meeting Summary (`/ai-document-lab/meeting-summary`).
class AiMeetingSummaryScreen extends ConsumerStatefulWidget {
  const AiMeetingSummaryScreen({super.key});

  @override
  ConsumerState<AiMeetingSummaryScreen> createState() =>
      _AiMeetingSummaryScreenState();
}

class _AiMeetingSummaryScreenState
    extends ConsumerState<AiMeetingSummaryScreen> {
  final _titleC = TextEditingController();
  final _dateC = TextEditingController();
  final _participantsC = TextEditingController();
  final _contextC = TextEditingController();
  final _transcriptC = TextEditingController();
  SelectedPdfDocument? _selectedPdf;
  bool _isLoading = false;
  String? _error;
  MeetingSummaryResult? _result;

  @override
  void dispose() {
    for (final c in [_titleC, _dateC, _participantsC, _contextC, _transcriptC]) {
      c.dispose();
    }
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

  Future<void> _summarize() async {
    final l10n = AppLocalizations.of(context);
    if (!ref.read(authControllerProvider).isAuthenticated) {
      context.push(AppRoutes.login);
      return;
    }
    if (_selectedPdf == null && _transcriptC.text.trim().isEmpty) {
      setState(() => _error = l10n.aiMeetingInputRequired);
      return;
    }
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final res = await ref
          .read(documentLabRemoteDatasourceProvider)
          .summarizeMeeting(
            meetingTitle: _titleC.text.trim(),
            meetingDate: _dateC.text.trim(),
            participants: _participantsC.text.trim(),
            contextNote: _contextC.text.trim(),
            outputLanguageCode: Localizations.localeOf(context).languageCode,
            transcriptText: _selectedPdf == null ? _transcriptC.text.trim() : null,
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
            slug: 'ai-doc-meeting-summary',
            toolName: 'AI Meeting Summary',
            summary:
                '${res.meetingTitle} — ${res.actionItems.length} action item(s)',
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
        title: Text(l10n.aiMeetingTitle),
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
                  Text(l10n.aiMeetingProcessing),
                ],
              ),
            )
          : res != null
          ? ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Text(
                  res.meetingTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (res.meetingDate != null) Text(res.meetingDate!),
                const SizedBox(height: AppSpacing.xs),
                Text(res.overview),
                if (res.isMock) ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.aiCareerMockBanner,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.tertiary,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                if (res.discussionTopics.isNotEmpty)
                  _MeetingSection(title: l10n.aiMeetingTopics, items: res.discussionTopics),
                if (res.keyDecisions.isNotEmpty)
                  _MeetingSection(title: l10n.aiMeetingDecisions, items: res.keyDecisions),
                if (res.actionItems.isNotEmpty)
                  Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ExpansionTile(
                      initiallyExpanded: true,
                      title: Text(l10n.aiMeetingActions),
                      childrenPadding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        for (final a in res.actionItems)
                          Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: scheme.surface,
                              borderRadius: BorderRadius.circular(AppRadii.sm),
                              border: Border.all(color: scheme.outlineVariant),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(a.task),
                                      Text(
                                        [
                                          if (a.owner != null) 'Owner: ${a.owner}',
                                          if (a.deadline != null) 'Due: ${a.deadline}',
                                          a.isExplicit ? 'Explicit' : 'Suggested',
                                        ].join(' • '),
                                        style: theme.textTheme.labelSmall?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.copy_rounded, size: 16),
                                  onPressed: () {
                                    Clipboard.setData(ClipboardData(text: a.toCopyText()));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(l10n.aiCareerCopied)),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                if (res.openQuestions.isNotEmpty)
                  _MeetingSection(title: l10n.aiMeetingOpenQuestions, items: res.openQuestions),
                if (res.followUpItems.isNotEmpty)
                  _MeetingSection(title: l10n.aiMeetingFollowUps, items: res.followUpItems),
                if (res.nextMeetingInfo != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text('Next Meeting: ${res.nextMeetingInfo}'),
                  ),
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
                  controller: _titleC,
                  decoration: InputDecoration(
                    labelText: l10n.aiMeetingTitleField,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _dateC,
                  decoration: InputDecoration(
                    labelText: l10n.aiMeetingDateField,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _participantsC,
                  decoration: InputDecoration(
                    labelText: l10n.aiMeetingParticipantsField,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _contextC,
                  decoration: InputDecoration(
                    labelText: l10n.aiMeetingContextField,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _transcriptC,
                  minLines: 5,
                  maxLines: 10,
                  decoration: InputDecoration(
                    labelText: l10n.aiMeetingTranscriptLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                TechHubPrimaryButton(
                  label: l10n.aiMeetingAction,
                  onPressed: _summarize,
                ),
              ],
            ),
    );
  }
}

class _MeetingSection extends StatelessWidget {
  const _MeetingSection({required this.title, required this.items});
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
