import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../database/app_database.dart';
import '../../services/court_sync_service.dart';
import '../../services/hearing_reminder_service.dart';
import '../../utils/constants.dart';
import '../../widgets/feedback_overlay.dart';
import '../case/add_edit_case_screen.dart';
import '../case/case_detail_screen.dart';

/// Court sync: pull real cases from the District Judiciary Punjab (DSJ) and
/// Lahore High Court (LHC) public services, then create/link them to local
/// cases. No login required — DSJ is district+court scoped, LHC is bench+party.
class CourtSyncScreen extends StatefulWidget {
  const CourtSyncScreen({super.key});

  @override
  State<CourtSyncScreen> createState() => _CourtSyncScreenState();
}

class _CourtSyncScreenState extends State<CourtSyncScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  CourtSyncResult? _dsjResult;
  CourtSyncResult? _lhcResult;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadPersisted();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPersisted() async {
    final dsj = await CourtSyncService.instance.getPersistedResults(
      CourtSyncSource.dsjPunjab,
    );
    final lhc = await CourtSyncService.instance.getPersistedResults(
      CourtSyncSource.lhc,
    );
    if (!mounted) return;
    setState(() {
      if (_dsjResult == null && dsj.isNotEmpty) {
        _dsjResult = CourtSyncResult(success: true, hearings: dsj);
      }
      if (_lhcResult == null && lhc.isNotEmpty) {
        _lhcResult = CourtSyncResult(success: true, hearings: lhc);
      }
    });
  }

  // ── Create / link case from a result ──────────────────────────────────────

  CasePrefill _prefillFrom(CourtHearingResult h) {
    final notes = <String>[];
    if (h.firNumber != null) notes.add('FIR: ${h.firNumber}');
    if (h.offence != null) notes.add('Offence: ${h.offence}');
    if (h.policeStation != null) {
      notes.add('Police Station: ${h.policeStation}');
    }
    if (h.judgeName != null) notes.add('Judge: ${h.judgeName}');
    notes.add('Imported from ${h.sourceLabel} court sync');
    return CasePrefill(
      title: h.caseTitle,
      caseType: h.firNumber != null ? 'Criminal' : null,
      registrationNumber: h.caseNumber,
      bench: h.judgeName,
      notes: notes.join('\n'),
    );
  }

  Future<void> _createCaseFrom(CourtHearingResult h) async {
    HapticFeedback.selectionClick();
    final caseId = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => AddEditCaseScreen(prefill: _prefillFrom(h)),
        fullscreenDialog: true,
      ),
    );
    if (caseId != null) await _attachToCase(h, caseId);
  }

  Future<void> _linkCaseFrom(CourtHearingResult h) async {
    HapticFeedback.selectionClick();
    final cases = await AppDatabase.instance.getAllCases();
    if (!mounted) return;
    if (cases.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No cases yet — use "Create case" instead.'),
        ),
      );
      return;
    }
    final caseId = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _CasePickerSheet(cases: cases),
    );
    if (caseId != null) await _attachToCase(h, caseId);
  }

  Future<void> _updateLinkedCase(CourtHearingResult h) async {
    HapticFeedback.selectionClick();
    if (h.localCaseId == null) return;
    await _attachToCase(h, h.localCaseId!);
  }

  /// Links a result to a case and, when the court gave us an upcoming date the
  /// case doesn't already have, creates that hearing with default reminders.
  Future<void> _attachToCase(CourtHearingResult h, int caseId) async {
    final db = AppDatabase.instance;
    final persisted = await CourtSyncService.instance.ensurePersisted(h);
    await db.linkSyncedHearingToCase(persisted.syncedId!, caseId);

    var hearingAdded = false;
    final date = h.nextHearingDate;
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    if (date != null && date.compareTo(today) >= 0) {
      final exists = await db.hasHearingOnDate(caseId, date);
      if (!exists) {
        final hearingId = await db.insertHearing(
          HearingsCompanion.insert(
            caseId: caseId,
            hearingDate: date,
            purpose: Value(h.nextHearingPurpose),
            notes: Value('Imported from ${h.sourceLabel} court sync'),
          ),
        );
        final caseRow = await db.getCaseById(caseId);
        await HearingReminderService.instance.applyForHearing(
          hearingId: hearingId,
          caseTitle: caseRow?.title ?? h.caseTitle,
          courtName: h.courtName,
          purpose: h.nextHearingPurpose,
          isoDate: date,
          offsets: HearingReminderService.defaultOffsets,
        );
        await db.insertActivityLog(
          ActivityLogCompanion.insert(
            type: 'hearing_added',
            caseId: Value(caseId),
            hearingId: Value(hearingId),
            title: 'Hearing imported from ${h.sourceLabel}',
            createdAt: DateTime.now().toIso8601String(),
          ),
        );
        hearingAdded = true;
      }
    }
    if (persisted.syncedId != null) {
      await db.acknowledgeSyncedHearingChange(persisted.syncedId!);
    }

    await _loadPersistedIntoResults();
    if (!mounted) return;
    showSuccessFeedback(
      context,
      hearingAdded
          ? 'Linked — hearing on ${_ddMmYyyy(date!)} added with reminders'
          : 'Linked to case',
    );
  }

  Future<void> _loadPersistedIntoResults() async {
    final dsj = await CourtSyncService.instance.getPersistedResults(
      CourtSyncSource.dsjPunjab,
    );
    final lhc = await CourtSyncService.instance.getPersistedResults(
      CourtSyncSource.lhc,
    );
    if (!mounted) return;
    setState(() {
      if (dsj.isNotEmpty) {
        _dsjResult = CourtSyncResult(success: true, hearings: dsj);
      }
      if (lhc.isNotEmpty) {
        _lhcResult = CourtSyncResult(success: true, hearings: lhc);
      }
    });
  }

  void _openCase(int caseId) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => CaseDetailScreen(caseId: caseId)));
  }

  String _ddMmYyyy(String iso) {
    final d = DateTime.tryParse(iso);
    return d != null
        ? DateFormat(AppConstants.dateFormatPattern).format(d)
        : iso;
  }

  void _showSyncHistory() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => const _SyncHistorySheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final actions = _CardActions(
      onCreateCase: _createCaseFrom,
      onLinkCase: _linkCaseFrom,
      onOpenCase: _openCase,
      onUpdateLinked: _updateLinkedCase,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Court Sync'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: 'Sync history',
            onPressed: _showSyncHistory,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(
              icon: Icon(Icons.account_balance_rounded, size: 18),
              text: 'District (DSJ)',
            ),
            Tab(
              icon: Icon(Icons.gavel_rounded, size: 18),
              text: 'High Court (LHC)',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _DsjTab(
            initialResult: _dsjResult,
            onResult: (r) => setState(() => _dsjResult = r),
            actions: actions,
          ),
          _LhcTab(
            initialResult: _lhcResult,
            onResult: (r) => setState(() => _lhcResult = r),
            actions: actions,
          ),
        ],
      ),
    );
  }
}

