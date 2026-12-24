import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/daily_vibe/data/services/daily_vibe_analytics.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/daily_vibe_template_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_design_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/enums/daily_vibe_enums.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/daily_vibe_entitlement_provider.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/daily_vibe_notification_provider.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/daily_vibe_providers.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/quote_editor_provider.dart';
import 'package:techhub_app/features/daily_vibe/presentation/widgets/quote_canvas_widget.dart';

/// DailyVibe Template Gallery displaying free and entitlement-gated procedural
/// template packs with license metadata and live miniature previews.
class DailyVibeTemplateGalleryScreen extends ConsumerWidget {
  const DailyVibeTemplateGalleryScreen({super.key});

  String _pick(
    QuoteLanguage lang, {
    required String en,
    required String bn,
    required String hi,
  }) => switch (lang) {
    QuoteLanguage.bn => bn,
    QuoteLanguage.hi => hi,
    QuoteLanguage.en => en,
  };

  Future<void> _onTemplateTap(
    BuildContext context,
    WidgetRef ref,
    TemplateItem item,
    bool isUnlocked,
    QuoteLanguage lang,
  ) async {
    final analytics = ref.read(dailyVibeAnalyticsServiceProvider);
    if (item.isPremium) {
      analytics.record(
        DailyVibeAnalyticsEvent.premiumTemplateViewed,
        safeAttributes: {'template_id': item.id},
      );
    }

    if (item.isPremium && !isUnlocked) {
      analytics.record(
        DailyVibeAnalyticsEvent.premiumFeatureSelected,
        safeAttributes: {'feature': 'template', 'template_id': item.id},
      );
      analytics.record(DailyVibeAnalyticsEvent.upgradeFlowOpened);
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            _pick(
              lang,
              en: 'Premium Template',
              bn: 'প্রিমিয়াম টেমপ্লেট',
              hi: 'प्रीमियम टेम्पलेट',
            ),
          ),
          content: Text(
            _pick(
              lang,
              en: 'This template requires an active Premium entitlement. In-app subscriptions are not yet enabled in this build — no fake purchase flow is shown.',
              bn: 'এই টেমপ্লেটটি ব্যবহার করতে প্রিমিয়াম অ্যাক্সেস প্রয়োজন। এই বিল্ডে সাবস্ক্রিপশন পেমেন্ট এখনো চালু হয়নি।',
              hi: 'इस टेम्पलेट के लिए प्रीमियम एक्सेस आवश्यक है। इस बिल्ड में सब्सक्रिप्शन भुगतान अभी चालू नहीं है।',
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                _pick(lang, en: 'Close', bn: 'বন্ধ করুন', hi: 'बंद करें'),
              ),
            ),
          ],
        ),
      );
      return;
    }

    final editorCtrl = ref.read(quoteEditorControllerProvider.notifier);
    final currentDesign = ref.read(quoteEditorControllerProvider).design;
    editorCtrl.applyChange(item.applyToDesign(currentDesign));
    analytics.record(
      DailyVibeAnalyticsEvent.templateApplied,
      safeAttributes: {'template_id': item.id, 'is_premium': item.isPremium},
    );
    if (context.mounted) {
      context.push(AppRoutes.dailyVibeDesigner);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final lang = ref.watch(dailyVibeSelectedLanguageProvider);
    final packs = ref.watch(dailyVibeTemplatePacksProvider);
    final entitlement = ref.watch(dailyVibeEntitlementProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _pick(
            lang,
            en: 'Template Gallery',
            bn: 'টেমপ্লেট গ্যালারি',
            hi: 'टेम्पलेट गैलरी',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
        children: [
          for (final pack in packs) ...[
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pack.title, style: theme.textTheme.titleMedium),
                      Text(
                        pack.description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text(
                    pack.isPremium
                        ? _pick(
                            lang,
                            en: 'Premium',
                            bn: 'প্রিমিয়াম',
                            hi: 'प्रीमियम',
                          )
                        : _pick(lang, en: 'Free', bn: 'ফ্রি', hi: 'फ़्री'),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              pack.licenseSummary,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSpacing.sm,
                mainAxisSpacing: AppSpacing.sm,
                childAspectRatio: 0.72,
              ),
              itemCount: pack.items.length,
              itemBuilder: (context, idx) {
                final item = pack.items[idx];
                final locked =
                    item.isPremium && !entitlement.canUsePremiumLayouts;
                final sampleDesign = item.applyToDesign(
                  QuoteDesign(
                    id: item.id,
                    text: 'Quiet focus shapes lasting progress.',
                    updatedAt: DateTime.fromMillisecondsSinceEpoch(
                      0,
                      isUtc: true,
                    ),
                  ),
                );
                return TechHubCard(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: InkWell(
                    onTap: () => _onTemplateTap(
                      context,
                      ref,
                      item,
                      entitlement.canUsePremiumLayouts,
                      lang,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              QuoteCanvasWidget(
                                design: sampleDesign,
                                enforceWatermark:
                                    !entitlement.canRemoveWatermark,
                                interactive: false,
                              ),
                              if (locked)
                                Positioned(
                                  top: 6,
                                  right: 6,
                                  child: CircleAvatar(
                                    radius: 13,
                                    backgroundColor: Colors.black.withValues(
                                      alpha: 0.65,
                                    ),
                                    child: const Icon(
                                      Icons.lock_rounded,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          item.previewSubtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ],
      ),
    );
  }
}
