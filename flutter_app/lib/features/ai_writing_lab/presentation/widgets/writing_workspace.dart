import 'package:flutter/material.dart';
import 'package:techhub_app/core/storage/app_database.dart';
import '../../data/writing_library.dart';
import 'save_input_draft.dart';
import 'saved_generation_actions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/ai_document_lab/presentation/providers/document_lab_providers.dart'
    show documentLabCreditBalanceProvider;
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/l10n/generated/app_localizations.dart';
import '../../domain/entities/writing_generation.dart';
import '../../domain/entities/writing_tool.dart';
import '../providers/writing_generation_controller.dart';
import 'content_preview.dart';
import 'marketing_preview.dart';
import 'creator_fields.dart';
import 'writing_loading_card.dart';

Map<String, String> communicationFormats(String id, AppLocalizations l) =>
    switch (id) {
      'email_writer' => {
        'professional': l.writingProfessional,
        'job_application': l.commJob,
        'leave_request': l.commLeave,
        'follow_up': l.commFollow,
        'complaint': l.commComplaint,
        'customer_support': l.commSupport,
        'sales': l.commSales,
        'thank_you': l.commThanks,
      },
      'letter_writer' => {
        'formal': l.commFormal,
        'leave': l.commApplication,
        'education': l.commEducation,
        'office': l.commOffice,
        'complaint': l.commComplaintLetter,
        'request': l.commRequest,
      },
      'reply_generator' => {
        'professional': l.writingProfessional,
        'polite': l.commPolite,
        'short': l.writingShort,
        'friendly': l.writingFriendly,
      },
      'professional_message' => {
        'whatsapp': l.commWhatsapp,
        'customer': l.commCustomer,
        'team': l.commTeam,
        'meeting': l.commMeeting,
        'follow_up': l.commFollow,
      },
      _ => const {},
    };

Map<String, String> creativeFormats(String tool, AppLocalizations l) =>
    switch (tool) {
      'story_script' => {
        'short_story': l.creativeShort,
        'video_script': l.creativeVideo,
        'dialogue': l.creativeDialogue,
        'educational_script': l.creativeEducational,
        'storytelling': l.creativeStorytelling,
      },
      'speech_presentation' => {
        'motivational': l.creativeMotivational,
        'school': l.creativeSchool,
        'office': l.creativeOffice,
        'event': l.creativeEvent,
        'outline': l.creativeOutline,
      },
      'bio_generator' => {
        'professional': l.creativeProfessional,
        'social': l.creativeSocial,
        'freelancer': l.creativeFreelancer,
        'business': l.creativeBusiness,
        'about_me': l.creativeAbout,
      },
      _ => const {},
    };