/// Callbacks a result card needs.
class _CardActions {
  const _CardActions({
    required this.onCreateCase,
    required this.onLinkCase,
    required this.onOpenCase,
    required this.onUpdateLinked,
  });
  final ValueChanged<CourtHearingResult> onCreateCase;
  final ValueChanged<CourtHearingResult> onLinkCase;
  final ValueChanged<int> onOpenCase;
  final ValueChanged<CourtHearingResult> onUpdateLinked;
}

// ─── DSJ tab ──────────────────────────────────────────────────────────────

enum _DsjMode { court, caseNo, fir }

class _DsjTab extends StatefulWidget {
  const _DsjTab({
    required this.initialResult,
    required this.onResult,
    required this.actions,
  });
  final CourtSyncResult? initialResult;
  final ValueChanged<CourtSyncResult> onResult;
  final _CardActions actions;

  @override
  State<_DsjTab> createState() => _DsjTabState();
}

// Keep-alive: TabBarView disposes off-screen tabs by default, which forced a
// full re-init (metadata load, spinner flash, list rebuild) on every tab
// switch — the visible lag. State now survives switching.
class _DsjTabState extends State<_DsjTab>
    with AutomaticKeepAliveClientMixin<_DsjTab> {
  DsjMetadata? _meta;
  bool _loadingMeta = true;
  bool _metaFailed = false;

  _DsjMode _mode = _DsjMode.court;
  DsjDistrict? _district;
  DsjCourt? _court;
  final _caseNoCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  final _firNoCtrl = TextEditingController();

  // Dropdown items are cached: rebuilding ~36 district / ~100 court entries on
  // every setState (e.g. a mode-segment tap) caused visible jank.
  List<DropdownMenuItem<DsjDistrict>> _districtItems = const [];
  List<DropdownMenuItem<DsjCourt>> _courtItems = const [];

  // The results list only rebuilds when the result object actually changes.
  Widget? _resultsCache;
  CourtSyncResult? _resultsCacheFor;

  bool _loading = false;
  CourtSyncResult? _result;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _result = widget.initialResult;
    _loadMeta();
  }

  // The parent refreshes results after linking (LINKED / date-change chips);
  // with keep-alive the tab must pick those up here, not just in initState.
  @override
  void didUpdateWidget(covariant _DsjTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.initialResult, widget.initialResult) &&
        widget.initialResult != null) {
      _result = widget.initialResult;
    }
  }

  @override
  void dispose() {
    _caseNoCtrl.dispose();
    _yearCtrl.dispose();
    _firNoCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadMeta() async {
    setState(() {
      _loadingMeta = true;
      _metaFailed = false;
    });
    final meta = await CourtSyncService.instance.getDsjMetadata();
    if (!mounted) return;
    setState(() {
      _meta = meta;
      _loadingMeta = false;
      _metaFailed = meta == null;
      _districtItems = (meta?.districts ?? const [])
          .map((d) => DropdownMenuItem(value: d, child: Text(d.name)))
          .toList();
    });
    // Restore the last-synced court for convenience.
    final pref = await CourtSyncService.instance.getDsjCourtPreference();
    if (pref != null && meta != null && mounted) {
      final d = meta.districts.where((x) => x.id == pref.$1).toList();
      final c = meta.courts.where((x) => x.id == pref.$2).toList();
      if (d.isNotEmpty && c.isNotEmpty) {
        setState(() {
          _district = d.first;
          _court = c.first;
          _rebuildCourtItems();
        });
      }
    }
  }

  void _rebuildCourtItems() {
    final courts = _district != null && _meta != null
        ? _meta!.courtsIn(_district!.id)
        : const <DsjCourt>[];
    _courtItems = courts
        .map(
          (c) => DropdownMenuItem(
            value: c,
            child: Text(
              c.judgeName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        )
        .toList();
  }

  Widget _resultsView() {
    if (_resultsCache == null || !identical(_resultsCacheFor, _result)) {
      _resultsCacheFor = _result;
      _resultsCache = _ResultsView(result: _result, actions: widget.actions);
    }
    return _resultsCache!;
  }

  Future<void> _run() async {
    if (_district == null) {
      _snack('Select a district first.');
      return;
    }
    setState(() => _loading = true);
    final svc = CourtSyncService.instance;
    CourtSyncResult res;
    switch (_mode) {
      case _DsjMode.court:
        if (_court == null) {
          setState(() => _loading = false);
          _snack('Select a court.');
          return;
        }
        res = await svc.dsjSearchByCourt(_district!.id, _court!.id);
        await svc.saveDsjCourtPreference(_district!.id, _court!.id);
      case _DsjMode.caseNo:
        res = await svc.dsjSearchByCaseNo(
          _district!.id,
          _caseNoCtrl.text,
          year: _yearCtrl.text,
        );
      case _DsjMode.fir:
        res = await svc.dsjSearchByFir(_district!.id, _firNoCtrl.text);
    }
    if (!mounted) return;
    setState(() {
      _result = res;
      _loading = false;
    });
    widget.onResult(res);
    if (res.success) _snack(_summary(res));
  }

  String _summary(CourtSyncResult r) {
    final parts = <String>['${r.hearings.length} found'];
    if (r.newCount > 0) parts.add('${r.newCount} new');
    if (r.changedCount > 0) {
      parts.add(
        '${r.changedCount} date change${r.changedCount == 1 ? '' : 's'}',
      );
    }
    return parts.join(', ');
  }

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);

    if (_loadingMeta) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_metaFailed) {
      return _RetryCard(
        message: 'Could not load District Judiciary court list.',
        onRetry: _loadMeta,
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppConstants.screenPadding,
        AppConstants.screenPadding,
        AppConstants.screenPadding,
        AppConstants.screenPadding + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Text(
          'Pick your district and court to pull every case, or look up a '
          'specific case number or FIR. No login needed.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        SegmentedButton<_DsjMode>(
          segments: const [
            ButtonSegment(value: _DsjMode.court, label: Text('By court')),
            ButtonSegment(value: _DsjMode.caseNo, label: Text('Case no.')),
            ButtonSegment(value: _DsjMode.fir, label: Text('FIR')),
          ],
          selected: {_mode},
          onSelectionChanged: (s) => setState(() => _mode = s.first),
        ),
        const SizedBox(height: 12),

        DropdownButtonFormField<DsjDistrict>(
          initialValue: _district,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'District',
            border: OutlineInputBorder(),
          ),
          items: _districtItems,
          onChanged: (d) => setState(() {
            _district = d;
            _court = null;
            _rebuildCourtItems();
          }),
        ),
        const SizedBox(height: 12),

        if (_mode == _DsjMode.court)
          DropdownButtonFormField<DsjCourt>(
            initialValue: _court,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Court / Judge',
              border: OutlineInputBorder(),
            ),
            items: _courtItems,
            onChanged: _district == null
                ? null
                : (c) => setState(() => _court = c),
          ),
        if (_mode == _DsjMode.caseNo)
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _caseNoCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Case number',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _yearCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Year',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
        if (_mode == _DsjMode.fir)
          TextField(
            controller: _firNoCtrl,
            decoration: const InputDecoration(
              labelText: 'FIR number',
              border: OutlineInputBorder(),
            ),
          ),

        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _loading ? null : _run,
            icon: _loading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync_rounded),
            label: Text(_loading ? 'Fetching…' : 'Fetch cases'),
          ),
        ),
        const SizedBox(height: 16),
        _resultsView(),
      ],
    );
  }
}

