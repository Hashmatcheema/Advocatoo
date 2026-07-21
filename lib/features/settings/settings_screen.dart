import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/settings/app_settings.dart';
import '../../services/notification_service.dart';
import '../../utils/constants.dart';
import 'backup_restore_service.dart';

/// Settings: theme, accessibility, reminders (configurable), date/time format.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const _dateFormats = ['dd/MM/yyyy', 'MM/dd/yyyy', 'yyyy-MM-dd'];
  static const _weekdayLabels = {
    DateTime.monday: 'Mon',
    DateTime.tuesday: 'Tue',
    DateTime.wednesday: 'Wed',
    DateTime.thursday: 'Thu',
    DateTime.friday: 'Fri',
    DateTime.saturday: 'Sat',
    DateTime.sunday: 'Sun',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // ── Theme ──
          _sectionHeader(context, 'Theme'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _PaletteSwatch(color: colorScheme.primary),
                _PaletteSwatch(color: colorScheme.secondary),
                _PaletteSwatch(color: colorScheme.tertiary),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.light,
                  label: Text('Light'),
                  icon: Icon(Icons.light_mode, size: 18),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.dark,
                  label: Text('Dark'),
                  icon: Icon(Icons.dark_mode, size: 18),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.system,
                  label: Text('System'),
                  icon: Icon(Icons.brightness_auto, size: 18),
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (Set<ThemeMode> selected) {
                if (selected.isNotEmpty) {
                  notifier.setThemeMode(selected.first);
                }
              },
            ),
          ),
          SwitchListTile(
            title: const Text('Use system colors'),
            subtitle: const Text(
              'Adapt Advocato’s colors to your phone wallpaper. '
              'Off keeps the navy & gold brand.',
            ),
            value: settings.useDynamicColor,
            onChanged: (value) => notifier.setUseDynamicColor(value),
          ),

          const Divider(),

          // ── Accessibility ──
          _sectionHeader(context, 'Accessibility'),
          SwitchListTile(
            title: const Text('Large Text'),
            subtitle: const Text('Increase text size across the app'),
            value: settings.largeText,
            onChanged: (value) => notifier.setLargeText(value),
          ),

          const Divider(),

          // ── Reminders ──
          _sectionHeader(context, 'Reminders'),
          SwitchListTile(
            title: const Text('Daily reminders'),
            subtitle: Text(
              settings.remindersEnabled
                  ? 'Reminders at ${_formatTime(settings.reminderHour, settings.reminderMinute)}'
                  : 'Reminders off',
            ),
            value: settings.remindersEnabled,
            onChanged: (value) => notifier.setRemindersEnabled(value),
          ),
          if (settings.remindersEnabled) ...[
            const _ReminderHealthTile(),
            ListTile(
              title: const Text('Reminder time'),
              subtitle: Text(
                _formatTime(settings.reminderHour, settings.reminderMinute),
              ),
              trailing: const Icon(Icons.access_time_rounded, size: 20),
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(
                    hour: settings.reminderHour,
                    minute: settings.reminderMinute,
                  ),
                );
                if (picked != null) {
                  notifier.setReminderTime(picked.hour, picked.minute);
                }
              },
            ),
            ListTile(
              title: const Text('Excluded days'),
              subtitle: Text(_excludedDaysLabel(settings.excludedDays)),
              trailing: const Icon(Icons.edit_calendar_rounded, size: 20),
              onTap: () => _showExcludedDaysPicker(
                context,
                settings.excludedDays,
                notifier,
              ),
            ),
          ],

          const Divider(),

          // ── Court Sync ──
          _sectionHeader(context, 'Court Sync'),
          const _AutoSyncTile(),

          const Divider(),

          // ── Date & Time Format ──
          _sectionHeader(context, 'Date & Time Format'),
          ListTile(
            title: const Text('Date format'),
            subtitle: Text(settings.dateFormat),
            trailing: const Icon(Icons.arrow_drop_down),
            onTap: () =>
                _showDateFormatPicker(context, settings.dateFormat, notifier),
          ),
          SwitchListTile(
            title: const Text('24-hour time'),
            subtitle: Text(
              settings.use24hTime
                  ? 'Using 24h format (e.g. 14:30)'
                  : 'Using 12h format (e.g. 2:30 PM)',
            ),
            value: settings.use24hTime,
            onChanged: (value) => notifier.setUse24hTime(value),
          ),
          const Divider(),

          // ── Data ──
          _sectionHeader(context, 'Data Management'),
          ListTile(
            leading: const Icon(Icons.download_rounded),
            title: const Text('Export Backup'),
            subtitle: const Text(
              'Save everything — cases, hearings, documents, photo — as a zip',
            ),
            onTap: () async {
              final service = ref.read(backupRestoreServiceProvider);
              if (kIsWeb) {
                final success = await service.shareBackup();
                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Backup shared successfully!'),
                    ),
                  );
                }
              } else {
                final path = await service.exportBackup();
                if (path != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Backup saved to $path')),
                  );
                }
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.share_rounded),
            title: const Text('Share Backup'),
            subtitle: const Text('Share your backup file via other apps'),
            onTap: () async {
              final success = await ref
                  .read(backupRestoreServiceProvider)
                  .shareBackup();
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Backup shared successfully!')),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.upload_rounded),
            title: const Text('Restore Backup'),
            subtitle: const Text('Import a backup zip (or legacy JSON) file'),
            onTap: () async {
              final success = await ref
                  .read(backupRestoreServiceProvider)
                  .importBackup();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success ? 'Restore successful!' : 'Restore failed.',
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _formatTime(int hour, int minute) {
    final tod = TimeOfDay(hour: hour, minute: minute);
    final h = tod.hourOfPeriod == 0 ? 12 : tod.hourOfPeriod;
    final m = minute.toString().padLeft(2, '0');
    final period = tod.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  String _excludedDaysLabel(Set<int> days) {
    if (days.isEmpty) return 'None';
    return days.map((d) => _weekdayLabels[d] ?? '?').join(', ');
  }

  void _showExcludedDaysPicker(
    BuildContext context,
    Set<int> current,
    AppSettingsNotifier notifier,
  ) {
    final selected = Set<int>.from(current);
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Excluded Days'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: _weekdayLabels.entries.map((e) {
                  return CheckboxListTile(
                    title: Text(e.value),
                    value: selected.contains(e.key),
                    onChanged: (v) {
                      setDialogState(() {
                        if (v == true) {
                          selected.add(e.key);
                        } else {
                          selected.remove(e.key);
                        }
                      });
                    },
                    dense: true,
                  );
                }).toList(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    notifier.setExcludedDays(selected);
                    Navigator.of(ctx).pop();
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDateFormatPicker(
    BuildContext context,
    String current,
    AppSettingsNotifier notifier,
  ) {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return SimpleDialog(
          title: const Text('Date Format'),
          children: _dateFormats.map((fmt) {
            final selected = fmt == current;
            return ListTile(
              title: Text(fmt),
              leading: Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected ? Theme.of(ctx).colorScheme.primary : null,
              ),
              onTap: () {
                notifier.setDateFormat(fmt);
                Navigator.of(ctx).pop();
              },
            );
          }).toList(),
        );
      },
    );
  }
}

