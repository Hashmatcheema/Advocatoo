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
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null && mounted) setState(() => _time = picked);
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
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'This case already has a hearing on the selected date. Only one hearing per case per day is allowed.',
          ),
        ),
      );
      return;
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
                decoration: const InputDecoration(
                  labelText: 'Date (DD/MM/YYYY)',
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
            TextFormField(
              controller: _outcomeController,
              decoration: const InputDecoration(
                labelText: 'Outcome (optional)',
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}