// ─── LHC tab ──────────────────────────────────────────────────────────────

class _LhcTab extends StatefulWidget {
  const _LhcTab({
    required this.initialResult,
    required this.onResult,
    required this.actions,
  });
  final CourtSyncResult? initialResult;
  final ValueChanged<CourtSyncResult> onResult;
  final _CardActions actions;

  @override
  State<_LhcTab> createState() => _LhcTabState();
}

class _LhcTabState extends State<_LhcTab>
    with AutomaticKeepAliveClientMixin<_LhcTab> {
  int _bench = 1;
  final _partyCtrl = TextEditingController();
  final _caseCtrl = TextEditingController();
  bool _loading = false;
  CourtSyncResult? _result;

  Widget? _resultsCache;
  CourtSyncResult? _resultsCacheFor;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _result = widget.initialResult;
  }

  // See _DsjTabState.didUpdateWidget — same keep-alive refresh contract.
  @override
  void didUpdateWidget(covariant _LhcTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.initialResult, widget.initialResult) &&
        widget.initialResult != null) {
      _result = widget.initialResult;
    }
  }

  Widget _resultsView() {
    if (_resultsCache == null || !identical(_resultsCacheFor, _result)) {
      _resultsCacheFor = _result;
      _resultsCache = _ResultsView(result: _result, actions: widget.actions);
    }
    return _resultsCache!;
  }

  @override
  void dispose() {
    _partyCtrl.dispose();
    _caseCtrl.dispose();
    super.dispose();
  }

  Future<void> _run() async {
    if (_partyCtrl.text.trim().isEmpty && _caseCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a party name or case number.')),
      );
      return;
    }
    setState(() => _loading = true);
    final res = await CourtSyncService.instance.lhcSearch(
      bench: _bench,
      partyName: _partyCtrl.text,
      caseNumber: _caseCtrl.text,
    );
    if (_partyCtrl.text.trim().isNotEmpty) {
      await CourtSyncService.instance.saveLhcPreference(
        _bench,
        _partyCtrl.text.trim(),
      );
    }
    if (!mounted) return;
    setState(() {
      _result = res;
      _loading = false;
    });
    widget.onResult(res);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppConstants.screenPadding,
        AppConstants.screenPadding,
        AppConstants.screenPadding,
        AppConstants.screenPadding + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Text(
          'Search Lahore High Court by party name (e.g. your client, or your '
          'own name as counsel) or case number. No login needed.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<int>(
          initialValue: _bench,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Bench',
            border: OutlineInputBorder(),
          ),
          items: CourtSyncService.lhcBenches.entries
              .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
              .toList(),
          onChanged: (b) => setState(() => _bench = b ?? 1),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _partyCtrl,
          decoration: const InputDecoration(
            labelText: 'Party / counsel name',
            hintText: 'e.g. Muhammad Ali',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _caseCtrl,
          decoration: const InputDecoration(
            labelText: 'Case number (optional)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _loading ? null : _run,
            icon: _loading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.search_rounded),
            label: Text(_loading ? 'Searching…' : 'Search LHC'),
          ),
        ),
        const SizedBox(height: 16),
        _resultsView(),
      ],
    );
  }
}

