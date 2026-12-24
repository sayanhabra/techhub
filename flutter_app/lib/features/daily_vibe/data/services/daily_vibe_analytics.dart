/// Privacy-conscious DailyVibe engagement, notification & monetization events.
/// Never carries quote text, search queries, private prompts, gallery paths, or PII.
enum DailyVibeAnalyticsEvent {
  dailyVibeOpened('daily_vibe_opened'),
  quoteViewed('daily_vibe_quote_viewed'),
  categorySelected('daily_vibe_category_selected'),
  quoteFavorited('daily_vibe_quote_favorited'),
  quoteCopied('daily_vibe_quote_copied'),
  quoteShared('daily_vibe_quote_shared'),
  designCreated('daily_vibe_design_created'),
  notificationOptIn('daily_vibe_notification_opt_in'),
  notificationOptOut('daily_vibe_notification_opt_out'),
  notificationOpen('daily_vibe_notification_open'),
  reminderPreferenceChanged('daily_vibe_reminder_pref_changed'),
  premiumTemplateViewed('daily_vibe_premium_template_viewed'),
  premiumFeatureSelected('daily_vibe_premium_feature_selected'),
  upgradeFlowOpened('daily_vibe_upgrade_flow_opened'),
  templateApplied('daily_vibe_template_applied'),
  exportCompleted('daily_vibe_export_completed'),
  aiGenerationRequested('daily_vibe_ai_generation_requested');

  const DailyVibeAnalyticsEvent(this.eventName);

  final String eventName;
}

/// Abstraction for future analytics integration (zero SDK lock-in in MVP).
abstract interface class DailyVibeAnalyticsService {
  void record(
    DailyVibeAnalyticsEvent event, {
    Map<String, Object> safeAttributes = const {},
  });
}

/// No-op default used because no third-party analytics SDK is installed.
class NoOpDailyVibeAnalyticsService implements DailyVibeAnalyticsService {
  const NoOpDailyVibeAnalyticsService();

  @override
  void record(
    DailyVibeAnalyticsEvent event, {
    Map<String, Object> safeAttributes = const {},
  }) {
    // Intentionally no-op until an approved privacy-safe analytics backend exists.
  }
}
