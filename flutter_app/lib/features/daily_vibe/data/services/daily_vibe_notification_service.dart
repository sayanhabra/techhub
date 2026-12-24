import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:techhub_app/core/routing/app_routes.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_design_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/entities/quote_entity.dart';
import 'package:techhub_app/features/daily_vibe/domain/enums/daily_vibe_enums.dart';

/// Platform notification permission state (Android 13+ POST_NOTIFICATIONS aware).
enum DailyVibePermissionStatus {
  unknown,
  granted,
  denied,
  permanentlyDenied,
  pluginUnavailable,
}

/// Safe, structured deep-link payload stored with a scheduled DailyVibe reminder.
@immutable
class DailyVibeNotificationPayload {
  const DailyVibeNotificationPayload({
    this.quoteId,
    required this.languageCode,
    required this.route,
  });

  final String? quoteId;
  final String languageCode;
  final String route;

  String toRawJson() => jsonEncode({
    'source': 'daily_vibe',
    if (quoteId != null && quoteId!.isNotEmpty) 'quote_id': quoteId,
    'language': languageCode,
    'route': route,
  });

  static DailyVibeNotificationPayload? tryParse(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map || decoded['source'] != 'daily_vibe') return null;
      final qId = decoded['quote_id'] as String?;
      final lang = decoded['language'] as String? ?? 'en';
      // Restrict navigation strictly to internal DailyVibe paths.
      final route = (qId != null && qId.trim().isNotEmpty)
          ? AppRoutes.dailyVibeQuoteDetailPath(qId.trim())
          : AppRoutes.dailyVibe;
      return DailyVibeNotificationPayload(
        quoteId: qId,
        languageCode: lang,
        route: route,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Rendered local notification content using approved cached quotes only.
@immutable
class DailyVibeNotificationContent {
  const DailyVibeNotificationContent({
    required this.title,
    required this.body,
    required this.payload,
  });

  final String title;
  final String body;
  final DailyVibeNotificationPayload payload;
}

/// Pure-Dart scheduler math guaranteeing at most one reminder per day and
/// honoring overnight or daytime quiet hours without exact-alarm permissions.
abstract final class DailyVibeScheduleCalculator {
  static const String channelId = 'daily_vibe_reminders';
  static const String channelName = 'DailyVibe Daily Quote';
  static const int dailyReminderNotificationId = 130401;

  static int _minutesOfDay(int hour, int minute) => hour * 60 + minute;

  static bool isInsideQuietHours(
    QuotePreferences prefs, {
    required int hour,
    required int minute,
  }) {
    if (!prefs.quietHoursEnabled) return false;
    final target = _minutesOfDay(hour, minute);
    final start = _minutesOfDay(prefs.quietStartHour, prefs.quietStartMinute);
    final end = _minutesOfDay(prefs.quietEndHour, prefs.quietEndMinute);
    if (start == end) return false;
    if (start < end) {
      return target >= start && target < end;
    }
    // Overnight window (e.g. 22:00 -> 07:00)
    return target >= start || target < end;
  }

  /// Computes the next local [DateTime] for the single daily reminder.
  static DateTime computeNextReminderTime({
    required QuotePreferences prefs,
    DateTime? nowLocal,
  }) {
    final now = nowLocal ?? DateTime.now();
    var targetHour = prefs.notificationHour;
    var targetMinute = prefs.notificationMinute;

    if (isInsideQuietHours(prefs, hour: targetHour, minute: targetMinute)) {
      targetHour = prefs.quietEndHour;
      targetMinute = prefs.quietEndMinute;
    }

    var candidate = DateTime(
      now.year,
      now.month,
      now.day,
      targetHour,
      targetMinute,
    );
    if (!candidate.isAfter(now)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }
}

/// Builds calm, non-manipulative reminder content from locally cached, approved
/// quotes only. Never triggers AI generation during notification delivery.
abstract final class DailyVibeNotificationContentBuilder {
  static DailyVibeNotificationContent build({
    required QuotePreferences prefs,
    required List<Quote> cachedQuotes,
  }) {
    final approved = cachedQuotes
        .where(
          (q) =>
              q.publicationStatus == QuotePublicationStatus.published &&
              q.language == prefs.selectedLanguage &&
              q.text.trim().isNotEmpty,
        )
        .toList(growable: false);

    final preferred = prefs.selectedCategories.isEmpty
        ? approved
        : approved
              .where((q) => prefs.selectedCategories.contains(q.categorySlug))
              .toList(growable: false);

    final pool = preferred.isNotEmpty ? preferred : approved;
    final title = switch (prefs.selectedLanguage) {
      QuoteLanguage.bn => 'আজকের DailyVibe উক্তি',
      QuoteLanguage.hi => 'आज का DailyVibe विचार',
      QuoteLanguage.en => "Today's DailyVibe Quote",
    };

    if (pool.isNotEmpty) {
      final todayKey = DateTime.now().toIso8601String().substring(0, 10);
      final idx = todayKey.hashCode.abs() % pool.length;
      final quote = pool[idx];
      return DailyVibeNotificationContent(
        title: title,
        body: quote.text.trim(),
        payload: DailyVibeNotificationPayload(
          quoteId: quote.id,
          languageCode: prefs.selectedLanguage.code,
          route: AppRoutes.dailyVibeQuoteDetailPath(quote.id),
        ),
      );
    }

    final fallbackBody = switch (prefs.selectedLanguage) {
      QuoteLanguage.bn => 'একটু থেমে আজকের শান্ত অনুপ্রেরণামূলক উক্তিটি পড়ুন।',
      QuoteLanguage.hi => 'एक पल रुकें और आज का शांत प्रेरक विचार पढ़ें।',
      QuoteLanguage.en => 'Take a quiet moment to read today’s reflection.',
    };
    return DailyVibeNotificationContent(
      title: title,
      body: fallbackBody,
      payload: DailyVibeNotificationPayload(
        languageCode: prefs.selectedLanguage.code,
        route: AppRoutes.dailyVibe,
      ),
    );
  }
}

/// Result envelope for notification scheduling operations.
@immutable
class NotificationScheduleResult {
  const NotificationScheduleResult({
    required this.scheduled,
    this.nextFireLocal,
    this.errorMessage,
  });

  final bool scheduled;
  final DateTime? nextFireLocal;
  final String? errorMessage;
}

/// Platform scheduler contract designed for drop-in `flutter_local_notifications`
/// + `timezone` integration without exact-alarm permissions.
abstract interface class DailyVibeNotificationScheduler {
  bool get isPluginAvailable;

  Future<DailyVibePermissionStatus> getPermissionStatus();

  /// Must ONLY be called when the user explicitly enables daily reminders.
  Future<DailyVibePermissionStatus> requestPermission();

  Future<NotificationScheduleResult> scheduleDailyReminder({
    required QuotePreferences prefs,
    required DailyVibeNotificationContent content,
  });

  Future<void> cancelDailyReminder();

  /// Returns payload if the app was cold-launched by tapping a reminder.
  Future<String?> getLaunchPayload();
}

/// Honest default used because `flutter_local_notifications` and `timezone`
/// are not yet installed in `pubspec.yaml`.
class UnavailableDailyVibeNotificationScheduler
    implements DailyVibeNotificationScheduler {
  const UnavailableDailyVibeNotificationScheduler();

  static const String unavailableReason =
      'Local OS notification scheduling requires adding '
      '`flutter_local_notifications` and `timezone` to pubspec.yaml. '
      'Your preferences are saved locally and ready for activation.';

  @override
  bool get isPluginAvailable => false;

  @override
  Future<DailyVibePermissionStatus> getPermissionStatus() async =>
      DailyVibePermissionStatus.pluginUnavailable;

  @override
  Future<DailyVibePermissionStatus> requestPermission() async =>
      DailyVibePermissionStatus.pluginUnavailable;

  @override
  Future<NotificationScheduleResult> scheduleDailyReminder({
    required QuotePreferences prefs,
    required DailyVibeNotificationContent content,
  }) async {
    return const NotificationScheduleResult(
      scheduled: false,
      errorMessage: unavailableReason,
    );
  }

  @override
  Future<void> cancelDailyReminder() async {}

  @override
  Future<String?> getLaunchPayload() async => null;
}
