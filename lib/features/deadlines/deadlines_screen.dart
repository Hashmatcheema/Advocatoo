import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../database/app_database.dart';
import '../../services/appeal_deadline.dart';
import '../../services/notification_service.dart';
import '../../utils/constants.dart';
import '../../widgets/feedback_overlay.dart';

/// Deadline tracker + appeal calculator. Computes a conservative appeal window
/// from a judgment date and the statutory period, saves it, and schedules
/// escalating reminders so a limitation date is never missed.
class DeadlinesScreen extends StatelessWidget {
  const DeadlinesScreen({super.key, required this.caseId});
  final int caseId;

  static const int _idBase = 800000;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Deadlines')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCalculator(context),
        icon: const Icon(Icons.calculate_outlined),
        label: const Text('Add deadline'),
      ),
      body: StreamBuilder<List<CaseDeadline>>(
        stream: AppDatabase.instance.watchDeadlinesForCase(caseId),
        builder: (context, snapshot) {
          final deadlines = snapshot.data ?? const <CaseDeadline>[];
          if (deadlines.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.event_busy_outlined,
                      size: 48,
                      color: cs.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No deadlines tracked',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Add an appeal window or a custom limitation date and '
                      'we’ll remind you before it lapses.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
            children: deadlines.map((d) => _DeadlineTile(deadline: d)).toList(),
          );
        },
      ),
    );
  }

  Future<void> _openCalculator(BuildContext context) async {
    final saved = await showModalBottomSheet<CaseDeadlinesCompanion>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _AppealCalculatorSheet(caseId: caseId),
    );
    if (saved == null) return;
    final id = await AppDatabase.instance.insertDeadline(saved);
    await _scheduleReminders(id, saved);
  }

  /// Reminders at 7, 3 and 1 days before the deadline (and morning-of).
  static Future<void> _scheduleReminders(
    int deadlineId,
    CaseDeadlinesCompanion d,
  ) async {
    final due = DateTime.tryParse(d.dueDate.value);
    if (due == null) return;
    final caseRow = await AppDatabase.instance.getCaseById(d.caseId.value);
    final title = d.title.value;
    const offsets = [7, 3, 1, 0];
    for (var i = 0; i < offsets.length; i++) {
      final when = DateTime(
        due.year,
        due.month,
        due.day,
        8,
      ).subtract(Duration(days: offsets[i]));
      final body = offsets[i] == 0
          ? '$title is due today for ${caseRow?.title ?? 'your case'}.'
          : '$title for ${caseRow?.title ?? 'your case'} is due in ${offsets[i]} day${offsets[i] == 1 ? '' : 's'} (${DateFormat(AppConstants.dateFormatPattern).format(due)}).';
      await NotificationService.instance.scheduleAt(
        id: _idBase + deadlineId * 8 + i,
        title: 'Deadline approaching',
        body: body,
        when: when,
      );
    }
  }
}

class _DeadlineTile extends StatelessWidget {
  const _DeadlineTile({required this.deadline});
  final CaseDeadline deadline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final due = DateTime.tryParse(deadline.dueDate);
    final today = DateTime.now();
    final daysLeft = due != null
        ? DateTime(
            due.year,
            due.month,
            due.day,
          ).difference(DateTime(today.year, today.month, today.day)).inDays
        : null;

