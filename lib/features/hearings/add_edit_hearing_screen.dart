import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/theme/advocato_tokens.dart';
import '../../database/app_database.dart';
import '../../services/hearing_reminder_service.dart';
import '../../utils/constants.dart';

/// Add/Edit Hearing. Validates one hearing per case per day (duplicate date blocked).
class AddEditHearingScreen extends StatefulWidget {
  const AddEditHearingScreen({
    super.key,
    required this.caseId,
    this.hearingId,
    this.onSaved,
  });

  final int caseId;
  final int? hearingId;
  final VoidCallback? onSaved;

  @override
  State<AddEditHearingScreen> createState() => _AddEditHearingScreenState();
}

class _AddEditHearingScreenState extends State<AddEditHearingScreen> {
  static const List<String> _purposes = [
    'Bail',
    'Evidence',
    'Arguments',
    'Summing Up',
    'Judgment',
    'Other',
  ];

  /// One-tap outcome phrases for the post-hearing ritual. "Adjourned" also
  /// opens the schedule-next section since an adjournment implies a new date.
  static const List<String> _outcomeTemplates = [
    'Adjourned',
    'Evidence recorded',
    'Arguments heard',
    'Judgment reserved',
    'Order passed',
    'Dismissed',
    'Decided',
  ];

  final _formKey = GlobalKey<FormState>();
  final _outcomeController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _date;
  TimeOfDay? _time;
  String? _purpose;
  bool _loading = true;
  Hearing? _existing;
  String? _caseTitle;
  String? _courtName;
  Set<int> _reminderDays = {...HearingReminderService.defaultOffsets};

  /// Inline error under the date field (duplicate date for this case).
  String? _dateError;

