import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/network/api_endpoints.dart';
import 'package:techhub_app/core/network/network_providers.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/theme/app_module_colors.dart';
import 'package:techhub_app/core/theme/app_shadows.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/auth/presentation/controllers/auth_controller.dart';
import 'package:techhub_app/features/daily_vibe/data/services/daily_vibe_analytics.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_interaction_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/enums/daily_vibe_enums.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/daily_vibe_notification_provider.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/daily_vibe_providers.dart';

/// Authenticated custom AI Quote Generator screen.
///
/// Calls server-side `POST /api/v1/daily-vibe/generate` using existing JWT
/// auth, atomic credit deduction, and idempotency keys. Zero provider API keys
/// are ever stored or exposed in Flutter.
class DailyVibeAiGeneratorScreen extends ConsumerStatefulWidget {
  const DailyVibeAiGeneratorScreen({super.key});

  @override
  ConsumerState<DailyVibeAiGeneratorScreen> createState() =>
      _DailyVibeAiGeneratorScreenState();
}

class _DailyVibeAiGeneratorScreenState
    extends ConsumerState<DailyVibeAiGeneratorScreen> {
  final TextEditingController _promptController = TextEditingController();
  late QuoteLanguage _language;
  String _categorySlug = QuoteCategorySlug.motivation.slug;
  QuoteTone _tone = QuoteTone.inspiring;
  String _quoteLength = 'medium';
  int? _creditsAvailable;

  String _pick({required String en, required String bn, required String hi}) {
    return switch (_language) {
      QuoteLanguage.bn => bn,
      QuoteLanguage.hi => hi,
      QuoteLanguage.en => en,
    };
  }

  @override
  void initState() {
    super.initState();
    _language = ref.read(dailyVibeSelectedLanguageProvider);
    Future.microtask(_loadCredits);
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _loadCredits() async {
    final auth = ref.read(authControllerProvider);
    if (!auth.isAuthenticated) return;
    try {
      final resp = await ref
          .read(dioProvider)
          .get<Map<String, dynamic>>(ApiEndpoints.aiCredits);
      final total = (resp.data?['total_available'] as num?)?.toInt();
      if (mounted && total != null) {
        setState(() => _creditsAvailable = total);
      }
    } catch (_) {
      // Non-fatal: backend still enforces authoritative credit balance.
    }
  }

  Future<void> _generate() async {
    FocusScope.of(context).unfocus();
    final key = 'dv_${DateTime.now().microsecondsSinceEpoch}';
    final req = QuoteGenerationRequest(
      language: _language,
      categorySlug: _categorySlug,
      tone: _tone,
      quoteLength: _quoteLength,
      topicHint: _promptController.text.trim().isEmpty
          ? null
          : _promptController.text.trim(),
      idempotencyKey: key,
    );
    ref
        .read(dailyVibeAnalyticsServiceProvider)
        .record(
          DailyVibeAnalyticsEvent.aiGenerationRequested,
          safeAttributes: {'lang': _language.code, 'length': _quoteLength},
        );
    await ref.read(dailyVibeGenerationProvider.notifier).generate(req);
    final res = ref.read(dailyVibeGenerationProvider).lastResult;
    if (mounted && res?.creditsRemaining != null) {
      setState(() => _creditsAvailable = res!.creditsRemaining);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final accent = AppModuleColors.of(AppModule.dailyVibe);
    final auth = ref.watch(authControllerProvider);
    final genState = ref.watch(dailyVibeGenerationProvider);
    final generatedQuote = genState.lastResult?.quote;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _pick(
            en: 'AI Quote Generator',
            bn: 'AI উক্তি জেনারেটর',
            hi: 'AI विचार जनरेटर',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
        children: [
          if (!auth.isAuthenticated)
            TechHubCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _pick(
                      en: 'Sign in required for custom AI quotes',
                      bn: 'কাস্টম AI উক্তির জন্য সাইন-ইন প্রয়োজন',
                      hi: 'कस्टम AI विचारों के लिए साइन-इन आवश्यक है',
                    ),
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _pick(
                      en: 'Browsing the public DailyVibe feed is always free without an account. Sign in to use server-side AI credit controls.',
                      bn: 'সাধারণ DailyVibe ফিড অ্যাকাউন্ট ছাড়াই ফ্রি। AI ক্রেডিট ব্যবহারের জন্য সাইন-ইন করুন।',
                      hi: 'सार्वजनिक DailyVibe फ़ीड बिना खाते के निःशुल्क है। AI क्रेडिट उपयोग करने के लिए साइन-इन करें।',
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: () => context.push(
                      '${AppRoutes.login}?redirect=${AppRoutes.dailyVibeAi}',
                    ),
                    child: Text(
                      _pick(en: 'Sign In', bn: 'সাইন ইন', hi: 'साइन इन'),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            // Credit balance pill
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: AppRadii.card,
                boxShadow: AppShadows.card(theme.brightness),
              ),
              child: TechHubCard(
                backgroundColor: colors.elevatedSurface,
                borderColor: colors.border,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: accent.iconBackground(theme.brightness),
                        borderRadius: AppRadii.button,
                      ),
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        color: accent.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        _creditsAvailable != null
                            ? _pick(
                                en: 'Available AI credits: $_creditsAvailable',
                                bn: 'উপলব্ধ AI ক্রেডিট: $_creditsAvailable',
                                hi: 'उपलब्ध AI क्रेडिट: $_creditsAvailable',
                              )
                            : _pick(
                                en: '1 AI credit per successful generation (refunded on failure)',
                                bn: 'প্রতি সফল তৈরিতে ১টি ক্রেডিট (ব্যর্থ হলে ফেরত)',
                                hi: 'प्रति सफल जनरेशन 1 क्रेडिट (विफल होने पर वापस)',
                              ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: AppRadii.card,
                boxShadow: AppShadows.card(theme.brightness),
              ),
              child: TechHubCard(
                backgroundColor: colors.elevatedSurface,
                borderColor: colors.border,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _pick(en: 'Language', bn: 'ভাষা', hi: 'भाषा'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: [
                      for (final lang in QuoteLanguage.values)
                        ChoiceChip(
                          label: Text(lang.nativeLabel),
                          selected: _language == lang,
                          onSelected: (_) => setState(() => _language = lang),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _pick(en: 'Category', bn: 'বিভাগ', hi: 'श्रेणी'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final cat in QuoteCategorySlug.values)
                        ChoiceChip(
                          label: Text(cat.defaultLabel),
                          selected: _categorySlug == cat.slug,
                          onSelected: (_) =>
                              setState(() => _categorySlug = cat.slug),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _pick(en: 'Tone', bn: 'ভঙ্গি / টোন', hi: 'टोन'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final t in QuoteTone.values)
                        ChoiceChip(
                          label: Text(t.label),
                          selected: _tone == t,
                          onSelected: (_) => setState(() => _tone = t),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _pick(en: 'Length', bn: 'দৈর্ঘ্য', hi: 'लंबाई'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: [
                      for (final entry in [
                        ('short', _pick(en: 'Short', bn: 'ছোট', hi: 'छोटा')),
                        (
                          'medium',
                          _pick(en: 'Medium', bn: 'মাঝারি', hi: 'मध्यम'),
                        ),
                        ('long', _pick(en: 'Long', bn: 'বড়', hi: 'लंबा')),
                      ])
                        ChoiceChip(
                          label: Text(entry.$2),
                          selected: _quoteLength == entry.$1,
                          onSelected: (_) =>
                              setState(() => _quoteLength = entry.$1),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _promptController,
                    maxLength: 200,
                    decoration: InputDecoration(
                      labelText: _pick(
                        en: 'Optional Topic Hint',
                        bn: 'ঐচ্ছিক বিষয় ইঙ্গিত',
                        hi: 'वैकल्पिक विषय संकेत',
                      ),
                      helperText: _pick(
                        en: 'Your private prompt is never logged or stored.',
                        bn: 'আপনার ব্যক্তিগত প্রম্পট কখনো সংরক্ষণ বা লগ করা হয় না।',
                        hi: 'आपका निजी प्रॉम्प्ट कभी लॉग या सहेजा नहीं जाता।',
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton.icon(
                    onPressed: genState.isGenerating ? null : _generate,
                    icon: genState.isGenerating
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome_rounded, size: 18),
                    label: Text(
                      generatedQuote != null
                          ? _pick(
                              en: 'Regenerate Quote',
                              bn: 'আবার তৈরি করুন',
                              hi: 'फिर से बनाएँ',
                            )
                          : _pick(
                              en: 'Generate Quote',
                              bn: 'উক্তি তৈরি করুন',
                              hi: 'विचार बनाएँ',
                            ),
                    ),
                  ),
                  if (genState.isGenerating) ...[
                    const SizedBox(height: AppSpacing.sm),
                    ClipRRect(
                      borderRadius: AppRadii.chip,
                      child: LinearProgressIndicator(
                        minHeight: 4,
                        color: accent.primary,
                        backgroundColor: colors.surfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            ),
            if (genState.errorMessage != null) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: theme.colorScheme.error.withValues(alpha: 0.1),
                  borderRadius: AppRadii.input,
                ),
                child: Text(
                  genState.errorMessage!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            ],
            if (generatedQuote != null) ...[
              const SizedBox(height: AppSpacing.md),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: AppRadii.largeCard,
                  boxShadow: AppShadows.card(theme.brightness),
                ),
                child: TechHubCard(
                  backgroundColor: colors.elevatedSurface,
                  borderColor: accent.border(theme.brightness),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TechHubBadge(
                          label: _pick(
                            en: 'AI-Generated Original (Unattributed)',
                            bn: 'AI-তৈরি মৌলিক উক্তি',
                            hi: 'AI-निर्मित मौलिक विचार',
                          ),
                          variant: TechHubBadgeVariant.module,
                          module: AppModule.dailyVibe,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SelectableText(
                        generatedQuote.text,
                        style: theme.textTheme.titleLarge?.copyWith(
                          height: 1.55,
                        ),
                      ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: generatedQuote.text),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          label: Text(_pick(en: 'Copy', bn: 'কপি', hi: 'कॉपी')),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => context.push(
                            AppRoutes.dailyVibeDesigner,
                            extra: generatedQuote,
                          ),
                          icon: const Icon(Icons.brush_outlined, size: 18),
                          label: Text(
                            _pick(
                              en: 'Open Designer',
                              bn: 'ডিজাইনার খুলুন',
                              hi: 'डिज़ाइनर खोलें',
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => SharePlus.instance.share(
                            ShareParams(text: generatedQuote.text),
                          ),
                          icon: const Icon(Icons.share_rounded, size: 18),
                          label: Text(
                            _pick(en: 'Share', bn: 'শেয়ার', hi: 'शेयर'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              ),
            ],
          ],
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
