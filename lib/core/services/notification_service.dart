import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'package:noova_finance/l10n/app_localizations.dart';

/// Localized, plugin-free notification payload (channel + visible texts).
///
/// Built from the injected [AppLocalizations] so the text can be unit-tested
/// offline (SC-007) without touching the platform channel. The domain service
/// stays free of `BuildContext` (ADR-010 §3.4): callers pass the catalog in.
class NotificationContent {
  final String channelId;
  final String channelName;
  final String channelDescription;
  final String title;
  final String body;

  const NotificationContent({
    required this.channelId,
    required this.channelName,
    required this.channelDescription,
    required this.title,
    required this.body,
  });
}

/// Local notifications wrapper (budget alerts + registration reminders).
/// Fully offline: notifications are scheduled locally, no push service.
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _plugin.initialize(settings);
    _initialized = true;
  }

  /// Ask the OS for notification permission (best-effort).
  static Future<bool> requestPermission() async {
    if (!_initialized) await init();
    try {
      final impl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await impl?.requestNotificationsPermission();
      return granted ?? true;
    } catch (_) {
      return false;
    }
  }

  // --- Localized content builders (injected catalog) ---------------------

  /// Budget-alert notification: shows the caller-supplied (already localized)
  /// [title]/[body] with a localized channel description.
  static NotificationContent budgetContent({
    required AppLocalizations l10n,
    required String title,
    required String body,
  }) =>
      NotificationContent(
        channelId: 'noova_channel',
        channelName: 'Noova Finance',
        channelDescription: l10n.notifChannelBudgetDesc,
        title: title,
        body: body,
      );

  /// Daily registration reminder (channel + visible body from the catalog).
  static NotificationContent dailyReminderContent(AppLocalizations l10n) =>
      NotificationContent(
        channelId: 'noova_reminder',
        channelName: l10n.notifDailyChannelName,
        channelDescription: l10n.notifDailyChannelDesc,
        title: 'Noova Finance',
        body: l10n.notifDailyBody,
      );

  /// Monthly fund-installment reminder channel + caller-supplied texts.
  static NotificationContent monthlyReminderContent({
    required AppLocalizations l10n,
    required String title,
    required String body,
  }) =>
      NotificationContent(
        channelId: 'noova_nav',
        channelName: l10n.notifMonthlyChannelName,
        channelDescription: l10n.notifMonthlyChannelDesc,
        title: title,
        body: body,
      );

  /// Bill/subscription reminder channel + caller-supplied texts.
  static NotificationContent billReminderContent({
    required AppLocalizations l10n,
    required String title,
    required String body,
  }) =>
      NotificationContent(
        channelId: 'noova_bills',
        channelName: l10n.notifBillsChannelName,
        channelDescription: l10n.notifBillsChannelDesc,
        title: title,
        body: body,
      );

  // --- Scheduling --------------------------------------------------------

  /// Show an immediate notification.
  static Future<void> show({
    required int id,
    required String title,
    required String body,
    required AppLocalizations l10n,
  }) async {
    if (!_initialized) await init();
    final content = budgetContent(l10n: l10n, title: title, body: body);
    final androidDetails = AndroidNotificationDetails(
      content.channelId,
      content.channelName,
      channelDescription: content.channelDescription,
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    await _plugin.show(id, content.title, content.body, details);
  }

  /// Schedule a daily reminder at [hour]:[minute].
  static Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    required AppLocalizations l10n,
  }) async {
    if (!_initialized) await init();
    await _plugin.cancelAll();
    final now = DateTime.now();
    var scheduled = DateTime(now.year, now.month, now.day, hour, minute);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    final content = dailyReminderContent(l10n);
    final androidDetails = AndroidNotificationDetails(
      content.channelId,
      content.channelName,
      channelDescription: content.channelDescription,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    const iosDetails = DarwinNotificationDetails();
    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    await _plugin.zonedSchedule(
      1000,
      content.title,
      content.body,
      tz.TZDateTime.from(scheduled, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // repeats daily
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Schedule a repeating monthly reminder on [day] at [hour]:[minute].
  static Future<void> scheduleMonthlyReminder({
    required int id,
    required int day,
    required int hour,
    required int minute,
    required String title,
    required String body,
    required AppLocalizations l10n,
  }) async {
    if (!_initialized) await init();
    final now = DateTime.now();
    var scheduled = DateTime(now.year, now.month, day, hour, minute);
    if (!scheduled.isAfter(now)) {
      scheduled = DateTime(now.year, now.month + 1, day, hour, minute);
    }
    final content =
        monthlyReminderContent(l10n: l10n, title: title, body: body);
    final androidDetails = AndroidNotificationDetails(
      content.channelId,
      content.channelName,
      channelDescription: content.channelDescription,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    const iosDetails = DarwinNotificationDetails();
    final details =
        NotificationDetails(android: androidDetails, iOS: iosDetails);
    await _plugin.zonedSchedule(
      id,
      content.title,
      content.body,
      tz.TZDateTime.from(scheduled, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfMonthAndTime,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Cancel all scheduled reminders.
  static Future<void> cancelReminders() async {
    await _plugin.cancel(1000);
  }

  /// Schedule a single bill/subscription reminder at [when] (unique [id]).
  static Future<void> scheduleBillReminder({
    required int id,
    required DateTime when,
    required String title,
    required String body,
    required AppLocalizations l10n,
  }) async {
    if (!_initialized) await init();
    if (!when.isAfter(DateTime.now())) return;
    final content = billReminderContent(l10n: l10n, title: title, body: body);
    final androidDetails = AndroidNotificationDetails(
      content.channelId,
      content.channelName,
      channelDescription: content.channelDescription,
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    final details =
        NotificationDetails(android: androidDetails, iOS: iosDetails);
    await _plugin.zonedSchedule(
      id,
      content.title,
      content.body,
      tz.TZDateTime.from(when, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