  // "Schedule next hearing" — saved atomically with this hearing.
  bool _scheduleNext = false;
  DateTime? _nextDate;
  TimeOfDay? _nextTime;
  String? _nextPurpose;
  String? _nextDateError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _outcomeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final db = AppDatabase.instance;
    final c = await db.getCaseById(widget.caseId);
    if (c != null) {
      _caseTitle = c.title;
      if (c.courtId != null) {
        final court = await db.getCourtById(c.courtId!);
        _courtName = court?.name;
      }
    }
    if (widget.hearingId != null) {
      final h = await db.getHearingById(widget.hearingId!);
      if (h != null) {
        _existing = h;
        _date = DateTime.tryParse(h.hearingDate);
        if (h.hearingTime != null && h.hearingTime!.length >= 5) {
          final parts = h.hearingTime!.split(':');
          if (parts.length >= 2) {
            _time = TimeOfDay(
              hour: int.tryParse(parts[0]) ?? 9,
              minute: int.tryParse(parts[1]) ?? 0,
            );
          }
        }
        _purpose = h.purpose;
        _outcomeController.text = h.outcome ?? '';
        _notesController.text = h.notes ?? '';
      }
      // Restore the reminders the user previously chose for this hearing.
      _reminderDays = await HearingReminderService.instance.offsetsFor(
        widget.hearingId!,
      );
    }
    if (mounted) setState(() => _loading = false);
  }

  String get _isoDate {
    if (_date == null) return '';
    return '${_date!.year}-${_date!.month.toString().padLeft(2, '0')}-${_date!.day.toString().padLeft(2, '0')}';
  }

  String? get _time24h {
    if (_time == null) return null;
    final h = _time!.hour;
    final m = _time!.minute;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _date = picked);
      await _validateDateInline(picked, isNext: false);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null && mounted) setState(() => _time = picked);
  }

  Future<void> _pickNextDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _nextDate ?? (_date ?? DateTime.now()).add(const Duration(days: 14)),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _nextDate = picked);
      await _validateDateInline(picked, isNext: true);
    }
  }

  Future<void> _pickNextTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _nextTime ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null && mounted) setState(() => _nextTime = picked);
  }

  String _iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Duplicate-date check the moment a date is picked, so the user sees the
  /// problem at the field instead of a SnackBar after tapping Save.
  Future<void> _validateDateInline(
    DateTime picked, {
    required bool isNext,
  }) async {
    final duplicate = await AppDatabase.instance.hasHearingOnDate(
      widget.caseId,
      _iso(picked),
      excludeHearingId: isNext ? null : widget.hearingId,
    );
    if (!mounted) return;
    setState(() {
      final msg = duplicate
          ? 'This case already has a hearing on this date'
          : null;
      if (isNext) {
        _nextDateError = msg;
      } else {
        _dateError = msg;
      }
    });
  }

  void _applyOutcomeTemplate(String template) {
    setState(() {
      _outcomeController.text = template;
      if (template == 'Adjourned' && !_scheduleNext) {
        _scheduleNext = true;
        _nextPurpose ??= _purpose;
      }
    });
  }

  /// Hearings for other cases on the same day — the double-booking trap.
  Future<int> _conflictingHearingsOn(String isoDate) async {
    final sameDay = await AppDatabase.instance.getHearingsForDate(isoDate);
    return sameDay.where((h) => h.caseId != widget.caseId).length;
  }

  Future<bool> _confirmCrossCaseConflict(String isoDate, int count) async {
    final pretty = DateFormat(
      AppConstants.dateFormatPattern,
    ).format(DateTime.parse(isoDate));
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Possible double booking'),
        content: Text(
          'You already have $count other hearing${count == 1 ? '' : 's'} on '
          '$pretty in different cases. Save anyway?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Change date'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Save anyway'),
          ),
        ],
      ),
    );
    return proceed ?? false;
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    if (_date == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Please select a date')),
      );
      return;
    }
    final db = AppDatabase.instance;
    final duplicate = await db.hasHearingOnDate(
      widget.caseId,
      _isoDate,
      excludeHearingId: widget.hearingId,
    );
    if (duplicate) {
      setState(
        () => _dateError = 'This case already has a hearing on this date',
      );
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'This case already has a hearing on the selected date. Only one hearing per case per day is allowed.',
          ),
        ),
      );
      return;
    }

    // Validate the optional next hearing before writing anything, so the
    // "outcome + next date" commit is all-or-nothing.
    String? nextIso;
    if (_scheduleNext) {
      if (_nextDate == null) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Select a date for the next hearing (or turn it off)',
            ),
          ),
        );
        return;
      }
      nextIso = _iso(_nextDate!);
      if (nextIso == _isoDate) {
        setState(
          () => _nextDateError = 'Next hearing must be on a different day',
        );
        return;
      }
      final nextDuplicate = await db.hasHearingOnDate(widget.caseId, nextIso);
      if (nextDuplicate) {
        setState(
          () => _nextDateError = 'This case already has a hearing on this date',
        );
        return;
      }
    }

    // Warn about hearings in *other* cases on the same day(s).
    if (!mounted) return;
    for (final iso in [_isoDate, ?nextIso]) {
      final conflicts = await _conflictingHearingsOn(iso);
      if (conflicts > 0 && mounted) {
        final proceed = await _confirmCrossCaseConflict(iso, conflicts);
        if (!proceed) return;
      }
    }

    int hearingId;
    if (_existing != null) {
      final updated = _existing!.copyWith(
        hearingDate: _isoDate,
        hearingTime: Value(_time24h),
        purpose: Value(_purpose),
        outcome: Value(
          _outcomeController.text.trim().isEmpty
              ? null
              : _outcomeController.text.trim(),
        ),
        notes: Value(
          _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
        ),
      );
      await db.updateHearing(updated);
      hearingId = _existing!.id;
    } else {
      hearingId = await db.insertHearing(
        HearingsCompanion.insert(
          caseId: widget.caseId,
          hearingDate: _isoDate,
          hearingTime: Value(_time24h),
          purpose: Value(_purpose),
          outcome: Value(
            _outcomeController.text.trim().isEmpty
                ? null
                : _outcomeController.text.trim(),
          ),
          notes: Value(
            _notesController.text.trim().isEmpty
                ? null
                : _notesController.text.trim(),
          ),
        ),
      );
      final caseTitle = _caseTitle ?? 'Case';
      await db.insertActivityLog(
        ActivityLogCompanion.insert(
          type: 'hearing_added',
          caseId: Value(widget.caseId),
          hearingId: Value(hearingId),
          title: 'Hearing added for $caseTitle — $_isoDate',
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    }

    // Persist + (re)schedule this hearing's reminders. Cancels any previous
    // ones first, so changing the date never leaves a stale notification.
    await HearingReminderService.instance.applyForHearing(
      hearingId: hearingId,
      caseTitle: _caseTitle ?? 'Case',
      courtName: _courtName,
      purpose: _purpose,
      isoDate: _isoDate,
      time24h: _time24h,
      offsets: _reminderDays,
    );

    // Create the next hearing in the same commit, carrying reminders forward.
    if (nextIso != null) {
      final nextTime24h = _nextTime != null
          ? '${_nextTime!.hour.toString().padLeft(2, '0')}:${_nextTime!.minute.toString().padLeft(2, '0')}'
          : null;
      final nextId = await db.insertHearing(
        HearingsCompanion.insert(
          caseId: widget.caseId,
          hearingDate: nextIso,
          hearingTime: Value(nextTime24h),
          purpose: Value(_nextPurpose ?? _purpose),
        ),
      );
      await db.insertActivityLog(
        ActivityLogCompanion.insert(
          type: 'hearing_added',
          caseId: Value(widget.caseId),
          hearingId: Value(nextId),
          title:
              'Next hearing scheduled for ${_caseTitle ?? 'Case'} — $nextIso',
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
      await HearingReminderService.instance.applyForHearing(
        hearingId: nextId,
        caseTitle: _caseTitle ?? 'Case',
        courtName: _courtName,
        purpose: _nextPurpose ?? _purpose,
        isoDate: nextIso,
        time24h: nextTime24h,
        offsets: _reminderDays,
      );
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Saved — next hearing on ${DateFormat(AppConstants.dateFormatPattern).format(_nextDate!)} added with reminders',
          ),
        ),
      );
    }

    if (!mounted) return;
    widget.onSaved?.call();
    navigator.pop(true);
  }

  Future<void> _pickCustomDays() async {
    final controller = TextEditingController();
    final days = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Custom reminder'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Days before hearing',
            hintText: 'e.g. 14',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final v = int.tryParse(controller.text.trim());
              Navigator.of(ctx).pop((v != null && v > 0) ? v : null);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (days != null) setState(() => _reminderDays.add(days));
  }

  Widget _reminderSection(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final customDays =
        (_reminderDays.toList()
            ..removeWhere((d) => HearingReminderService.presets.contains(d)))
          ..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.notifications_active_outlined,
              size: AdvocatoIconSize.md,
              color: cs.primary,
            ),
            const SizedBox(width: AdvocatoSpacing.sm),
            Text(
              'Reminders',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: AdvocatoSpacing.xs),
        Text(
          _reminderDays.isEmpty
              ? 'No reminders set for this hearing.'
              : 'Reminders fire at your daily reminder time.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AdvocatoSpacing.md),
        Wrap(
          spacing: AdvocatoSpacing.sm,
          runSpacing: AdvocatoSpacing.sm,
          children: [
            for (final d in HearingReminderService.presets)
              FilterChip(
                label: Text(HearingReminderService.presetLabel(d)),
                selected: _reminderDays.contains(d),
                onSelected: (sel) => setState(() {
                  if (sel) {
                    _reminderDays.add(d);
                  } else {
                    _reminderDays.remove(d);
                  }
                }),
              ),
            for (final d in customDays)
              InputChip(
                label: Text(HearingReminderService.presetLabel(d)),
                selected: true,
                onSelected: (_) {},
                onDeleted: () => setState(() => _reminderDays.remove(d)),
              ),
            ActionChip(
              avatar: const Icon(Icons.add, size: AdvocatoIconSize.sm),
              label: const Text('Custom'),
              onPressed: _pickCustomDays,
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hearing')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final isEdit = _existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Hearing' : 'Add Hearing'),
        actions: [TextButton(onPressed: _save, child: const Text('Save'))],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_caseTitle != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  _caseTitle!,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Date (DD/MM/YYYY)',
                  errorText: _dateError,
                ),
                child: Text(
                  _date != null
                      ? DateFormat(
                          AppConstants.dateFormatPattern,
                        ).format(_date!)
                      : 'Select date',
                ),
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _pickTime,
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Time (12h)'),
                child: Text(
                  _time != null ? _time!.format(context) : 'Select time',
                ),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _purpose,
              decoration: const InputDecoration(labelText: 'Purpose'),
              items: _purposes
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (v) => setState(() => _purpose = v),
            ),
            const SizedBox(height: AdvocatoSpacing.xl),
            _reminderSection(context),
            const SizedBox(height: AdvocatoSpacing.xl),
            _outcomeSection(context),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
              maxLines: 2,
            ),
            const SizedBox(height: AdvocatoSpacing.xl),
            _scheduleNextSection(context),
            const SizedBox(height: AdvocatoSpacing.xl),
          ],
        ),
      ),
    );
  }

  Widget _outcomeSection(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _outcomeController,
          decoration: const InputDecoration(labelText: 'Outcome (optional)'),
          maxLines: 2,
        ),
        const SizedBox(height: AdvocatoSpacing.sm),
        Wrap(
          spacing: AdvocatoSpacing.sm,
          runSpacing: AdvocatoSpacing.xs,
          children: _outcomeTemplates
              .map(
                (t) => ActionChip(
                  label: Text(t, style: theme.textTheme.labelSmall),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: cs.surfaceContainerLow,
                  onPressed: () => _applyOutcomeTemplate(t),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  /// Outcome and next date belong to the same moment in a lawyer's day —
  /// this section makes them one save instead of two navigations.
  Widget _scheduleNextSection(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AdvocatoSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.4)),
        color: cs.surfaceContainerLowest,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Row(
              children: [
                Icon(
                  Icons.event_repeat,
                  size: AdvocatoIconSize.md,
                  color: cs.primary,
                ),
                const SizedBox(width: AdvocatoSpacing.sm),
                const Text('Schedule next hearing'),
              ],
            ),
            subtitle: const Text(
              'Adds the next hearing with the same reminders in one save',
            ),
            value: _scheduleNext,
            onChanged: (v) => setState(() {
              _scheduleNext = v;
              if (v) _nextPurpose ??= _purpose;
            }),
          ),
          if (_scheduleNext) ...[
            const SizedBox(height: AdvocatoSpacing.sm),
            InkWell(
              onTap: _pickNextDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Next hearing date',
                  errorText: _nextDateError,
                ),
                child: Text(
                  _nextDate != null
                      ? DateFormat(
                          AppConstants.dateFormatPattern,
                        ).format(_nextDate!)
                      : 'Select date',
                ),
              ),
            ),
            const SizedBox(height: AdvocatoSpacing.md),
            InkWell(
              onTap: _pickNextTime,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Next hearing time (optional)',
                ),
                child: Text(
                  _nextTime != null
                      ? _nextTime!.format(context)
                      : 'Select time',
                ),
              ),
            ),
            const SizedBox(height: AdvocatoSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: _purposes.contains(_nextPurpose)
                  ? _nextPurpose
                  : null,
              decoration: const InputDecoration(labelText: 'Next purpose'),
              items: _purposes
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (v) => setState(() => _nextPurpose = v),
            ),
          ],
        ],
      ),
    );
  }
}
