import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:techhub_app/core/storage/app_database.dart';
import '../../data/writing_library.dart';
import 'save_input_draft.dart';
import 'saved_generation_actions.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart'
    show documentLabCreditBalanceProvider;
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../../domain/entities/writing_generation.dart';
import '../../domain/entities/writing_tool.dart';
import '../providers/writing_generation_controller.dart';
import 'summary_sections.dart';
import 'content_preview.dart';

const improvementIds = {
  'text_summarizer',
  'grammar_corrector',
  'text_rewriter',
  'tone_changer',
  'text_resizer',
};
const _limit = 4000;

class ImprovementWorkspace extends ConsumerStatefulWidget {
  const ImprovementWorkspace({
    super.key,
    required this.tool,
    this.initialText = '',
    this.saved,
  });
  final WritingRecord? saved;
  final String initialText;
  final WritingTool tool;
  @override
  ConsumerState<ImprovementWorkspace> createState() => _ImprovementState();
}

class _ImprovementState extends ConsumerState<ImprovementWorkspace> {
  late final original = TextEditingController(text: widget.initialText);
  bool get summary => widget.tool.id == 'text_summarizer';
  bool get resize => widget.tool.id == 'text_resizer';
  String length = 'medium', targetTone = 'neutral', source = 'paragraph';
  (String, String, String)? resultOptions;
  final edited = TextEditingController();
  final comparisonKey = GlobalKey();
  final scroll = ScrollController();
  String? language, mode;
  String before = '';
  String? resultLanguage, resultMode;
  WritingRequest? pending;
  WritingResult? result;
  bool editing = false;
  bool showError = false;
  @override
  void initState() {
    super.initState();
    final record = widget.saved;
    if (record == null) return;
    original.text = record.inputText;
    language = record.language;
    length = record.lengthSetting;
    final opts = record.options;
    mode = widget.tool.id == 'tone_changer'
        ? record.tone
        : opts['mode'] ?? opts['format'];
    if (resize) {
      source =
          opts['source_type'] ?? (mode == 'expand' ? 'paragraph' : 'article');
      targetTone = record.tone;
    }
  }

  WritingRequest buildRequest(String lang, String selected) {
    final tone = widget.tool.id == 'tone_changer';
    return WritingRequest(
      toolId: widget.tool.id,
      inputText: original.text.trim(),
      language: lang,
      tone: tone
          ? selected
          : resize
          ? targetTone
          : 'neutral',
      length: length,
      options: tone
          ? const {}
          : summary
          ? {'format': selected}
          : {'mode': selected, if (resize) 'source_type': source},
    );
  }

  @override
  void dispose() {
    original.dispose();
    edited.dispose();
    scroll.dispose();
    super.dispose();
  }

  void change(VoidCallback update) {
    setState(() {
      update();
      pending = null;
      showError = false;
    });
  }