// ─── Shared results view ──────────────────────────────────────────────────

class _ResultsView extends StatelessWidget {
  const _ResultsView({required this.result, required this.actions});
  final CourtSyncResult? result;
  final _CardActions actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    if (result == null) {
      return _InfoCard(
        icon: Icons.cloud_sync_outlined,
        message:
            'Results appear here. Anything you fetch is saved so you can '
            'link it to a case later.',
      );
    }
    final r = result!;
    if (!r.success) {
      return _ErrorCard(message: r.errorMessage ?? 'Something went wrong.');
    }
    if (r.hearings.isEmpty) {
      return _InfoCard(
        icon: Icons.search_off,
        message: r.errorMessage ?? 'No results.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${r.hearings.length} result${r.hearings.length == 1 ? '' : 's'}'
          '${r.newCount > 0 ? ' • ${r.newCount} new' : ''}'
          '${r.changedCount > 0 ? ' • ${r.changedCount} moved' : ''}',
          style: theme.textTheme.labelMedium?.copyWith(
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        ...r.hearings.asMap().entries.map(
          (e) => _HearingCard(hearing: e.value, index: e.key, actions: actions),
        ),
      ],
    );
  }
}

class _HearingCard extends StatelessWidget {
  const _HearingCard({
    required this.hearing,
    required this.index,
    required this.actions,
  });
  final CourtHearingResult hearing;
  final int index;
  final _CardActions actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final linked = hearing.localCaseId != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    hearing.sourceLabel,
                    style: TextStyle(
                      fontSize: 10,
                      color: cs.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    hearing.caseTitle,
                    style: theme.textTheme.titleSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (hearing.nextHearingDate != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: cs.tertiaryContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 12,
                      color: cs.onTertiaryContainer,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Next: ${_fmt(hearing.nextHearingDate!)}'
                      '${hearing.nextHearingPurpose != null ? ' • ${hearing.nextHearingPurpose}' : ''}',
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onTertiaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 2,
              children: [
                if (hearing.caseNumber != null)
                  _MetaChip(label: 'Case # ${hearing.caseNumber}'),
                if (hearing.judgeName != null)
                  _MetaChip(label: hearing.judgeName!),
                if (hearing.firNumber != null)
                  _MetaChip(label: 'FIR: ${hearing.firNumber}'),
                if (hearing.policeStation != null)
                  _MetaChip(label: hearing.policeStation!),
                if (hearing.offence != null) _MetaChip(label: hearing.offence!),
              ],
            ),
            if (hearing.lastOutcome != null &&
                hearing.lastOutcome!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Status: ${hearing.lastOutcome}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (hearing.isNew || hearing.dateChanged || linked) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  if (hearing.isNew)
                    _StatusChip(
                      label: 'NEW',
                      background: cs.tertiaryContainer,
                      foreground: cs.onTertiaryContainer,
                    ),
                  if (hearing.dateChanged)
                    _StatusChip(
                      label: hearing.previousHearingDate != null
                          ? 'MOVED from ${_fmt(hearing.previousHearingDate!)}'
                          : 'DATE CHANGED',
                      background: cs.errorContainer,
                      foreground: cs.onErrorContainer,
                      icon: Icons.event_repeat,
                    ),
                  if (linked)
                    _StatusChip(
                      label: 'LINKED',
                      background: cs.secondaryContainer,
                      foreground: cs.onSecondaryContainer,
                      icon: Icons.link,
                    ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: linked
                  ? [
                      if (hearing.dateChanged)
                        TextButton.icon(
                          onPressed: () => actions.onUpdateLinked(hearing),
                          icon: const Icon(Icons.event_repeat, size: 16),
                          label: const Text('Update case'),
                        ),
                      TextButton.icon(
                        onPressed: () =>
                            actions.onOpenCase(hearing.localCaseId!),
                        icon: const Icon(Icons.folder_open, size: 16),
                        label: const Text('Open case'),
                      ),
                    ]
                  : [
                      TextButton.icon(
                        onPressed: () => actions.onLinkCase(hearing),
                        icon: const Icon(Icons.link, size: 16),
                        label: const Text('Link'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => actions.onCreateCase(hearing),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Create case'),
                      ),
                    ],
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(String iso) {
    final d = DateTime.tryParse(iso);
    return d != null ? DateFormat('dd MMM yyyy').format(d) : iso;
  }
}

// ─── Small shared widgets ─────────────────────────────────────────────────

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
  });
  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: foreground,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.message});
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      color: cs.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 40, color: cs.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      color: cs.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, color: cs.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: cs.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RetryCard extends StatelessWidget {
  const _RetryCard({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off,
              size: 40,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.tonal(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

/// Searchable picker to link a result to an existing case.
class _CasePickerSheet extends StatefulWidget {
  const _CasePickerSheet({required this.cases});
  final List<Case> cases;

  @override
  State<_CasePickerSheet> createState() => _CasePickerSheetState();
}

class _CasePickerSheetState extends State<_CasePickerSheet> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = _query.text.trim().toLowerCase();
    final filtered = q.isEmpty
        ? widget.cases
        : widget.cases
              .where(
                (c) =>
                    c.title.toLowerCase().contains(q) ||
                    (c.registrationNumber?.toLowerCase().contains(q) ??
                        false) ||
                    (c.clientName?.toLowerCase().contains(q) ?? false),
              )
              .toList();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Link to case',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _query,
                autofocus: true,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Search by title, reg no, or client',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        'No matching cases',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (ctx, i) {
                        final c = filtered[i];
                        return ListTile(
                          leading: const Icon(Icons.folder_outlined),
                          title: Text(
                            c.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            [
                              if (c.registrationNumber != null)
                                c.registrationNumber!,
                              if (c.clientName != null) c.clientName!,
                              c.status,
                            ].join(' • '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => Navigator.of(ctx).pop(c.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Recent sync attempts — every success and failure leaves a visible trail.
class _SyncHistorySheet extends StatelessWidget {
  const _SyncHistorySheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              'Sync History',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<SyncLog>>(
              stream: AppDatabase.instance.watchRecentSyncLogs(),
              builder: (ctx, snapshot) {
                final logs = snapshot.data ?? const <SyncLog>[];
                if (snapshot.connectionState == ConnectionState.waiting &&
                    logs.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (logs.isEmpty) {
                  return Center(
                    child: Text(
                      'No syncs yet',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: logs.length,
                  itemBuilder: (ctx, i) {
                    final log = logs[i];
                    final when = DateTime.tryParse(log.ranAt);
                    final sourceLabel = log.source == 'lhc'
                        ? 'LHC'
                        : 'DSJ Punjab';
                    return ListTile(
                      dense: true,
                      leading: Icon(
                        log.success
                            ? Icons.check_circle_outline
                            : Icons.error_outline,
                        color: log.success ? cs.primary : cs.error,
                      ),
                      title: Text(
                        log.success
                            ? '$sourceLabel — ${log.foundCount} found'
                                  '${log.newCount > 0 ? ', ${log.newCount} new' : ''}'
                                  '${log.changedCount > 0 ? ', ${log.changedCount} moved' : ''}'
                            : '$sourceLabel — failed',
                      ),
                      subtitle: Text(
                        [
                          if (when != null)
                            DateFormat('dd MMM yyyy, hh:mm a').format(when),
                          if (!log.success && log.message != null) log.message!,
                        ].join('\n'),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      isThreeLine: !log.success && log.message != null,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
