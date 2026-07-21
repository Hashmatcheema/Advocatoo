import 'package:intl/intl.dart';

import 'notification_service.dart';
import 'theme_service.dart';

/// Per-hearing reminders.
///
/// Lawyers protect dates, not generic "events". This schedules one or more
/// reminders before a hearing (same-day morning, 1 day, 3 days, 1 week, or a
/// custom number of days), with case-specific copy, using deterministic
/// notification ids so re-saving or deleting a hearing never leaves stale or
/// duplicate notifications.
///
/// Chosen offsets are persisted in [ThemeService] (SharedPreferences), keyed by
/// hearing id — consistent with the app's other notification settings and
/// reversible without a database migration. Reminders fire at the user's
/// configured reminder time (default 07:00).
class HearingReminderService {
  HearingReminderService._();
  static final HearingReminderService instance = HearingReminderService._();

  /// Day-offset presets surfaced in the picker. 0 = same-day morning.
  static const List<int> presets = [0, 1, 3, 7];

  /// Default selection for a brand-new hearing: morning-of + the day before.
  static const Set<int> defaultOffsets = {0, 1};

  /// Notification-id band reserved for per-hearing reminders. The daily
  /// summary uses ids 1..6, so this stays well clear.
  static const int _idBase = 100000;
  static const int _slotsPerHearing = 8;

  static String presetLabel(int days) {
    switch (days) {
      case 0:
        return 'Same-day morning';
      case 1:
        return '1 day before';
      case 3:
        return '3 days before';
      case 7:
        return '1 week before';
      default:
        return '$days day${days == 1 ? '' : 's'} before';
    }
  }

  int _idFor(int hearingId, int slot) =>
      _idBase + hearingId * _slotsPerHearing + slot;

  /// Load the saved reminder offsets for a hearing (empty when none set).
  Future<Set<int>> offsetsFor(int hearingId) =>
      ThemeService.instance.getHearingReminderOffsets(hearingId);

  /// Persist + (re)schedule reminders for a hearing. Cancels any previous
  /// reminders for the same hearing first, so editing the date/time/offsets is
  /// always clean and duplicate-free.
  Future<void> applyForHearing({
    required int hearingId,
    required String caseTitle,
    String? courtName,
    String? purpose,
    required String isoDate,
    String? time24h,
    required Set<int> offsets,
  }) async {
    await ThemeService.instance.setHearingReminderOffsets(hearingId, offsets);
    await _cancelSlots(hearingId);

    if (offsets.isEmpty) return;

    final date = DateTime.tryParse(isoDate);
    if (date == null) return;

    final hour = await ThemeService.instance.getReminderHour();
    final minute = await ThemeService.instance.getReminderMinute();

    // Best-effort permission (Android 13+); scheduling no-ops if denied.
    try {
      await NotificationService.instance.requestPermission();
    } catch (_) {}

    final sorted = offsets.toList()..sort();
    for (
      var slot = 0;
      slot < sorted.length && slot < _slotsPerHearing;
      slot++
    ) {
      final days = sorted[slot];
      final fireDate = DateTime(
        date.year,
        date.month,
        date.day,
      ).subtract(Duration(days: days)).copyWithTime(hour, minute);

      final copy = _buildCopy(
        days: days,
        caseTitle: caseTitle,
        courtName: courtName,
        purpose: purpose,
        time24h: time24h,
        isoDate: isoDate,
      );

      await NotificationService.instance.scheduleAt(
        id: _idFor(hearingId, slot),
        title: copy.$1,
        body: copy.$2,
        when: fireDate,
      );
    }
  }

  /// Cancel reminders for a hearing and forget its saved offsets.
  /// Call when a hearing is deleted.
  Future<void> cancelForHearing(int hearingId) async {
    await _cancelSlots(hearingId);
    await ThemeService.instance.removeHearingReminderOffsets(hearingId);
  }

  Future<void> _cancelSlots(int hearingId) async {
    for (var slot = 0; slot < _slotsPerHearing; slot++) {
      await NotificationService.instance.cancel(_idFor(hearingId, slot));
    }
  }

  /// Returns (title, body) tuned to how far out the hearing is.
  (String, String) _buildCopy({
    required int days,
    required String caseTitle,
    String? courtName,
    String? purpose,
    String? time24h,
    required String isoDate,
  }) {
    final court = (courtName != null && courtName.isNotEmpty)
        ? courtName
        : null;
    final stage = (purpose != null && purpose.isNotEmpty) ? purpose : null;
    final time = _formatTime(time24h);

    final lines = <String>['Case: $caseTitle'];
    if (court != null) lines.add('Court: $court');

    String title;
    if (days <= 0) {
      title = 'Hearing today';
      if (time != null) lines.add('Time: $time');
      if (stage != null) lines.add('Purpose: $stage');
      lines.add('Check cause list and arrive early.');
    } else if (days == 1) {
      title = 'Hearing tomorrow';
      if (stage != null) lines.add('Purpose: $stage');
      if (time != null) lines.add('Time: $time');
      lines.add('Prepare file, diary, and client update.');
    } else {
      title = 'Hearing in $days days';
      lines.add('Date: ${_formatDate(isoDate)}');
      if (stage != null) lines.add('Purpose: $stage');
      lines.add('Prepare and confirm with your client.');
    }

    return (title, lines.join('\n'));
  }

  String? _formatTime(String? time24h) {
    if (time24h == null || time24h.isEmpty) return null;
    final parts = time24h.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    final period = h >= 12 ? 'PM' : 'AM';
    var h12 = h % 12;
    if (h12 == 0) h12 = 12;
    return '$h12:${m.toString().padLeft(2, '0')} $period';
  }

  String _formatDate(String isoDate) {
    final d = DateTime.tryParse(isoDate);
    if (d == null) return isoDate;
    return DateFormat('dd MMM yyyy').format(d);
  }
}

extension _TimeOnDate on DateTime {
  DateTime copyWithTime(int hour, int minute) =>
      DateTime(year, month, day, hour, minute);
}