    Color urgency;
    if (deadline.completed) {
      urgency = cs.onSurfaceVariant;
    } else if (daysLeft == null) {
      urgency = cs.onSurfaceVariant;
    } else if (daysLeft < 0) {
      urgency = cs.error;
    } else if (daysLeft <= 3) {
      urgency = cs.error;
    } else if (daysLeft <= 10) {
      urgency = cs.tertiary;
    } else {
      urgency = cs.primary;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 52,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: urgency.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Text(
                    deadline.completed
                        ? '✓'
                        : (daysLeft != null
                              ? (daysLeft < 0 ? '!' : '$daysLeft')
                              : '—'),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: urgency,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    deadline.completed
                        ? 'done'
                        : (daysLeft != null && daysLeft >= 0 ? 'days' : 'late'),
                    style: theme.textTheme.labelSmall?.copyWith(color: urgency),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    deadline.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      decoration: deadline.completed
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    due != null
                        ? 'Due ${DateFormat(AppConstants.dateFormatPattern).format(due)}'
                        : 'No date',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  if (deadline.periodLabel != null)
                    Text(
                      deadline.periodLabel!,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'done') {
                  await AppDatabase.instance.updateDeadline(
                    deadline.copyWith(completed: !deadline.completed),
                  );
                } else if (v == 'delete') {
                  await AppDatabase.instance.deleteDeadline(deadline);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'done',
                  child: Text(
                    deadline.completed ? 'Mark not done' : 'Mark done',
                  ),
                ),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AppealCalculatorSheet extends StatefulWidget {
  const _AppealCalculatorSheet({required this.caseId});
  final int caseId;

  @override
  State<_AppealCalculatorSheet> createState() => _AppealCalculatorSheetState();
}

class _AppealCalculatorSheetState extends State<_AppealCalculatorSheet> {
  AppealType? _type = AppealDeadlines.types.first;
  bool _custom = false;
  final _customDays = TextEditingController();
  final _customTitle = TextEditingController();
  DateTime? _baseDate;

  @override
  void dispose() {
    _customDays.dispose();
    _customTitle.dispose();
    super.dispose();
  }

  AppealType? get _effectiveType {
    if (!_custom) return _type;
    final days = int.tryParse(_customDays.text.trim());
    return days != null && days > 0 ? AppealDeadlines.custom(days) : null;
  }

  DateTime? get _due {
    final t = _effectiveType;
    if (t == null || _baseDate == null) return null;
    return t.dueDateFrom(_baseDate!);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final due = _due;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Appeal deadline calculator',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Appeal type')),
                ButtonSegment(value: true, label: Text('Custom')),
              ],
              selected: {_custom},
              onSelectionChanged: (s) => setState(() => _custom = s.first),
            ),
            const SizedBox(height: 12),
            if (!_custom)
              DropdownButtonFormField<AppealType>(
                initialValue: _type,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Type of appeal',
                  border: OutlineInputBorder(),
                ),
                items: AppealDeadlines.types
                    .map(
                      (t) => DropdownMenuItem(
                        value: t,
                        child: Text(
                          t.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (t) => setState(() => _type = t),
              )
            else ...[
              TextField(
                controller: _customTitle,
                decoration: const InputDecoration(
                  labelText: 'Deadline name',
                  hintText: 'e.g. Service tribunal appeal',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _customDays,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Days from judgment',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _baseDate ?? DateTime.now(),
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now().add(const Duration(days: 3650)),
                );
                if (picked != null) setState(() => _baseDate = picked);
              },
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Judgment / order date',
                  border: OutlineInputBorder(),
                ),
                child: Text(
                  _baseDate != null
                      ? DateFormat(
                          AppConstants.dateFormatPattern,
                        ).format(_baseDate!)
                      : 'Select date',
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (due != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cs.tertiaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'File by',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: cs.onTertiaryContainer,
                      ),
                    ),
                    Text(
                      DateFormat('EEEE, dd MMM yyyy').format(due),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: cs.onTertiaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _effectiveType!.periodLabel,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onTertiaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: cs.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      AppealDeadlines.disclaimer,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: due == null ? null : _save,
                icon: const Icon(Icons.notifications_active_outlined),
                label: const Text('Save with reminders'),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _save() {
    HapticFeedback.mediumImpact();
    final t = _effectiveType!;
    final due = _due!;
    final title = _custom
        ? (_customTitle.text.trim().isEmpty
              ? 'Custom deadline'
              : _customTitle.text.trim())
        : t.label;
    Navigator.pop(
      context,
      CaseDeadlinesCompanion.insert(
        caseId: widget.caseId,
        title: title,
        kind: Value(_custom ? 'custom' : 'appeal'),
        baseDate: Value(DateFormat('yyyy-MM-dd').format(_baseDate!)),
        dueDate: DateFormat('yyyy-MM-dd').format(due),
        periodLabel: Value(t.periodLabel),
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    showSuccessFeedback(context, 'Deadline added with reminders');
  }
}
