import 'package:techhub_app/core/storage/writing_draft_storage.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/writing_library.dart';
import 'package:flutter/services.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../../domain/entities/writing_generation.dart';
export 'package:techhub_app/core/storage/writing_draft_storage.dart';

class DraftOwnerGuard extends ConsumerWidget {
  const DraftOwnerGuard({super.key, required this.slot, required this.child});
  final String slot;
  final Widget child;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owner = ref.watch(writingOwnerProvider);
    return owner != null && ContentDraft.owns(owner, slot)
        ? child
        : Scaffold(appBar: AppBar());
  }
}

Future<void> openContentDraft(
  BuildContext context,
  String userId, {
  String? communicationTool,
}) async {
  final l = AppLocalizations.of(context);
  try {
    final draft = await ContentDraft.read(userId);
    if (!context.mounted) return;
    if (draft == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.writerMissing)));
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (_) => DraftOwnerGuard(
        slot: userId,
        child: Dialog.fullscreen(
          child: Scaffold(
            appBar: AppBar(title: Text(l.writerOpen)),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  ContentPreview(
                    draft: draft,
                    userId: userId,
                    communicationTool: communicationTool,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.writerError)));
    }
  }
}

class ContentPreview extends StatefulWidget {
  const ContentPreview({
    super.key,
    required this.draft,
    required this.userId,
    this.result,
    this.communicationTool,
    this.onChanged,
  });
  final String? communicationTool;
  final ValueChanged<bool>? onChanged;
  final ContentDraft draft;
  final String userId;
  final WritingResult? result;
  @override
  State<ContentPreview> createState() => _ContentPreviewState();
}

class _ContentPreviewState extends State<ContentPreview> {
  late final title = TextEditingController(text: widget.draft.title);
  late final body = TextEditingController(text: widget.draft.body);
  bool editing = false, saving = false;
  void updateDraft(String value) {
    setState(() {});
    widget.onChanged?.call(
      title.text != widget.draft.title || body.text != widget.draft.body,
    );
  }

  Future<void> copy(String value) async {
    final l = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: value.trim()));
    notify(l.copiedToClipboard);
  }

  bool get valid => title.text.trim().isNotEmpty && body.text.trim().isNotEmpty;
  @override
  void dispose() {
    title.dispose();
    body.dispose();
    super.dispose();
  }

  void notify(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> save() async {
    final l = AppLocalizations.of(context);
    setState(() => saving = true);
    try {
      final previous = await ContentDraft.read(widget.userId);
      if (!mounted) return;
      if (previous != null &&
          await showDialog<bool>(
                context: context,
                builder: (dialog) => AlertDialog(
                  title: Text(l.writerReplace),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialog, false),
                      child: Text(l.cancel),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(dialog, true),
                      child: Text(l.save),
                    ),
                  ],
                ),
              ) !=
              true) {
        return;
      }
      if (!mounted) return;
      await ContentDraft(
        title.text.trim(),
        body.text.trim(),
        alternativeSubject:
            widget.result?.alternativeSubject ??
            widget.draft.alternativeSubject,
      ).save(widget.userId);
      widget.onChanged?.call(false);
      notify(l.writerSaved);
    } catch (_) {
      notify(l.writerError);
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final result = widget.result;
    final communication = widget.communicationTool != null;
    final hasSubject =
        widget.communicationTool == 'email_writer' ||
        widget.communicationTool == 'letter_writer';
    final showTitle = !communication || hasSubject;
    return TechHubCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (result != null)
            Text(
              result.isMock
                  ? l.writingPreview
                  : '${l.writingUsed} · ${result.creditsUsed}   •   ${l.writingBalance} · ${result.remainingCredits}',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          if (editing) ...[
            if (showTitle)
              TextField(
                controller: title,
                enabled: !saving,
                maxLength: 300,
                maxLines: hasSubject ? 1 : null,
                onChanged: updateDraft,
                decoration: InputDecoration(
                  labelText: hasSubject ? l.commSubject : l.writerTitle,
                ),
              ),
            TextField(
              controller: body,
              enabled: !saving,
              maxLength: 8000,
              minLines: 6,
              maxLines: null,
              onChanged: updateDraft,
              decoration: InputDecoration(
                labelText: communication ? l.commBody : l.writerBody,
              ),
            ),
          ] else ...[
            if (showTitle) ...[
              if (hasSubject)
                Text(l.commSubject, style: theme.textTheme.labelLarge),
              SelectableText(title.text, style: theme.textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.md),
            ],
            if (communication)
              Text(l.commBody, style: theme.textTheme.labelLarge),
            SelectableText(
              body.text,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
            ),
          ],
          const Divider(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (hasSubject) ...[
                OutlinedButton(
                  onPressed: title.text.trim().isEmpty
                      ? null
                      : () => copy(title.text),
                  child: Text(l.commCopySubject),
                ),
                OutlinedButton(
                  onPressed: body.text.trim().isEmpty
                      ? null
                      : () => copy(body.text),
                  child: Text(l.commCopyBody),
                ),
              ],
              OutlinedButton.icon(
                onPressed: !valid
                    ? null
                    : () => copy(
                        showTitle
                            ? '${title.text.trim()}\n\n${body.text.trim()}'
                            : body.text,
                      ),
                icon: const Icon(Icons.copy),
                label: Text(communication ? l.summaryCopy : l.copyAction),
              ),
              OutlinedButton.icon(
                onPressed: saving || !valid
                    ? null
                    : () => setState(() => editing = !editing),
                icon: Icon(
                  editing ? Icons.visibility_outlined : Icons.edit_outlined,
                ),
                label: Text(editing ? l.writerPreview : l.writerEdit),
              ),
              FilledButton.tonalIcon(
                onPressed: saving || !valid ? null : save,
                icon: const Icon(Icons.bookmark_border),
                label: Text(l.writerSave),
              ),
            ],
          ),
          if (result?.alternativeSubject ?? widget.draft.alternativeSubject
              case final String alternative) ...[
            const SizedBox(height: AppSpacing.md),
            Text(l.commAlternative, style: theme.textTheme.titleSmall),
            SelectableText(alternative),
            TextButton.icon(
              onPressed: () => copy(alternative),
              icon: const Icon(Icons.copy),
              label: Text(l.commCopySubject),
            ),
          ],
          if (result?.alternativeTitle case final String alt) ...[
            const SizedBox(height: AppSpacing.md),
            Text(l.writerAlternate, style: theme.textTheme.titleSmall),
            SelectableText(alt),
          ],
          if (result != null && result.suggestions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(l.writingSuggestions, style: theme.textTheme.titleSmall),
            for (final s in result.suggestions) SelectableText('• $s'),
          ],
          const SizedBox(height: AppSpacing.md),
          Text(
            communication ? l.commReview : l.writerReview,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
