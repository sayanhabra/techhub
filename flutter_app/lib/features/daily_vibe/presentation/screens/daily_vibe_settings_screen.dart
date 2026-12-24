import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/core/constants/app_radii.dart';
import 'package:techhub_app/core/constants/app_spacing.dart';
import 'package:techhub_app/core/theme/app_colors.dart';
import 'package:techhub_app/core/widgets/widgets.dart';
import 'package:techhub_app/features/daily_vibe/data/services/daily_vibe_notification_service.dart';
import 'package:techhub_app/features/daily_vibe/domain/enums/daily_vibe_enums.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/daily_vibe_notification_provider.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/daily_vibe_providers.dart';

/// DailyVibe Settings screen covering local daily reminder toggle, time picker,
/// quiet hours, language & category preferences, and Android 13+ permission status.
class DailyVibeSettingsScreen extends ConsumerWidget {
  const DailyVibeSettingsScreen({super.key});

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

  String _fmtTime(int hour, int minute) {
    final hh = hour.toString().padLeft(2, '0');
    final mm = minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  String _statusLabel(DailyVibePermissionStatus status, QuoteLanguage lang) {
    return switch (status) {
      DailyVibePermissionStatus.granted => _pick(
        lang,
        en: 'Granted',
        bn: 'অনুমোদিত',
        hi: 'अनुमत',
      ),
      DailyVibePermissionStatus.denied => _pick(
        lang,
        en: 'Denied',
        bn: 'প্রত্যাখ্যাত',
        hi: 'अस्वीकृत',
      ),
      DailyVibePermissionStatus.permanentlyDenied => _pick(
        lang,
        en: 'Blocked in Settings',
        bn: 'সেটিংসে বন্ধ',
        hi: 'सेटिंग्स में बंद',
      ),
      DailyVibePermissionStatus.pluginUnavailable => _pick(
        lang,
        en: 'Scheduling Plugin Missing',
        bn: 'প্লাগইন অনুপস্থিত',
        hi: 'प्लगइन उपलब्ध नहीं',
      ),
      DailyVibePermissionStatus.unknown => _pick(
        lang,
        en: 'Not Requested Yet',
        bn: 'এখনো চাওয়া হয়নি',
        hi: 'अभी माँगी नहीं गई',
      ),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.techHubColors;
    final prefs = ref.watch(dailyVibePreferencesProvider);
    final prefsCtrl = ref.read(dailyVibePreferencesProvider.notifier);
    final notifState = ref.watch(dailyVibeNotificationControllerProvider);
    final notifCtrl = ref.read(
      dailyVibeNotificationControllerProvider.notifier,
    );
    final lang = prefs.selectedLanguage;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _pick(
            lang,
            en: 'DailyVibe Settings',
            bn: 'DailyVibe সেটিংস',
            hi: 'DailyVibe सेटिंग्स',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenHorizontal),
        children: [
          TechHubCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: prefs.dailyNotificationEnabled,
                  onChanged: notifState.isBusy ? null : notifCtrl.setEnabled,
                  title: Text(
                    _pick(
                      lang,
                      en: 'Daily Quote Reminder',
                      bn: 'দৈনিক উক্তি রিমাইন্ডার',
                      hi: 'दैनिक विचार रिमाइंडर',
                    ),
                  ),
                  subtitle: Text(
                    _pick(
                      lang,
                      en: 'At most one calm reminder per day. Permission is requested only when enabled.',
                      bn: 'প্রতিদিন সর্বোচ্চ একটি রিমাইন্ডার। চালু করলেই কেবল অনুমতি চাওয়া হয়।',
                      hi: 'प्रतिदिन अधिकतम एक रिमाइंडर। चालू करने पर ही अनुमति माँगी जाती है।',
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                const Divider(),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _pick(
                          lang,
                          en: 'Notification Permission',
                          bn: 'নোটিফিকেশন অনুমতি',
                          hi: 'नोटिफिकेशन अनुमति',
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Chip(
                      label: Text(
                        _statusLabel(notifState.permissionStatus, lang),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                if (notifState.errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: colors.warning.withValues(alpha: 0.14),
                      borderRadius: AppRadii.input,
                      border: Border.all(
                        color: colors.warning.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      notifState.errorMessage!,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.schedule_rounded),
                  title: Text(
                    _pick(
                      lang,
                      en: 'Reminder Time',
                      bn: 'রিমাইন্ডার সময়',
                      hi: 'रिमाइंडर समय',
                    ),
                  ),
                  trailing: Text(
                    _fmtTime(prefs.notificationHour, prefs.notificationMinute),
                    style: theme.textTheme.titleSmall,
                  ),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(
                        hour: prefs.notificationHour,
                        minute: prefs.notificationMinute,
                      ),
                    );
                    if (picked != null) {
                      await notifCtrl.updateReminderTime(
                        hour: picked.hour,
                        minute: picked.minute,
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Quiet hours
          TechHubCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: prefs.quietHoursEnabled,
                  onChanged: (enabled) => notifCtrl.updateQuietHours(
                    enabled: enabled,
                    startHour: prefs.quietStartHour,
                    startMinute: prefs.quietStartMinute,
                    endHour: prefs.quietEndHour,
                    endMinute: prefs.quietEndMinute,
                  ),
                  title: Text(
                    _pick(
                      lang,
                      en: 'Quiet Hours',
                      bn: 'নীরব সময় (Quiet Hours)',
                      hi: 'शांत समय (Quiet Hours)',
                    ),
                  ),
                  subtitle: Text(
                    _pick(
                      lang,
                      en: 'Reminders falling inside quiet hours automatically shift to the end time.',
                      bn: 'নীরব সময়ের মধ্যে পড়া রিমাইন্ডার স্বয়ংক্রিয়ভাবে শেষ সময়ে পাঠানো হবে।',
                      hi: 'शांत समय में पड़ने वाला रिमाइंडर स्वतः समाप्ति समय पर भेज दिया जाएगा।',
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                if (prefs.quietHoursEnabled)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay(
                                hour: prefs.quietStartHour,
                                minute: prefs.quietStartMinute,
                              ),
                            );
                            if (picked != null) {
                              await notifCtrl.updateQuietHours(
                                enabled: true,
                                startHour: picked.hour,
                                startMinute: picked.minute,
                                endHour: prefs.quietEndHour,
                                endMinute: prefs.quietEndMinute,
                              );
                            }
                          },
                          child: Text(
                            '${_pick(lang, en: 'From', bn: 'শুরু', hi: 'से')} ${_fmtTime(prefs.quietStartHour, prefs.quietStartMinute)}',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay(
                                hour: prefs.quietEndHour,
                                minute: prefs.quietEndMinute,
                              ),
                            );
                            if (picked != null) {
                              await notifCtrl.updateQuietHours(
                                enabled: true,
                                startHour: prefs.quietStartHour,
                                startMinute: prefs.quietStartMinute,
                                endHour: picked.hour,
                                endMinute: picked.minute,
                              );
                            }
                          },
                          child: Text(
                            '${_pick(lang, en: 'Until', bn: 'শেষ', hi: 'तक')} ${_fmtTime(prefs.quietEndHour, prefs.quietEndMinute)}',
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Language & Categories
          TechHubCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _pick(
                    lang,
                    en: 'Preferred Language',
                    bn: 'পছন্দের ভাষা',
                    hi: 'पसंदीदा भाषा',
                  ),
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  children: [
                    for (final option in QuoteLanguage.values)
                      ChoiceChip(
                        label: Text(option.nativeLabel),
                        selected: prefs.selectedLanguage == option,
                        onSelected: (_) => prefsCtrl.setLanguage(option),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  _pick(
                    lang,
                    en: 'Preferred Categories',
                    bn: 'পছন্দের বিভাগ',
                    hi: 'पसंदीदा श्रेणियाँ',
                  ),
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final cat in QuoteCategorySlug.values)
                      FilterChip(
                        label: Text(cat.defaultLabel),
                        selected: prefs.selectedCategories.contains(cat.slug),
                        onSelected: (_) => prefsCtrl.toggleCategory(cat.slug),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
