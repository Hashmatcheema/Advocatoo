import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform;
import 'package:flutter/material.dart' show TargetPlatform;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;

import '../database/app_database.dart';
import '../utils/constants.dart';

/// Snapshot of whether reminders can actually fire on this device.
/// Surfaced in Settings so scheduling failures are never silent.
class ReminderHealth {
  const ReminderHealth({
    required this.notificationsGranted,
    required this.exactAlarmsGranted,
  });

  final bool notificationsGranted;
  final bool exactAlarmsGranted;

  bool get ok => notificationsGranted && exactAlarmsGranted;
}

/// Schedules daily reminder at 07:00 (Mon–Sat) with next 7 days' hearings.
/// Requires [NotificationService.init] and [NotificationService.scheduleDailyReminders] after DB is ready.
class NotificationService {
  NotificationService._();

  static final NotificationService _instance = NotificationService._();
  static NotificationService get instance => _instance;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int _reminderId = 1;
  static const String _channelId = 'advocato_reminders';
  static const String _channelName = 'Hearing Reminders';

  bool _initialized = false;

  /// Call once after WidgetsFlutterBinding and before scheduling.
  Future<void> init() async {
    if (kIsWeb) return;
    if (_initialized) return;

    tz_data.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Karachi'));
    } catch (_) {
      // Fallback to local if Asia/Karachi not found
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: false,
    );
    const initSettings = InitializationSettings(android: android, iOS: ios);
    await _plugin.initialize(settings: initSettings);
    _initialized = true;
  }

  /// Request notification permission (Android 13+). Call on first launch or when enabling in settings.
  Future<bool> requestPermission() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return true;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return false;
    final granted = await android.requestNotificationsPermission();
    return granted ?? false;
  }

  /// Ask the user to allow exact alarms (Android 12+ system screen).
  Future<void> requestExactAlarmsPermission() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    try {
      await android?.requestExactAlarmsPermission();
    } catch (_) {}
  }

  /// Current permission state for reminders. Non-Android platforms report
  /// healthy — the limits there are handled by the OS prompt at init.
  Future<ReminderHealth> checkHealth() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const ReminderHealth(
        notificationsGranted: true,
        exactAlarmsGranted: true,
      );
    }
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) {
      return const ReminderHealth(
        notificationsGranted: false,
        exactAlarmsGranted: false,
      );
    }
    bool notifications = false;
    bool exact = false;
    try {
      notifications = await android.areNotificationsEnabled() ?? false;
    } catch (_) {}
    try {
      exact = await android.canScheduleExactNotifications() ?? false;
    } catch (_) {}
    return ReminderHealth(
      notificationsGranted: notifications,
      exactAlarmsGranted: exact,
    );
  }

  /// zonedSchedule with graceful degradation: when exact alarms are blocked
  /// (Android 12+ setting, OEM battery savers) fall back to an inexact alarm
  /// instead of silently dropping the reminder.
  Future<void> _zonedScheduleWithFallback({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails details,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } catch (_) {
      try {
        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: scheduledDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } catch (_) {
        // Both modes failed (permission fully revoked); Settings' health row
        // is the user-visible signal for this state.
      }
    }
  }

  /// Cancel all pending reminders.
  Future<void> cancelAll() async {
    if (kIsWeb) return;
    await _plugin.cancelAllPendingNotifications();
  }

  /// Cancel a single scheduled notification by id.
  Future<void> cancel(int id) async {
    if (kIsWeb || !_initialized) return;
    try {
      await _plugin.cancel(id: id);
    } catch (_) {}
  }

  /// Schedule a one-off notification at an absolute local [when].
  ///
  /// No-ops on web, when uninitialised, or when [when] is in the past. Used by
  /// [HearingReminderService] for per-hearing reminders; safe to call freely.
  Future<void> scheduleAt({
    required int id,
    required String title,
    required String body,
    required DateTime when,
  }) async {
    if (kIsWeb || !_initialized) return;

    final scheduledDate = tz.TZDateTime(
      tz.local,
      when.year,
      when.month,
      when.day,
      when.hour,
      when.minute,
    );
    if (!scheduledDate.isAfter(tz.TZDateTime.now(tz.local))) return;

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Hearing reminders',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _zonedScheduleWithFallback(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      details: details,
    );
  }

  /// Show an immediate notification (court-sync change alerts).
  Future<void> showNow({
    required int id,
    required String title,
    required String body,
  }) async {
    if (kIsWeb || !_initialized) return;
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: 'Hearing reminders',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: details,
      );
    } catch (_) {}
  }

  /// Build summary of hearings from [fromIso] to [toIso] (inclusive).
  Future<String> _buildNext7DaysSummary(String fromIso, String toIso) async {
    final db = AppDatabase.instance;
    final hearings = await db.getHearingsFromUntil(fromIso, toIso);
    if (hearings.isEmpty) return 'No hearings in the next 7 days.';
    final buffer = StringBuffer();
    for (final h in hearings) {
      final caseRow = await db.getCaseById(h.caseId);
      final title = caseRow?.title ?? 'Case #${h.caseId}';
      final timeStr = h.hearingTime != null && h.hearingTime!.isNotEmpty
          ? ' ${h.hearingTime}'
          : '';
      buffer.writeln(
        '• $title: ${h.hearingDate}$timeStr${h.purpose != null && h.purpose!.isNotEmpty ? ' — ${h.purpose}' : ''}',
      );
    }
    return buffer.toString().trim();
  }

  /// Schedule daily reminders for the next 6 allowed weekdays.
  /// [hour] and [minute] are the notification time; [excludedDays] are skipped.
  Future<void> scheduleDailyReminders({
    int hour = AppConstants.reminderHour,
    int minute = AppConstants.reminderMinute,
    Set<int> excludedDays = const {DateTime.sunday},
  }) async {
    if (kIsWeb) return;
    if (!_initialized) return;

    await cancelAll();

    final db = AppDatabase.instance;
    final now = tz.TZDateTime.now(tz.local);
    final today = DateTime(now.year, now.month, now.day);

    // Next 6 weekdays (skip excluded days)
    final weekdays = <DateTime>[];
    for (var i = 0; weekdays.length < 6; i++) {
      final d = today.add(Duration(days: i));
      if (excludedDays.contains(d.weekday)) continue;
      weekdays.add(d);
    }

    for (var i = 0; i < weekdays.length; i++) {
      final day = weekdays[i];
      final fromIso =
          '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
      final endDay = day.add(const Duration(days: 6));
      final toIso =
          '${endDay.year}-${endDay.month.toString().padLeft(2, '0')}-${endDay.day.toString().padLeft(2, '0')}';
      final summary = await _buildNext7DaysSummary(fromIso, toIso);

      final scheduledDate = tz.TZDateTime(
        tz.local,
        day.year,
        day.month,
        day.day,
        hour,
        minute,
      );
      // If that time is in the past, skip (shouldn't happen for "next" weekdays, but safe)
      if (scheduledDate.isBefore(now)) continue;

      const androidDetails = AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: 'Daily hearing reminders',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      );
      const iosDetails = DarwinNotificationDetails();
      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _zonedScheduleWithFallback(
        id: _reminderId + i,
        title: 'Advocato Reminder',
        body: summary.length > 200
            ? '${summary.substring(0, 197)}...'
            : summary,
        scheduledDate: scheduledDate,
        details: details,
      );

      await db.insertNotificationHistory(
        NotificationHistoryCompanion.insert(
          triggeredAt: scheduledDate.toUtc().toIso8601String(),
          summary: summary.length > 500
              ? '${summary.substring(0, 497)}...'
              : summary,
        ),
      );
    }
  }
}
