import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../database/app_database.dart';
import '../utils/constants.dart';

/// The morning ritual, compressed: every hearing today with a one-tap
/// outcome recorder, so post-court capture doesn't need three screens.
Future<void> showTodayHearingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _TodayHearingsSheet(),
  );
}

class _TodayHearingsSheet extends StatefulWidget {
  const _TodayHearingsSheet();

  @override
  State<_TodayHearingsSheet> createState() => _TodayHearingsSheetState();
}

class _TodayHearingsSheetState extends State<_TodayHearingsSheet> {
  List<Hearing> _hearings = [];
  Map<int, String> _caseTitles = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = AppDatabase.instance;
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final hearings = await db.getHearingsForDate(today);
    hearings.sort(
      (a, b) => (a.hearingTime ?? '99:99').compareTo(b.hearingTime ?? '99:99'),
    );
    final titles = <int, String>{};
    for (final h in hearings) {
      if (!titles.containsKey(h.caseId)) {
        final c = await db.getCaseById(h.caseId);
        titles[h.caseId] = c?.title ?? 'Case #${h.caseId}';
      }
    }
    if (!mounted) return;
    setState(() {
      _hearings = hearings;
      _caseTitles = titles;
      _loading = false;
    });
  }

  Future<void> _recordOutcome(Hearing h) async {
    HapticFeedback.selectionClick();
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _QuickOutcomeSheet(
        hearing: h,
        caseTitle: _caseTitles[h.caseId] ?? 'Case',
      ),
    );
    if (saved == true) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final today = DateFormat(
      AppConstants.dateFormatPattern,
    ).format(DateTime.now());

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.65,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(
              "Today's Hearings — $today",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _hearings.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.beach_access_outlined,
                          size: 48,
                          color: cs.onSurfaceVariant.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No hearings today',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _hearings.length,
                    itemBuilder: (ctx, i) {
                      final h = _hearings[i];
                      final done =
                          h.outcome != null && h.outcome!.trim().isNotEmpty;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _caseTitles[h.caseId] ?? 'Case',
                                      style: theme.textTheme.titleSmall,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      [
                                        if (h.hearingTime != null)
                                          _format12h(h.hearingTime!),
                                        if (h.purpose != null) h.purpose!,
                                        if (done) '✓ ${h.outcome}',
                                      ].join(' • '),
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: done
                                                ? cs.primary
                                                : cs.onSurfaceVariant,
                                          ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              done
                                  ? IconButton(
                                      icon: const Icon(Icons.edit_outlined),
                                      tooltip: 'Edit outcome',
                                      onPressed: () => _recordOutcome(h),
                                    )
                                  : FilledButton.tonal(
                                      onPressed: () => _recordOutcome(h),
                                      child: const Text('Record'),
                                    ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _format12h(String time24h) {
    final parts = time24h.split(':');
    if (parts.length < 2) return time24h;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    final period = h >= 12 ? 'PM' : 'AM';
    var h12 = h % 12;
    if (h12 == 0) h12 = 12;
    return '$h12:${m.toString().padLeft(2, '0')} $period';
  }
}

/// Minimal outcome recorder: template chips + free text, one Save.
class _QuickOutcomeSheet extends StatefulWidget {
  const _QuickOutcomeSheet({required this.hearing, required this.caseTitle});
  final Hearing hearing;
  final String caseTitle;

  @override
  State<_QuickOutcomeSheet> createState() => _QuickOutcomeSheetState();
}

class _QuickOutcomeSheetState extends State<_QuickOutcomeSheet> {
  static const _templates = [
    'Adjourned',
    'Evidence recorded',
    'Arguments heard',
    'Judgment reserved',
    'Order passed',
    'Dismissed',
    'Decided',
  ];

  late final TextEditingController _controller;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.hearing.outcome ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _controller.text.trim();
    setState(() => _saving = true);
    final db = AppDatabase.instance;
    await db.updateHearing(
      widget.hearing.copyWith(outcome: Value(text.isEmpty ? null : text)),
    );
    await db.insertActivityLog(
      ActivityLogCompanion.insert(
        type: 'hearing_updated',
        caseId: Value(widget.hearing.caseId),
        hearingId: Value(widget.hearing.id),
        title: 'Outcome recorded for ${widget.caseTitle}'
            '${text.isEmpty ? '' : ' — $text'}',
        createdAt: DateTime.now().toIso8601String(),
      ),
    );
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.caseTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: _templates
                .map(
                  (t) => ActionChip(
                    label: Text(t, style: theme.textTheme.labelSmall),
                    visualDensity: VisualDensity.compact,
                    onPressed: () =>
                        setState(() => _controller.text = t),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Outcome',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving…' : 'Save outcome'),
            ),
          ),
        ],
      ),
    );
  }
}
