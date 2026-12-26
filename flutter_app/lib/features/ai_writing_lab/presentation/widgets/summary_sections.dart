import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../../domain/entities/writing_generation.dart';
import 'content_preview.dart';

class DraftEntry extends StatelessWidget {
  const DraftEntry({
    super.key,
    required this.slot,
    required this.title,
    required this.body,
  });
  final String slot, title, body;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return OutlinedButton.icon(
      icon: const Icon(Icons.bookmark_add_outlined),
      label: Text(l.writerSave),
      onPressed: body.trim().isEmpty
          ? null
          : () => showDialog<void>(
              context: context,
              builder: (_) => DraftOwnerGuard(
                slot: slot,
                child: Dialog.fullscreen(
                  child: Scaffold(
                    appBar: AppBar(title: Text(l.writerSave)),
                    body: SafeArea(
                      child: ListView(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        children: [
                          ContentPreview(
                            draft: ContentDraft(title, body),
                            userId: slot,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class SummarySections extends StatelessWidget {
  const SummarySections({super.key, required this.output, required this.slot});
  final WritingResult output;
  final String slot;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    String bullets(List<String> values) => values.map((v) => '• $v').join('\n');
    final sections = [
      (l.summaryTitle, output.title!),
      (l.summaryBody, output.result),
      if (output.keyPoints.isNotEmpty)
        (l.summaryPoints, bullets(output.keyPoints)),
      if (output.suggestedActions.isNotEmpty)
        (l.summaryActions, bullets(output.suggestedActions)),
    ];
    final body = sections.skip(1).map((s) => '${s.$1}\n${s.$2}').join('\n\n');
    Future<void> copy(String text) async {
      await Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l.copiedToClipboard)));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          output.isMock
              ? l.writingPreview
              : '${l.writingUsed} · ${output.creditsUsed}   •   ${l.writingBalance} · ${output.remainingCredits}',
          style: theme.textTheme.labelLarge,
        ),
        for (final section in sections)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: TechHubCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          section.$1,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: '${l.copyAction} · ${section.$1}',
                        onPressed: () => copy(section.$2),
                        icon: const Icon(Icons.copy_outlined),
                      ),
                    ],
                  ),
                  SelectableText(
                    section.$2,
                    style: section == sections.first
                        ? theme.textTheme.titleLarge
                        : theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        Text(l.summaryCheck),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            FilledButton.tonalIcon(
              icon: const Icon(Icons.copy_all),
              onPressed: () => copy('${output.title}\n\n$body'),
              label: Text(l.summaryCopy),
            ),
            DraftEntry(slot: slot, title: output.title!, body: body),
          ],
        ),
      ],
    );
  }
}
