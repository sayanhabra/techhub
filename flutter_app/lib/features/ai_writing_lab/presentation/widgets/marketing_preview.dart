import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../../domain/entities/writing_generation.dart';
import 'content_preview.dart';

import 'creator_fields.dart';

const marketingTools = {
  'caption_generator',
  'hashtag_generator',
  'ad_copy',
  ...creatorTools,
};
const platforms = {
  'instagram': 'Instagram',
  'facebook': 'Facebook',
  'linkedin': 'LinkedIn',
  'youtube': 'YouTube',
  'whatsapp': 'WhatsApp Status',
};

class PlatformChips extends StatelessWidget {
  const PlatformChips({
    super.key,
    required this.value,
    required this.onChanged,
  });
  final String value;
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        AppLocalizations.of(context).marketPlatform,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      Wrap(
        spacing: AppSpacing.xs,
        children: [
          for (final platform in platforms.entries)
            ChoiceChip(
              label: Text(platform.value),
              selected: value == platform.key,
              onSelected: onChanged == null
                  ? null
                  : (_) => onChanged!(platform.key),
            ),
        ],
      ),
      const SizedBox(height: AppSpacing.sm),
    ],
  );
}

Future<void> openStructuredDraft(
  BuildContext context,
  String slot,
  String id,
) async {
  final l = AppLocalizations.of(context);
  try {
    final draft = await ContentDraft.read(slot);
    if (!context.mounted) return;
    if (draft == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.writerMissing)));
      return;
    }
    final parts = Map<String, String>.from(jsonDecode(draft.body) as Map);
    await showDialog<void>(
      context: context,
      builder: (_) => DraftOwnerGuard(
        slot: slot,
        child: Dialog.fullscreen(
          child: Scaffold(
            appBar: AppBar(title: Text(l.writerOpen)),
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [StructuredPreview(slot: slot, id: id, parts: parts)],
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

class StructuredPreview extends StatefulWidget {
  const StructuredPreview({
    super.key,
    required this.slot,
    required this.id,
    required this.parts,
    this.output,
    this.onDirty,
  });
  final String slot, id;
  final Map<String, String> parts;
  final WritingResult? output;
  final ValueChanged<bool>? onDirty;
  @override
  State<StructuredPreview> createState() => _StructuredPreviewState();
}

class _StructuredPreviewState extends State<StructuredPreview> {
  late final parts = Map<String, String>.of(widget.parts);
  bool editing = false, saving = false;
  void notify(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> copy(String text) async {
    final l = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: text.trim()));
    notify(l.copiedToClipboard);
  }

  Future<void> save() async {
    final l = AppLocalizations.of(context);
    setState(() => saving = true);
    try {
      final previous = await ContentDraft.read(widget.slot);
      if (!mounted) return;
      if (previous != null) {
        final confirm = await showDialog<bool>(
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
        );
        if (!mounted || confirm != true) return;
      }
      await ContentDraft(widget.id, jsonEncode(parts)).save(widget.slot);
      widget.onDirty?.call(false);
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
    final tags = widget.id == 'hashtag_generator';
    final valid = parts.values.every((v) => v.trim().isNotEmpty);
    final labels = {
      'title': l.summaryTitle,
      'translated_text': l.creativeTranslation,
      'alternative_phrasing': l.creativeAlternative,
      'explanation': l.creativeExplanation,
      'story_or_script': l.creativeStory,
      'opening': l.creativeOpening,
      'main_points': l.creativePoints,
      'closing': l.creativeClosing,
      'bio': l.creativeBio,
      'topic': l.marketGeneral,
      'niche': l.marketNiche,
      'audience': l.marketAudience,
      'headline': l.marketHeadline,
      'primary_copy': l.marketPrimary,
      'short_alternative': l.marketAlternative,
      'call_to_action': l.marketCta,
      'product_title': l.creatorTitle,
      'short_description': l.creatorShort,
      'detailed_description': l.creatorDetailed,
      'key_features': l.creatorKey,
      'search_keywords': l.creatorKeywords,
      'introduction_idea': l.creatorIntro,
      'heading_outline': l.creatorOutline,
      'faq_suggestions': l.creatorFaq,
      'video_description': l.creatorDescription,
      'chapters': l.creatorChapters,
      'tags': l.creatorTags,
      for (var i = 1; i <= 5; i++) 'title$i': '${l.creatorSuggestion} $i',
      for (var i = 1; i <= 3; i++) 'caption$i': '${l.marketVariation} $i',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.output case final WritingResult result)
          Text(
            result.isMock
                ? l.writingPreview
                : '${l.writingUsed} · ${result.creditsUsed}   •   ${l.writingBalance} · ${result.remainingCredits}',
            style: theme.textTheme.labelLarge,
          ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          tags
              ? l.marketNotice
              : widget.id == 'ad_copy'
              ? l.marketReview
              : switch (widget.id) {
                  'product_description' => l.creatorProductNotice,
                  'blog_outline' => l.creatorBlogNotice,
                  'youtube_metadata' => l.creatorVideoNotice,
                  'translator' => l.creativeNotice,
                  'bio_generator' => l.creativeCheck,
                  _ => l.writerReview,
                },
        ),
        if (parts['source_language'] case final String source)
          Text(
            '${l.creativeSource} · ${switch (source) {
              'bn' => 'বাংলা',
              'hi' => 'हिन्दी',
              _ => 'English',
            }}',
            style: theme.textTheme.labelLarge,
          ),
        for (final item in parts.entries.where(
          (item) => item.key != 'source_language',
        ))
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: TechHubCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          labels[item.key] ?? item.key,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: '${l.copyAction} · ${labels[item.key]}',
                        onPressed: item.value.trim().isEmpty
                            ? null
                            : () => copy(item.value),
                        icon: const Icon(Icons.copy_outlined),
                      ),
                    ],
                  ),
                  if (editing)
                    TextFormField(
                      key: ValueKey(item.key),
                      initialValue: item.value,
                      maxLines: null,
                      maxLength: creativeTools.contains(widget.id)
                          ? 6500
                          : 2500,
                      enabled: !saving,
                      onChanged: (value) {
                        setState(() => parts[item.key] = value);
                        widget.onDirty?.call(true);
                      },
                    )
                  else
                    SelectableText(
                      item.value,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                    ),
                ],
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            OutlinedButton.icon(
              onPressed: valid
                  ? () => copy(
                      creatorTools.contains(widget.id) ||
                              widget.id == 'translator'
                          ? parts.entries
                                .where((e) => e.key != 'source_language')
                                .map((e) => '${labels[e.key]}\n${e.value}')
                                .join('\n\n')
                          : parts.values.join(tags ? ' ' : '\n\n'),
                    )
                  : null,
              icon: const Icon(Icons.copy_all),
              label: Text(tags ? l.marketTags : l.summaryCopy),
            ),
            OutlinedButton.icon(
              onPressed: saving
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
      ],
    );
  }
}