  Future<void> generate(String lang, String selected) async {
    final l = AppLocalizations.of(context);
    if (result != null && edited.text != result!.result) {
      final discard = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(l.improveDiscard),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(l.writerRetry),
            ),
          ],
        ),
      );
      if (discard != true || !mounted) return;
    }
    final request = pending ??= buildRequest(lang, selected);
    FocusScope.of(context).unfocus();
    setState(() => showError = true);
    await ref
        .read(writingGenerationProvider.notifier)
        .generate(request, widget.tool.estimatedCredits ?? 0);
    if (!mounted || pending != request) return;
    final response = ref.read(writingGenerationProvider).value;
    if (response == null) return;
    setState(() {
      before = original.text;
      resultLanguage = lang;
      resultMode = selected;
      resultOptions = (length, targetTone, source);
      result = response;
      edited.text = response.result;
      editing = false;
      pending = null;
      showError = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = comparisonKey.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 250),
        );
      }
    });
  }

  void replace() {
    final l = AppLocalizations.of(context);
    final previous = original.text;
    final replacement = edited.text;
    change(() {
      original.text = edited.text;
      result = null;
      editing = false;
    });
    scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l.improveReplaced),
          action: SnackBarAction(
            label: l.improveUndo,
            onPressed: () {
              if (mounted &&
                  original.text == replacement &&
                  !ref.read(writingGenerationProvider).isLoading) {
                change(() => original.text = previous);
              }
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final tool = widget.tool;
    final owner = ref.watch(authControllerProvider.select((s) => s.user?.id));
    final slot = '${tool.id}_$owner';
    final state = ref.watch(writingGenerationProvider);
    final busy = state.isLoading;
    final signedIn = ref.watch(
      authControllerProvider.select((s) => s.isAuthenticated),
    );
    final balance = ref
        .watch(documentLabCreditBalanceProvider)
        .value
        ?.totalAvailable;
    final lang = language ?? Localizations.localeOf(context).languageCode;
    final (label, choices) = switch (tool.id) {
      'text_summarizer' => (
        l.summaryFormat,
        {
          'short': l.summaryShort,
          'detailed': l.summaryDetailed,
          'bullets': l.summaryBullets,
          'takeaways': l.summaryTakeaways,
          'executive': l.summaryExecutive,
          'student': l.summaryStudent,
        },
      ),
      'grammar_corrector' => (
        l.improvePreference,
        {
          'standard': l.improveStandard,
          'minimal': l.improveMinimal,
          'thorough': l.improveThorough,
        },
      ),
      'text_rewriter' => (
        l.improveStyle,
        {
          'standard': l.improveStandard,
          'simple': l.improveSimple,
          'professional': l.writingProfessional,
          'creative': l.improveCreative,
          'academic': l.improveAcademic,
          'shorter': l.improveShorter,
          'more_detailed': l.improveDetailed,
        },
      ),
      'tone_changer' => (
        l.writingTone,
        {
          'professional': l.writingProfessional,
          'friendly': l.writingFriendly,
          'formal': l.writingFormal,
          'casual': l.improveCasual,
          'persuasive': l.improvePersuasive,
          'empathetic': l.improveEmpathetic,
          'confident': l.improveConfident,
        },
      ),
      _ => (
        l.writingLength,
        {'expand': l.improveExpand, 'shorten': l.improveShorten},
      ),
    };
    final selected = mode ?? choices.keys.first;
    final current =
        result != null &&
        original.text == before &&
        lang == resultLanguage &&
        selected == resultMode &&
        resultOptions == (length, targetTone, source);
    final expanding = selected == 'expand' || selected == 'more_detailed';
    final input = original.text.trim();
    final count = input.runes.length;
    final limit = summary ? 7000 : _limit;
    // Match the gateway's serialized input byte cap for multilingual text.
    final tooLong =
        count > limit ||
        (expanding && count == limit) ||
        utf8.encode('{"input_text": ${jsonEncode(input)}}').length > 16000;
    final canGenerate =
        signedIn &&
        !busy &&
        count > 0 &&
        !tooLong &&
        !(showError && state.error == WritingFailure.duplicate);
    Widget dropdown(
      String name,
      String value,
      Map<String, String> items,
      ValueChanged<String> update,
    ) => DropdownButtonFormField<String>(
      key: ValueKey((name, items.keys.join(','))),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: name),
      items: [
        for (final item in items.entries)
          DropdownMenuItem(value: item.key, child: Text(item.value)),
      ],
      onChanged: busy ? null : (v) => change(() => update(v!)),
    );
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(tool.title),
          actions: [
            SaveInputDraft(
              buildRequest: () => buildRequest(lang, selected),
              enabled: !busy && input.isNotEmpty,
              draftId: widget.saved?.isDraft == true ? widget.saved!.id : null,
            ),
            if ((summary || resize) && owner != null)
              IconButton(
                tooltip: l.writerOpen,
                icon: const Icon(Icons.folder_open_outlined),
                onPressed: busy ? null : () => openContentDraft(context, slot),
              ),
          ],
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: SingleChildScrollView(
                controller: scroll,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: LinearGradient(
                          colors: [
                            colors.primaryContainer,
                            colors.tertiaryContainer,
                          ],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            tool.icon,
                            size: 32,
                            color: colors.onPrimaryContainer,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            tool.description,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            !signedIn
                                ? l.writingLogin
                                : balance == null
                                ? l.writingOffline
                                : '${l.writingBalance} · $balance',
                            style: TextStyle(color: colors.onPrimaryContainer),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (summary)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Text(l.summaryPrivacy),
                      ),
                    OriginalTextInput(
                      limit: limit,
                      controller: original,
                      enabled: !busy,
                      onChanged: () => change(() {}),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _ResponsivePair(
                      first: dropdown(l.language, lang, {
                        'en': 'English',
                        'bn': 'বাংলা',
                        'hi': 'हिन्दी',
                      }, (v) => language = v),
                      second: dropdown(label, selected, choices, (v) {
                        mode = v;
                        if (resize) {
                          source = v == 'expand' ? 'paragraph' : 'article';
                        }
                      }),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (resize) ...[
                      _ResponsivePair(
                        first: dropdown(
                          l.summarySource,
                          source,
                          expanding
                              ? {
                                  'sentence': l.summarySentence,
                                  'paragraph': l.writerParagraph,
                                  'notes': l.summaryNotes,
                                  'outline': l.summaryOutline,
                                }
                              : {
                                  'article': l.writerArticle,
                                  'message': l.summaryMessage,
                                  'caption': l.summaryCaption,
                                  'long_paragraph': l.summaryParagraph,
                                },
                          (v) => source = v,
                        ),
                        second: dropdown(l.writingTone, targetTone, {
                          'neutral': l.writingNeutral,
                          'professional': l.writingProfessional,
                          'friendly': l.writingFriendly,
                          'formal': l.writingFormal,
                          'casual': l.improveCasual,
                          'persuasive': l.improvePersuasive,
                          'empathetic': l.improveEmpathetic,
                          'confident': l.improveConfident,
                        }, (v) => targetTone = v),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    if (resize || summary) ...[
                      dropdown(
                        l.summaryTarget,
                        length,
                        resize
                            ? (expanding
                                  ? {
                                      'short': '≈ 125%',
                                      'medium': '≈ 150%',
                                      'long': '≈ 200%',
                                    }
                                  : {
                                      'short': '≈ 30%',
                                      'medium': '≈ 50%',
                                      'long': '≈ 75%',
                                    })
                            : {
                                'short': l.writingShort,
                                'medium': l.writingMedium,
                                'long': l.writingLong,
                              },
                        (v) => length = v,
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    if (tooLong)
                      Text(
                        expanding && count == _limit
                            ? l.improveLimit
                            : l.writingInvalid,
                        style: TextStyle(color: colors.error),
                      ),
                    FilledButton.icon(
                      onPressed: canGenerate
                          ? () => generate(lang, selected)
                          : null,
                      icon: const Icon(Icons.auto_awesome),
                      label: Text(
                        '${current ? l.writerRetry : l.writingGenerate} · ${l.writerCost} ${tool.estimatedCredits}',
                      ),
                    ),
                    if (busy) const LinearProgressIndicator(),
                    if (!busy &&
                        ref
                            .read(writingGenerationProvider.notifier)
                            .historyFailed)
                      Text(l.libraryFailed),
                    if (showError && state.hasError)
                      Text(switch (state.error) {
                        WritingFailure.unauthorized => l.writingLogin,
                        WritingFailure.invalid => l.writingInvalid,
                        WritingFailure.unavailable => l.writingSoon,
                        WritingFailure.duplicate => l.writingDuplicate,
                        WritingFailure.limit => l.writingLimit,
                        _ => l.writingFailed,
                      }, style: TextStyle(color: colors.error)),
                    if (result != null && !current)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: Text(
                          l.improvePrevious,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                    if (result != null && !busy)
                      SavedGenerationActions(
                        generationId: result!.generationId,
                      ),
                    if (result case final WritingResult output)
                      Padding(
                        key: comparisonKey,
                        padding: const EdgeInsets.only(top: AppSpacing.lg),
                        child: summary
                            ? SummarySections(slot: slot, output: output)
                            : ImprovementComparison(
                                before: before,
                                output: output,
                                edited: edited,
                                editing: editing,
                                busy: busy,
                                onToggle: () =>
                                    setState(() => editing = !editing),
                                onChange: () => setState(() {}),
                                onReplace: current ? replace : null,
                              ),
                      ),
                    if (resize && result != null && !busy)
                      DraftEntry(
                        slot: slot,
                        title: tool.title,
                        body: edited.text,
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

class TextCounts extends StatelessWidget {
  const TextCounts(this.text, {super.key, this.limit = _limit});
  final int limit;
  final String text;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final words = RegExp(r'\S+').allMatches(text).length;
    return Text(
      '${l.improveCharacters} · ${text.runes.length}/$limit    ${l.improveWords} · $words',
      style: Theme.of(context).textTheme.bodySmall,
    );
  }
}

class OriginalTextInput extends StatelessWidget {
  const OriginalTextInput({
    this.limit = _limit,
    super.key,
    required this.controller,
    required this.enabled,
    required this.onChanged,
  });
  final TextEditingController controller;
  final int limit;
  final bool enabled;
  final VoidCallback onChanged;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      TextField(
        controller: controller,
        enabled: enabled,
        minLines: 5,
        maxLines: 12,
        decoration: InputDecoration(
          labelText: AppLocalizations.of(context).improveOriginal,
          alignLabelWithHint: true,
        ),
        onChanged: (_) => onChanged(),
      ),
      const SizedBox(height: AppSpacing.xs),
      TextCounts(controller.text, limit: limit),
    ],
  );
}

class _ResponsivePair extends StatelessWidget {
  const _ResponsivePair({required this.first, required this.second});
  final Widget first, second;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, bounds) => bounds.maxWidth < 620
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              first,
              const SizedBox(height: AppSpacing.md),
              second,
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: first),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: second),
            ],
          ),
  );
}

class ImprovementComparison extends StatelessWidget {
  const ImprovementComparison({
    super.key,
    required this.before,
    required this.output,
    required this.edited,
    required this.editing,
    required this.busy,
    required this.onToggle,
    required this.onChange,
    required this.onReplace,
  });
  final String before;
  final WritingResult output;
  final TextEditingController edited;
  final bool editing, busy;
  final VoidCallback onToggle, onChange;
  final VoidCallback? onReplace;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final valid =
        edited.text.trim().isNotEmpty && edited.text.runes.length <= _limit;
    Widget panel(String title, String text, {bool editable = false}) =>
        TechHubCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (editable && editing)
                TextField(
                  controller: edited,
                  minLines: 4,
                  maxLines: null,
                  enabled: !busy,
                  onChanged: (_) => onChange(),
                )
              else
                SelectableText(
                  text,
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
              const SizedBox(height: AppSpacing.md),
              TextCounts(text),
            ],
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          output.isMock
              ? l.writingPreview
              : '${l.writingUsed} · ${output.creditsUsed}   •   ${l.writingBalance} · ${output.remainingCredits}',
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(height: AppSpacing.sm),
        _ResponsivePair(
          first: panel(l.improveBefore, before),
          second: panel(l.improveAfter, edited.text, editable: true),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l.improveCheck),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            OutlinedButton.icon(
              onPressed: !valid
                  ? null
                  : () async {
                      await Clipboard.setData(ClipboardData(text: edited.text));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l.copiedToClipboard)),
                        );
                      }
                    },
              icon: const Icon(Icons.copy),
              label: Text(l.copyAction),
            ),
            OutlinedButton.icon(
              onPressed: busy ? null : onToggle,
              icon: Icon(
                editing ? Icons.visibility_outlined : Icons.edit_outlined,
              ),
              label: Text(editing ? l.writerPreview : l.writerEdit),
            ),
            FilledButton.tonalIcon(
              onPressed: busy || !valid || edited.text == before
                  ? null
                  : onReplace,
              icon: const Icon(Icons.swap_vert),
              label: Text(l.improveReplace),
            ),
          ],
        ),
        if (edited.text == output.result) ...[
          if (output.corrections.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(l.improveCorrections, style: theme.textTheme.titleMedium),
            for (final c in output.corrections)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: TechHubCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SelectableText(
                        '${c.original} → ${c.corrected}',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      SelectableText(c.explanation),
                    ],
                  ),
                ),
              ),
          ] else if (!output.isMock && before.trim() == output.result)
            Text(l.improveUnchanged),
          if (output.suggestions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              output.toolId == 'grammar_corrector'
                  ? l.improveReadability
                  : l.writingSuggestions,
              style: theme.textTheme.titleMedium,
            ),
            for (final tip in output.suggestions) SelectableText('• $tip'),
          ],
        ],
      ],
    );
  }
}
