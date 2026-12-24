import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:techhub_app/features/daily_vibe/data/services/daily_vibe_analytics.dart';
import 'package:techhub_app/features/daily_vibe/data/services/daily_vibe_notification_service.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_design_entity.dart';
import 'package:techhub_app/features/daily_vibe/presentation/providers/daily_vibe_providers.dart';

final dailyVibeNotificationSchedulerProvider =
    Provider<DailyVibeNotificationScheduler>((ref) {
      return const UnavailableDailyVibeNotificationScheduler();
    });

final dailyVibeAnalyticsServiceProvider = Provider<DailyVibeAnalyticsService>((
  ref,
) {
  return const NoOpDailyVibeAnalyticsService();
});

@immutable
class DailyVibeNotificationState {
  const DailyVibeNotificationState({
    this.permissionStatus = DailyVibePermissionStatus.unknown,
    this.nextScheduledLocal,
    this.lastTimeZoneOffsetMinutes,
    this.errorMessage,
    this.isBusy = false,
  });

  final DailyVibePermissionStatus permissionStatus;
  final DateTime? nextScheduledLocal;
  final int? lastTimeZoneOffsetMinutes;
  final String? errorMessage;
  final bool isBusy;

  DailyVibeNotificationState copyWith({
    DailyVibePermissionStatus? permissionStatus,
    DateTime? nextScheduledLocal,
    bool clearNextScheduled = false,
    int? lastTimeZoneOffsetMinutes,
    String? errorMessage,
    bool clearError = false,
    bool? isBusy,
  }) {
    return DailyVibeNotificationState(
      permissionStatus: permissionStatus ?? this.permissionStatus,
      nextScheduledLocal: clearNextScheduled
          ? null
          : (nextScheduledLocal ?? this.nextScheduledLocal),
      lastTimeZoneOffsetMinutes:
          lastTimeZoneOffsetMinutes ?? this.lastTimeZoneOffsetMinutes,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isBusy: isBusy ?? this.isBusy,
    );
  }
}