/// Live check that reminders can actually fire — notification permission and
/// exact-alarm permission — with a tap-to-fix action. Silent scheduling
/// failures were the app's most dangerous failure mode.
class _ReminderHealthTile extends StatefulWidget {
  const _ReminderHealthTile();

  @override
  State<_ReminderHealthTile> createState() => _ReminderHealthTileState();
}

class _ReminderHealthTileState extends State<_ReminderHealthTile> {
  ReminderHealth? _health;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final health = await NotificationService.instance.checkHealth();
    if (mounted) setState(() => _health = health);
  }

  Future<void> _fix() async {
    final health = _health;
    if (health == null) return;
    if (!health.notificationsGranted) {
      await NotificationService.instance.requestPermission();
    }
    if (!health.exactAlarmsGranted) {
      await NotificationService.instance.requestExactAlarmsPermission();
    }
    await _check();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final health = _health;
    if (health == null) {
      return const ListTile(
        leading: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        title: Text('Checking reminder permissions…'),
      );
    }
    if (health.ok) {
      return ListTile(
        leading: Icon(Icons.verified_outlined, color: cs.primary),
        title: const Text('Reminders are working'),
        subtitle: const Text('Notifications and exact alarms are allowed'),
        onTap: _check,
      );
    }
    final problems = <String>[
      if (!health.notificationsGranted) 'notifications blocked',
      if (!health.exactAlarmsGranted) 'exact alarms off (may be late)',
    ];
    return ListTile(
      leading: Icon(Icons.warning_amber_rounded, color: cs.error),
      title: const Text('Reminders may not fire'),
      subtitle: Text('${problems.join(', ')} — tap to fix'),
      trailing: const Icon(Icons.chevron_right),
      onTap: _fix,
    );
  }
}

/// Auto-sync toggle: refresh court data on launch when it's older than 12h.
class _AutoSyncTile extends StatefulWidget {
  const _AutoSyncTile();

  @override
  State<_AutoSyncTile> createState() => _AutoSyncTileState();
}

class _AutoSyncTileState extends State<_AutoSyncTile> {
  bool _enabled = true;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _enabled = prefs.getBool(AppConstants.keyAutoSyncEnabled) ?? true;
        _loaded = true;
      });
    }
  }

  Future<void> _set(bool value) async {
    setState(() => _enabled = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyAutoSyncEnabled, value);
  }

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: const Text('Auto-sync court data'),
      subtitle: const Text(
        'Checks LHC and DSJ Punjab on launch when data is over 12 hours old, '
        'and alerts you if the court moves a hearing',
      ),
      value: _enabled,
      onChanged: _loaded ? _set : null,
    );
  }
}

class _PaletteSwatch extends StatelessWidget {
  const _PaletteSwatch({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: Theme.of(context).colorScheme.outline,
          width: 1,
        ),
      ),
    );
  }
}