class WritingWorkspace extends ConsumerStatefulWidget {
  const WritingWorkspace({
    super.key,
    required this.tool,
    this.fields,
    this.brief,
    this.saved,
  });
  final WritingRecord? saved;
  final CreatorBrief? brief;
  final WritingTool tool;
  final Map<String, String>? fields;
  @override
  ConsumerState<WritingWorkspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends ConsumerState<WritingWorkspace> {
  String input = '', tone = 'neutral', length = 'medium';
  String? language;
  String sourceLanguage = 'auto';
  bool explain = false;
  final options = <String, String>{};
  WritingRequest? pending;
  final previewKey = GlobalKey();
  WritingResult? lastDraft;
  String contentType = 'article';
  String? format;
  String platform = 'instagram', emoji = 'light', tagCount = '10';
  bool unsaved = false;
  @override
  void initState() {
    super.initState();
    input = widget.brief?.topic.trim() ?? '';
    options.addAll(widget.brief?.values ?? const {});
    final record = widget.saved;
    if (record != null) {
      input = record.inputText;
      language = record.language;
      tone = record.tone;
      length = record.lengthSetting;
      options.addAll(record.options);
      format = options.remove('format');
      sourceLanguage = options.remove('source_language') ?? 'auto';
      explain = options.remove('explain') == 'true';
      contentType = options.remove('content_type') ?? 'article';
      if (marketingTools.contains(widget.tool.id) &&
          !creatorTools.contains(widget.tool.id)) {
        platform = options.remove('platform') ?? platform;
      }
      emoji = options.remove('emoji') ?? emoji;
      tagCount = options.remove('count') ?? tagCount;
    }
  }

  void edit(VoidCallback change) => setState(() {
    change();
    pending = null;
  });
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final writer = widget.tool.id == 'content_writer';
    final id = widget.tool.id;
    final creative = creativeTools.contains(id);
    final translation = id == 'translator';
    final story = id == 'story_script';
    final bio = id == 'bio_generator';
    final kinds = creativeFormats(id, l);
    final kind = kinds.isNotEmpty ? format ?? kinds.keys.first : null;
    final formats = communicationFormats(id, l);
    final communication = formats.isNotEmpty;
    final reply = id == 'reply_generator';
    final selected = communication ? format ?? formats.keys.first : null;
    final shortReply = reply && selected == 'short';
    final marketing = marketingTools.contains(id);
    final creator = creatorTools.contains(id);
    final product = id == 'product_description';
    final validBrief =
        !creator ||
        (input.runes.length <= 300 &&
            options.values.every((v) => v.runes.length <= 300) &&
            options.containsKey('audience') &&
            (!product ||
                const [
                  'category',
                  'features',
                  'platform',
                ].every(options.containsKey)));
    final tags = id == 'hashtag_generator';
    final caption = id == 'caption_generator';
    final ad = id == 'ad_copy';
    final sections = marketing || creative;
    final hasDraft = communication || writer || sections;
    final userId = ref.watch(authControllerProvider.select((s) => s.user?.id));
    final slot = communication || sections ? '${id}_$userId' : userId;
    ref.listen(authControllerProvider.select((s) => s.user?.id), (old, next) {
      if (old != next) {
        lastDraft = null;
        pending = null;
      }
    });
    final signedIn = ref.watch(
      authControllerProvider.select((s) => s.isAuthenticated),
    );
    final balance = ref
        .watch(documentLabCreditBalanceProvider)
        .value
        ?.totalAvailable;
    final state = ref.watch(writingGenerationProvider);
    final busy = state.isLoading;
    final lang = language ?? Localizations.localeOf(context).languageCode;
    final fields =
        widget.fields ??
        (writer
            ? {
                'audience': l.writingAudience,
                'keywords': l.writerKeywords,
                'instructions': l.writerInstructions,
              }
            : null) ??
        switch (widget.tool.category) {
          WritingCategory.creative => {
            if (!translation)
              'audience': story ? l.marketAudience : l.writingAudience,
            if (story) 'genre': l.creativeGenre,
          },
          WritingCategory.communication => {
            'recipient_role': l.commRecipient,
            'key_points': reply ? l.commGuidance : l.commPoints,
            if (id == 'letter_writer') ...{
              'sender': l.commSender,
              'sender_address': l.commAddress,
              'recipient_address': l.commDestination,
              'date': l.commDate,
            },
          },
          WritingCategory.marketing => {
            if (caption) ...{
              'audience': l.writingAudience,
              'cta': l.marketOptional,
            },
            if (ad) ...{
              'audience': l.marketAudience,
              'benefit': l.marketBenefit,
              'cta': l.marketCta,
            },
          },
          _ => {'audience': l.writingAudience},
        };
    Widget choice(
      String label,
      String value,
      Map<String, String> values,
      ValueChanged<String> update,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final item in values.entries)
            DropdownMenuItem(value: item.key, child: Text(item.value)),
        ],
        onChanged: busy ? null : (v) => edit(() => update(v!)),
      ),
    );
    WritingRequest buildRequest() => WritingRequest(
      toolId: widget.tool.id,
      inputText: input,
      language: lang,
      tone: tone,
      length: shortReply ? 'short' : length,
      options: {
        ...options,
        'format': ?kind,
        if (translation) ...{
          'source_language': sourceLanguage,
          'explain': explain.toString(),
        },
        if (marketing && !creator) 'platform': platform,
        if (creator && !product)
          'style':
              options['style'] ??
              (id == 'blog_outline' ? 'how_to' : 'tutorial'),
        if (caption) 'emoji': emoji,
        if (tags) 'count': tagCount,
        if (communication) 'format': selected!,
        if (writer) 'content_type': contentType,
      },
    );
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.tool.title),
          actions: [
            SaveInputDraft(
              buildRequest: buildRequest,
              enabled: !busy && (input.isNotEmpty || options.isNotEmpty),
              draftId: widget.saved?.isDraft == true ? widget.saved!.id : null,
            ),
            if (hasDraft && userId != null && slot != null)
              IconButton(
                tooltip: l.writerOpen,
                onPressed: busy
                    ? null
                    : sections
                    ? () => openStructuredDraft(context, slot, id)
                    : () => openContentDraft(
                        context,
                        slot,
                        communicationTool: communication ? id : null,
                      ),
                icon: const Icon(Icons.folder_open_outlined),
              ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (hasDraft)
                      Builder(
                        builder: (context) {
                          final accent = AppModuleColors.of(
                            AppModule.writingLab,
                          );
                          return Container(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              borderRadius: AppRadii.largeCard,
                              gradient: accent.gradient,
                              boxShadow: AppShadows.heroGlow(
                                accent.primary,
                                Theme.of(context).brightness,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(AppSpacing.xs),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.18),
                                    borderRadius: AppRadii.button,
                                  ),
                                  child: Icon(
                                    widget.tool.icon,
                                    size: 28,
                                    color: accent.foregroundOnGradient,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  communication || marketing
                                      ? l.commDraft
                                      : l.writerBrief,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: accent.foregroundOnGradient,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  '${l.writerCost} · ${widget.tool.estimatedCredits}',
                                  style: TextStyle(
                                    color: accent.foregroundOnGradient
                                        .withValues(alpha: 0.92),
                                  ),
                                ),
                                Text(
                                  !signedIn
                                      ? l.writingLogin
                                      : balance == null
                                      ? l.writingOffline
                                      : '${l.writingBalance} · $balance',
                                  style: TextStyle(
                                    color: accent.foregroundOnGradient
                                        .withValues(alpha: 0.92),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      )
                    else
                      DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: AppRadii.card,
                          boxShadow: AppShadows.card(
                            Theme.of(context).brightness,
                          ),
                        ),
                        child: TechHubCard(
                          backgroundColor: context.techHubColors.elevatedSurface,
                          borderColor: context.techHubColors.border,
                          child: Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                !signedIn
                                    ? l.writingLogin
                                    : balance == null
                                    ? l.writingOffline
                                    : '${l.writingBalance} · $balance',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              TechHubBadge(
                                label:
                                    '${l.writingEstimate} · ${widget.tool.estimatedCredits ?? '—'}',
                                variant: TechHubBadgeVariant.module,
                                module: AppModule.writingLab,
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.md),
                    if (marketing && !creator)
                      PlatformChips(
                        value: platform,
                        onChanged: busy
                            ? null
                            : (v) => edit(() => platform = v),
                      ),
                    if (translation) ...[
                      choice(l.creativeSource, sourceLanguage, {
                        'auto': l.creativeAuto,
                        'en': 'English',
                        'bn': 'বাংলা',
                        'hi': 'हिन्दी',
                      }, (v) => sourceLanguage = v),
                    ],
                    if (kind != null)
                      choice(l.commType, kind, kinds, (v) => format = v),
                    if (communication) ...[
                      Text(l.commPrivacy),
                      const SizedBox(height: AppSpacing.md),
                      choice(l.commType, selected!, formats, (v) => format = v),
                    ],
                    TextFormField(
                      initialValue: input,
                      enabled: !busy,
                      minLines: creator
                          ? 1
                          : writer
                          ? 2
                          : 5,
                      maxLines: 10,
                      maxLength: creative
                          ? (translation ? 4000 : 2000)
                          : creator
                          ? 300
                          : writer
                          ? 1500
                          : reply
                          ? 4000
                          : communication || marketing
                          ? 2000
                          : 8000,
                      decoration: InputDecoration(
                        errorText: creator && input.runes.length > 300
                            ? l.writingInvalid
                            : null,
                        labelText: creative
                            ? (translation
                                  ? l.improveOriginal
                                  : bio
                                  ? l.creativeFacts
                                  : l.writerTopic)
                            : creator
                            ? (product
                                  ? l.creatorName
                                  : id == 'blog_outline'
                                  ? l.creatorBlog
                                  : l.creatorVideo)
                            : tags
                            ? l.marketTopic
                            : ad
                            ? l.marketProduct
                            : writer || caption
                            ? l.writerTopic
                            : reply
                            ? l.commIncoming
                            : communication
                            ? l.commPurpose
                            : l.writingInput,
                        hintText: widget.tool.description,
                      ),
                      onChanged: (v) => edit(() => input = v.trim()),
                    ),
                    if (writer)
                      choice(l.writerType, contentType, {
                        'article': l.writerArticle,
                        'paragraph': l.writerParagraph,
                        'introduction': l.writerIntroduction,
                        'conclusion': l.writerConclusion,
                        'product': l.writerProduct,
                        'website': l.writerWebsite,
                        'informational': l.writerInfo,
                        'promotional': l.writerPromo,
                      }, (v) => contentType = v),
                    if (creator)
                      CreatorFields(
                        id: id,
                        enabled: !busy,
                        values: options,
                        update: (key, value) => edit(() {
                          if (value.isEmpty) {
                            options.remove(key);
                          } else {
                            options[key] = value;
                          }
                        }),
                      ),
                    for (final field in fields.entries)
                      TextFormField(
                        initialValue: options[field.key],
                        enabled: !busy,
                        maxLines:
                            {'instructions', 'key_points'}.contains(field.key)
                            ? 4
                            : 1,
                        minLines:
                            {'instructions', 'key_points'}.contains(field.key)
                            ? 2
                            : 1,
                        maxLength: 300,
                        decoration: InputDecoration(labelText: field.value),
                        onChanged: (v) => edit(() {
                          if (v.trim().isEmpty) {
                            options.remove(field.key);
                          } else {
                            options[field.key] = v.trim();
                          }
                        }),
                      ),
                    choice(
                      translation ? l.creativeTarget : l.language,
                      lang,
                      {'en': 'English', 'bn': 'বাংলা', 'hi': 'हिन्दी'},
                      (v) => language = v,
                    ),
                    if (translation) ...[
                      if (sourceLanguage == lang)
                        Text(
                          l.creativeDifferent,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l.creativeExplain),
                        subtitle: Text(l.creativeNotice),
                        value: explain,
                        onChanged: busy ? null : (v) => edit(() => explain = v),
                      ),
                    ],
                    if (tags)
                      choice(l.marketCount, tagCount, {
                        for (var i = 1; i <= 30; i++) '$i': '$i',
                      }, (v) => tagCount = v),
                    if (caption)
                      choice(l.marketEmoji, emoji, {
                        'none': l.marketNone,
                        'light': l.marketLight,
                        'expressive': l.marketExpressive,
                      }, (v) => emoji = v),
                    if (!translation && !tags && (!creator || product))
                      choice(l.writingTone, tone, {
                        'neutral': l.writingNeutral,
                        'formal': l.writingFormal,
                        'professional': l.writingProfessional,
                        'friendly': l.writingFriendly,
                        if (communication || sections) ...{
                          'casual': l.improveCasual,
                          'persuasive': l.improvePersuasive,
                          'empathetic': l.improveEmpathetic,
                          'confident': l.improveConfident,
                        },
                      }, (v) => tone = v),
                    if (!translation && !shortReply && !tags && !ad && !creator)
                      choice(l.writingLength, length, {
                        'short': l.writingShort,
                        'medium': l.writingMedium,
                        'long': l.writingLong,
                      }, (v) => length = v),
                    FilledButton.icon(
                      onPressed:
                          !signedIn ||
                              busy ||
                              input.isEmpty ||
                              !validBrief ||
                              translation && sourceLanguage == lang ||
                              story &&
                                  !fields.keys.every(options.containsKey) ||
                              ad && !fields.keys.every(options.containsKey) ||
                              state.error == WritingFailure.duplicate &&
                                  pending != null
                          ? null
                          : () async {
                              if (unsaved) {
                                final proceed = await showDialog<bool>(
                                  context: context,
                                  builder: (dialog) => AlertDialog(
                                    title: Text(l.improveDiscard),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(dialog, false),
                                        child: Text(l.cancel),
                                      ),
                                      FilledButton(
                                        onPressed: () =>
                                            Navigator.pop(dialog, true),
                                        child: Text(l.writerRetry),
                                      ),
                                    ],
                                  ),
                                );
                                if (!mounted || proceed != true) return;
                              }
                              pending ??= buildRequest();
                              await ref
                                  .read(writingGenerationProvider.notifier)
                                  .generate(
                                    pending!,
                                    widget.tool.estimatedCredits ?? 0,
                                  );
                              if (mounted &&
                                  ref
                                      .read(writingGenerationProvider)
                                      .hasValue) {
                                pending = null;
                                if (hasDraft) {
                                  final draft = ref
                                      .read(writingGenerationProvider)
                                      .value;
                                  if (draft != null) {
                                    setState(() {
                                      lastDraft = draft;
                                      unsaved = false;
                                    });
                                    WidgetsBinding.instance
                                        .addPostFrameCallback((_) {
                                          final target =
                                              previewKey.currentContext;
                                          if (target != null) {
                                            Scrollable.ensureVisible(
                                              target,
                                              duration: const Duration(
                                                milliseconds: 300,
                                              ),
                                            );
                                          }
                                        });
                                  }
                                }
                              }
                            },
                      icon: const Icon(Icons.auto_awesome),
                      label: Text(
                        hasDraft && lastDraft != null
                            ? '${l.writerRetry} · ${widget.tool.estimatedCredits}'
                            : l.writingGenerate,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (busy) WritingLoadingCard(title: l.writingGenerate),
                    if (!busy &&
                        ref
                            .read(writingGenerationProvider.notifier)
                            .historyFailed)
                      Text(l.libraryFailed),
                    if (state.hasError &&
                        (state.error != WritingFailure.sameLanguage ||
                            pending != null))
                      Text(
                        switch (state.error) {
                          WritingFailure.unauthorized => l.writingLogin,
                          WritingFailure.sameLanguage => l.creativeDifferent,
                          WritingFailure.invalid => l.writingInvalid,
                          WritingFailure.unavailable => l.writingSoon,
                          WritingFailure.duplicate => l.writingDuplicate,
                          WritingFailure.limit => l.writingLimit,
                          _ => l.writingFailed,
                        },
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    if (lastDraft != null && !busy)
                      SavedGenerationActions(
                        generationId: lastDraft!.generationId,
                      ),
                    if (hasDraft &&
                        lastDraft != null &&
                        userId != null &&
                        slot != null)
                      AbsorbPointer(
                        key: previewKey,
                        absorbing: busy,
                        child: sections
                            ? StructuredPreview(
                                key: ValueKey(lastDraft!.generationId),
                                slot: slot,
                                id: id,
                                parts:
                                    (lastDraft!.creative ??
                                    lastDraft!.marketing)!,
                                output: lastDraft,
                                onDirty: (dirty) {
                                  if (mounted) unsaved = dirty;
                                },
                              )
                            : ContentPreview(
                                key: ValueKey(lastDraft!.generationId),
                                userId: slot,
                                communicationTool: communication ? id : null,
                                onChanged: (dirty) {
                                  if (mounted) unsaved = dirty;
                                },
                                draft: ContentDraft(
                                  lastDraft!.subject ??
                                      lastDraft!.suggestedTitle ??
                                      widget.tool.title,
                                  lastDraft!.result,
                                ),
                                result: lastDraft,
                              ),
                      )
                    else if (!hasDraft && state.value != null)
                      WritingResultCard(result: state.value!),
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

class WritingResultCard extends StatelessWidget {
  const WritingResultCard({super.key, required this.result});
  final WritingResult result;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.card,
        boxShadow: AppShadows.card(theme.brightness),
      ),
      child: TechHubCard(
        backgroundColor: colors.elevatedSurface,
        borderColor: colors.border,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (result.isMock) ...[
              TechHubBadge(
                label: l.writingPreview,
                variant: TechHubBadgeVariant.warning,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            SelectableText(
              result.result,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
            ),
            if (result.suggestions.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                l.writingSuggestions,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              for (final s in result.suggestions)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                  child: SelectableText(
                    '• $s',
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                  ),
                ),
            ],
            const Divider(height: AppSpacing.lg),
            Text(
              '${l.writingUsed} · ${result.creditsUsed}   •   ${l.writingBalance} · ${result.remainingCredits}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