/// Manages local daily reminder permissions, scheduling, quiet hours,
/// timezone change rescheduling, opt-out cancellation, and deep-link parsing.
class DailyVibeNotificationController
    extends Notifier<DailyVibeNotificationState> {
  @override
  DailyVibeNotificationState build() {
    Future.microtask(refreshStatus);
    return DailyVibeNotificationState(
      lastTimeZoneOffsetMinutes: DateTime.now().timeZoneOffset.inMinutes,
    );
  }

  Future<void> refreshStatus() async {
    final scheduler = ref.read(dailyVibeNotificationSchedulerProvider);
    final status = await scheduler.getPermissionStatus();
    if (!ref.mounted) return;
    final prefs = ref.read(dailyVibePreferencesProvider);
    final prevOffset = state.lastTimeZoneOffsetMinutes;
    final nowOffset = DateTime.now().timeZoneOffset.inMinutes;
    state = state.copyWith(
      permissionStatus: status,
      nextScheduledLocal:
          prefs.dailyNotificationEnabled && scheduler.isPluginAvailable
          ? DailyVibeScheduleCalculator.computeNextReminderTime(prefs: prefs)
          : null,
      clearNextScheduled:
          !prefs.dailyNotificationEnabled || !scheduler.isPluginAvailable,
      lastTimeZoneOffsetMinutes: nowOffset,
    );

    // Reschedule automatically if the device timezone offset changed while enabled.
    if (prefs.dailyNotificationEnabled &&
        scheduler.isPluginAvailable &&
        prevOffset != null &&
        prevOffset != nowOffset) {
      await _reschedule(prefs);
    }
  }

  /// Called ONLY when the user explicitly toggles the daily reminder switch.
  Future<void> setEnabled(bool enabled) async {
    final prefsCtrl = ref.read(dailyVibePreferencesProvider.notifier);
    final prefs = ref.read(dailyVibePreferencesProvider);
    final scheduler = ref.read(dailyVibeNotificationSchedulerProvider);
    final analytics = ref.read(dailyVibeAnalyticsServiceProvider);

    state = state.copyWith(isBusy: true, clearError: true);
    try {
      if (!enabled) {
        await scheduler.cancelDailyReminder();
        await prefsCtrl.setNotificationSchedule(
          enabled: false,
          hour: prefs.notificationHour,
          minute: prefs.notificationMinute,
        );
        analytics.record(DailyVibeAnalyticsEvent.notificationOptOut);
        if (!ref.mounted) return;
        state = state.copyWith(
          isBusy: false,
          clearNextScheduled: true,
          clearError: true,
        );
        return;
      }

      // User explicitly opted in: request Android 13+ notification permission.
      final permission = await scheduler.requestPermission();
      if (!ref.mounted) return;

      if (permission != DailyVibePermissionStatus.granted) {
        await prefsCtrl.setNotificationSchedule(
          enabled: false,
          hour: prefs.notificationHour,
          minute: prefs.notificationMinute,
        );
        state = state.copyWith(
          isBusy: false,
          permissionStatus: permission,
          clearNextScheduled: true,
          errorMessage:
              permission == DailyVibePermissionStatus.pluginUnavailable
              ? UnavailableDailyVibeNotificationScheduler.unavailableReason
              : 'Notification permission was denied.',
        );
        return;
      }

      final nextPrefs = prefs.copyWith(dailyNotificationEnabled: true);
      await prefsCtrl.savePreferences(nextPrefs);
      analytics.record(
        DailyVibeAnalyticsEvent.notificationOptIn,
        safeAttributes: {'lang': nextPrefs.selectedLanguage.code},
      );
      await _reschedule(nextPrefs);
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isBusy: false);
      }
    }
  }

  Future<void> updateReminderTime({
    required int hour,
    required int minute,
  }) async {
    final prefs = ref.read(dailyVibePreferencesProvider);
    final next = prefs.copyWith(
      notificationHour: hour,
      notificationMinute: minute,
    );
    await ref.read(dailyVibePreferencesProvider.notifier).savePreferences(next);
    ref
        .read(dailyVibeAnalyticsServiceProvider)
        .record(DailyVibeAnalyticsEvent.reminderPreferenceChanged);
    if (next.dailyNotificationEnabled) {
      await _reschedule(next);
    }
  }

  Future<void> updateQuietHours({
    required bool enabled,
    required int startHour,
    required int startMinute,
    required int endHour,
    required int endMinute,
  }) async {
    final prefs = ref.read(dailyVibePreferencesProvider);
    final next = prefs.copyWith(
      quietHoursEnabled: enabled,
      quietStartHour: startHour,
      quietStartMinute: startMinute,
      quietEndHour: endHour,
      quietEndMinute: endMinute,
    );
    await ref.read(dailyVibePreferencesProvider.notifier).savePreferences(next);
    ref
        .read(dailyVibeAnalyticsServiceProvider)
        .record(DailyVibeAnalyticsEvent.reminderPreferenceChanged);
    if (next.dailyNotificationEnabled) {
      await _reschedule(next);
    }
  }

  Future<void> _reschedule(QuotePreferences prefs) async {
    final scheduler = ref.read(dailyVibeNotificationSchedulerProvider);
    final localDs = ref.read(dailyVibeLocalDatasourceProvider);
    final cachedFeed = await localDs.readCachedFeed(
      prefs.selectedLanguage,
      prefs.selectedCategories.length == 1
          ? prefs.selectedCategories.first
          : null,
    );
    final content = DailyVibeNotificationContentBuilder.build(
      prefs: prefs,
      cachedQuotes: cachedFeed?.items ?? const [],
    );
    final result = await scheduler.scheduleDailyReminder(
      prefs: prefs,
      content: content,
    );
    if (!ref.mounted) return;
    if (result.scheduled) {
      state = state.copyWith(
        nextScheduledLocal:
            result.nextFireLocal ??
            DailyVibeScheduleCalculator.computeNextReminderTime(prefs: prefs),
        clearError: true,
      );
    } else {
      state = state.copyWith(
        clearNextScheduled: true,
        errorMessage: result.errorMessage,
      );
    }
  }

  /// Resolves a cold-start or background notification tap into a validated
  /// internal DailyVibe route and records a privacy-safe open event.
  String? resolveNotificationRoute(String? rawPayload) {
    final parsed = DailyVibeNotificationPayload.tryParse(rawPayload);
    if (parsed == null) return null;
    ref
        .read(dailyVibeAnalyticsServiceProvider)
        .record(DailyVibeAnalyticsEvent.notificationOpen);
    return parsed.route;
  }
}

final dailyVibeNotificationControllerProvider =
    NotifierProvider<
      DailyVibeNotificationController,
      DailyVibeNotificationState
    >(DailyVibeNotificationController.new);
