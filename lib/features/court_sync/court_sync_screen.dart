import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../../database/app_database.dart';
import '../../services/court_sync_service.dart';
import '../../services/hearing_reminder_service.dart';
import '../../services/profile_service.dart';
import '../../utils/constants.dart';
import '../../widgets/feedback_overlay.dart';
import '../case/add_edit_case_screen.dart';
import '../case/case_detail_screen.dart';

// ─── Search enums ────────────────────────────────────────────────────────────

enum _SearchCourt { lhc, dsj, both }

enum _SearchType { name, caseNumber, date, firNumber, judgment }

// ─── Screen ──────────────────────────────────────────────────────────────────

class CourtSyncScreen extends StatefulWidget {
  const CourtSyncScreen({super.key});

  @override
  State<CourtSyncScreen> createState() => _CourtSyncScreenState();
}

class _CourtSyncScreenState extends State<CourtSyncScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _loadingLhc = false;
  bool _loadingDsj = false;
  CourtSyncResult? _lhcResult;
  CourtSyncResult? _dsjResult;
  String _lawyerCnic = '';
  DateTime? _lhcLastSync;
  DateTime? _dsjLastSync;

  // Search tab state
  final _searchController = TextEditingController();
  _SearchCourt _searchCourt = _SearchCourt.lhc;
  _SearchType _searchType = _SearchType.name;
  bool _searching = false;
  CourtSyncResult? _searchResult;
  String? _searchLabel;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadProfile();
    _loadLastSyncTimes();
    _loadPersisted();
  }

  /// Show the last persisted sync results immediately so the screen is never
  /// empty when data is already known.
  Future<void> _loadPersisted() async {
    final lhc = await CourtSyncService.instance.getPersistedResults(
      CourtSyncSource.lhc,
    );
    final dsj = await CourtSyncService.instance.getPersistedResults(
      CourtSyncSource.dsjPunjab,
    );
    if (!mounted) return;
    setState(() {
      if (_lhcResult == null && lhc.isNotEmpty) {
        _lhcResult = CourtSyncResult(success: true, hearings: lhc);
      }
      if (_dsjResult == null && dsj.isNotEmpty) {
        _dsjResult = CourtSyncResult(success: true, hearings: dsj);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final profile = await ProfileService.instance.getProfile();
    if (mounted) setState(() => _lawyerCnic = profile.cnic);
  }

  Future<void> _loadLastSyncTimes() async {
    final lhc = await CourtSyncService.instance.getLastSyncTime(
      CourtSyncSource.lhc,
    );
    final dsj = await CourtSyncService.instance.getLastSyncTime(
      CourtSyncSource.dsjPunjab,
    );
    if (mounted) {
      setState(() {
        _lhcLastSync = lhc;
        _dsjLastSync = dsj;
      });
    }
  }

  Future<void> _syncLhc() async {
    if (_lawyerCnic.isEmpty) {
      _showNoCnicDialog();
      return;
    }
    setState(() => _loadingLhc = true);
    final result = await CourtSyncService.instance.syncLhc(_lawyerCnic);
    if (mounted) {
      setState(() {
        _lhcResult = result;
        _loadingLhc = false;
        _lhcLastSync = DateTime.now();
      });
      _showSyncSummary(result);
    }
  }

  Future<void> _syncDsj() async {
    if (_lawyerCnic.isEmpty) {
      _showNoCnicDialog();
      return;
    }
    setState(() => _loadingDsj = true);
    final result = await CourtSyncService.instance.syncDsj(cnic: _lawyerCnic);
    if (mounted) {
      setState(() {
        _dsjResult = result;
        _loadingDsj = false;
        _dsjLastSync = DateTime.now();
      });
      _showSyncSummary(result);
    }
  }

  void _showSyncSummary(CourtSyncResult result) {
    if (!result.success) return;
    final parts = <String>['${result.hearings.length} found'];
    if (result.newCount > 0) parts.add('${result.newCount} new');
    if (result.changedCount > 0) {
      parts.add('${result.changedCount} date change${result.changedCount == 1 ? '' : 's'}');
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Synced — ${parts.join(', ')}')),
    );
  }

  // ── Create / link case from a sync result ─────────────────────────────────

  CasePrefill _prefillFrom(CourtHearingResult h) {
    final notes = <String>[];
    if (h.firNumber != null) notes.add('FIR: ${h.firNumber}');
    if (h.offence != null) notes.add('Offence: ${h.offence}');
    if (h.policeStation != null) notes.add('Police Station: ${h.policeStation}');
    if (h.partyName != null) notes.add('Party: ${h.partyName}');
    if (h.lawyerName != null) notes.add('Counsel: ${h.lawyerName}');
    notes.add('Imported from ${h.sourceLabel} court sync');
    return CasePrefill(
      title: h.caseTitle,
      caseType: h.firNumber != null ? 'Criminal' : null,
      registrationNumber: h.caseNumber,
      bench: h.judgeName,
      clientName: h.partyName,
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

  /// Links a sync result to a local case and, when the court gave us an
  /// upcoming date the case doesn't have yet, creates that hearing with
  /// default reminders — one commit, no re-typing.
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
          ? 'Linked to case — hearing on ${_ddMmYyyy(date!)} added with reminders'
          : 'Linked to case',
    );
  }

  /// Re-reads persisted rows so cards refresh their linked/changed badges.
  Future<void> _loadPersistedIntoResults() async {
    final lhc = await CourtSyncService.instance.getPersistedResults(
      CourtSyncSource.lhc,
    );
    final dsj = await CourtSyncService.instance.getPersistedResults(
      CourtSyncSource.dsjPunjab,
    );
    if (!mounted) return;
    setState(() {
      if (lhc.isNotEmpty) {
        _lhcResult = CourtSyncResult(success: true, hearings: lhc);
      }
      if (dsj.isNotEmpty) {
        _dsjResult = CourtSyncResult(success: true, hearings: dsj);
      }
    });
  }

  void _openCase(int caseId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CaseDetailScreen(caseId: caseId)),
    );
  }

  /// For a linked record whose date the court moved: add the new date to the
  /// case (if missing) and clear the changed flag.
  Future<void> _updateLinkedCase(CourtHearingResult h) async {
    HapticFeedback.selectionClick();
    if (h.localCaseId == null) return;
    await _attachToCase(h, h.localCaseId!);
  }

  String _ddMmYyyy(String iso) {
    final d = DateTime.tryParse(iso);
    return d != null ? DateFormat(AppConstants.dateFormatPattern).format(d) : iso;
  }

  void _showSyncHistory() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => const _SyncHistorySheet(),
    );
  }

  Future<void> _runSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty && _searchType != _SearchType.date) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a search term first.')),
      );
      return;
    }

    setState(() {
      _searching = true;
      _searchResult = null;
    });

    CourtSyncResult? lhcRes;
    CourtSyncResult? dsjRes;

    if (_searchCourt == _SearchCourt.lhc || _searchCourt == _SearchCourt.both) {
      switch (_searchType) {
        case _SearchType.name:
          lhcRes = await CourtSyncService.instance.searchLhcByKeyword(query);
        case _SearchType.caseNumber:
          lhcRes = await CourtSyncService.instance.searchLhcByCaseNumber(query);
        case _SearchType.judgment:
          lhcRes = await CourtSyncService.instance.searchLhcJudgments(
            keyword: query,
          );
        case _SearchType.date:
          if (_lawyerCnic.isEmpty) {
            lhcRes = const CourtSyncResult(
              success: false,
              hearings: [],
              errorMessage:
                  'CNIC required for date-based hearing search. Add it in Profile.',
            );
          } else {
            lhcRes = await CourtSyncService.instance.syncLhc(
              _lawyerCnic,
              date: query,
            );
          }
        case _SearchType.firNumber:
          lhcRes = const CourtSyncResult(
            success: false,
            hearings: [],
            errorMessage: 'FIR search is only available for DSJ Punjab courts.',
          );
      }
    }

    if (_searchCourt == _SearchCourt.dsj || _searchCourt == _SearchCourt.both) {
      if (_lawyerCnic.isEmpty) {
        dsjRes = const CourtSyncResult(
          success: false,
          hearings: [],
          errorMessage:
              'CNIC required for DSJ Punjab search. Add it in Profile.',
        );
      } else {
        switch (_searchType) {
          case _SearchType.name:
            dsjRes = await CourtSyncService.instance.searchDsjByCriteria(
              cnic: _lawyerCnic,
              partyName: query,
            );
          case _SearchType.caseNumber:
            dsjRes = await CourtSyncService.instance.searchDsjByCriteria(
              cnic: _lawyerCnic,
              caseNumber: query,
            );
          case _SearchType.firNumber:
            dsjRes = await CourtSyncService.instance.searchDsjByCriteria(
              cnic: _lawyerCnic,
              firNo: query,
            );
          case _SearchType.date:
            dsjRes = await CourtSyncService.instance.syncDsj(
              cnic: _lawyerCnic,
              date: query,
            );
          case _SearchType.judgment:
            dsjRes = const CourtSyncResult(
              success: false,
              hearings: [],
              errorMessage:
                  'Judgment search is currently available for LHC only.',
            );
        }
      }
    }

    // Merge results if searching both courts
    if (!mounted) return;
    if (lhcRes != null && dsjRes != null) {
      final merged = [...lhcRes.hearings, ...dsjRes.hearings];
      final success = lhcRes.success || dsjRes.success;
      final err = (!lhcRes.success && !dsjRes.success)
          ? 'LHC: ${lhcRes.errorMessage}\nDSJ: ${dsjRes.errorMessage}'
          : null;
      setState(() {
        _searchResult = CourtSyncResult(
          success: success,
          hearings: merged,
          errorMessage: err,
          syncedAt: DateTime.now(),
        );
        _searching = false;
        _searchLabel = _buildSearchLabel(query);
      });
    } else {
      final res = lhcRes ?? dsjRes!;
      setState(() {
        _searchResult = res;
        _searching = false;
        _searchLabel = _buildSearchLabel(query);
      });
    }
  }

  String _buildSearchLabel(String query) {
    final courtLabel = _searchCourt == _SearchCourt.lhc
        ? 'LHC'
        : _searchCourt == _SearchCourt.dsj
        ? 'DSJ Punjab'
        : 'All Courts';
    final typeLabel = _searchTypeName(_searchType);
    return '$courtLabel › $typeLabel${query.isNotEmpty ? ': "$query"' : ''}';
  }

  void _showNoCnicDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('CNIC Required'),
        content: const Text(
          'Add your CNIC in Profile settings so the app can search court records on your behalf.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _navigateToProfile() => Navigator.pop(context);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Court Search'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Sync history',
            onPressed: _showSyncHistory,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.gavel, size: 18), text: 'LHC'),
            Tab(
              icon: Icon(Icons.account_balance, size: 18),
              text: 'DSJ Punjab',
            ),
            Tab(icon: Icon(Icons.search, size: 18), text: 'Search'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _MyHearingsTab(
            sourceName: 'Lahore High Court',
            description:
                'Searches data.lhc.gov.pk for your upcoming hearings using your CNIC.',
            cnic: _lawyerCnic,
            loading: _loadingLhc,
            result: _lhcResult,
            lastSync: _lhcLastSync,
            onSync: _syncLhc,
            onNavigateToProfile: _navigateToProfile,
            onCreateCase: _createCaseFrom,
            onLinkCase: _linkCaseFrom,
            onOpenCase: _openCase,
            onUpdateLinked: _updateLinkedCase,
          ),
          _MyHearingsTab(
            sourceName: 'DSJ Punjab',
            description:
                'Fetches your cause list from the District Sessions Judge Punjab API.',
            cnic: _lawyerCnic,
            loading: _loadingDsj,
            result: _dsjResult,
            lastSync: _dsjLastSync,
            onSync: _syncDsj,
            onNavigateToProfile: _navigateToProfile,
            onCreateCase: _createCaseFrom,
            onLinkCase: _linkCaseFrom,
            onOpenCase: _openCase,
            onUpdateLinked: _updateLinkedCase,
          ),
          _SearchTab(
            cnic: _lawyerCnic,
            searchController: _searchController,
            selectedCourt: _searchCourt,
            selectedType: _searchType,
            searching: _searching,
            result: _searchResult,
            searchLabel: _searchLabel,
            onCourtChanged: (c) => setState(() {
              _searchCourt = c;
              _searchResult = null;
            }),
            onTypeChanged: (t) => setState(() {
              _searchType = t;
              _searchResult = null;
            }),
            onSearch: _runSearch,
            onNavigateToProfile: _navigateToProfile,
            onCreateCase: _createCaseFrom,
            onLinkCase: _linkCaseFrom,
            onOpenCase: _openCase,
            onUpdateLinked: _updateLinkedCase,
          ),
        ],
      ),
    );
  }
}

// ─── My Hearings tab (existing CNIC-based sync) ───────────────────────────────

class _MyHearingsTab extends StatelessWidget {
  const _MyHearingsTab({
    required this.sourceName,
    required this.description,
    required this.cnic,
    required this.loading,
    required this.result,
    required this.lastSync,
    required this.onSync,
    required this.onNavigateToProfile,
    required this.onCreateCase,
    required this.onLinkCase,
    required this.onOpenCase,
    required this.onUpdateLinked,
  });

  final String sourceName;
  final String description;
  final String cnic;
  final bool loading;
  final CourtSyncResult? result;
  final DateTime? lastSync;
  final VoidCallback onSync;
  final VoidCallback onNavigateToProfile;
  final ValueChanged<CourtHearingResult> onCreateCase;
  final ValueChanged<CourtHearingResult> onLinkCase;
  final ValueChanged<int> onOpenCase;
  final ValueChanged<CourtHearingResult> onUpdateLinked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(AppConstants.screenPadding),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sourceName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                if (cnic.isEmpty)
                  _NoCnicBanner(onTap: onNavigateToProfile)
                else
                  Row(
                    children: [
                      Icon(Icons.badge_outlined, size: 16, color: cs.primary),
                      const SizedBox(width: 6),
                      Text(
                        'CNIC: ${_formatCnic(cnic)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                if (lastSync != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Last synced: ${DateFormat('dd MMM yyyy, hh:mm a').format(lastSync!)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: loading ? null : onSync,
                    icon: loading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.sync),
                    label: Text(loading ? 'Fetching…' : 'Sync My Hearings'),
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(duration: 300.ms),
        const SizedBox(height: 16),
        if (result != null) ...[
          if (!result!.success)
            _ErrorCard(message: result!.errorMessage ?? 'Unknown error')
          else if (result!.hearings.isEmpty)
            _EmptyCard(label: 'No upcoming hearings found on $sourceName.')
          else ...[
            Text(
              '${result!.hearings.length} hearing${result!.hearings.length == 1 ? '' : 's'} found',
              style: theme.textTheme.labelMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            ...result!.hearings.asMap().entries.map(
              (e) => _HearingCard(
                hearing: e.value,
                index: e.key,
                onCreateCase: onCreateCase,
                onLinkCase: onLinkCase,
                onOpenCase: onOpenCase,
                onUpdateLinked: onUpdateLinked,
              ),
            ),
          ],
        ] else
          _PlaceholderCard(
            icon: Icons.sync_outlined,
            message:
                'Tap "Sync My Hearings" to fetch your upcoming cases from $sourceName.',
          ),
      ],
    );
  }

  String _formatCnic(String raw) {
    final digits = raw.replaceAll('-', '');
    if (digits.length == 13) {
      return '${digits.substring(0, 5)}-${digits.substring(5, 12)}-${digits.substring(12)}';
    }
    return raw;
  }
}

// ─── Search tab ───────────────────────────────────────────────────────────────

class _SearchTab extends StatelessWidget {
  const _SearchTab({
    required this.cnic,
    required this.searchController,
    required this.selectedCourt,
    required this.selectedType,
    required this.searching,
    required this.result,
    required this.searchLabel,
    required this.onCourtChanged,
    required this.onTypeChanged,
    required this.onSearch,
    required this.onNavigateToProfile,
    required this.onCreateCase,
    required this.onLinkCase,
    required this.onOpenCase,
    required this.onUpdateLinked,
  });

  final String cnic;
  final TextEditingController searchController;
  final _SearchCourt selectedCourt;
  final _SearchType selectedType;
  final bool searching;
  final CourtSyncResult? result;
  final String? searchLabel;
  final ValueChanged<_SearchCourt> onCourtChanged;
  final ValueChanged<_SearchType> onTypeChanged;
  final VoidCallback onSearch;
  final VoidCallback onNavigateToProfile;
  final ValueChanged<CourtHearingResult> onCreateCase;
  final ValueChanged<CourtHearingResult> onLinkCase;
  final ValueChanged<int> onOpenCase;
  final ValueChanged<CourtHearingResult> onUpdateLinked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(AppConstants.screenPadding),
      children: [
        // ── Court selector ────────────────────────────────────────────────
        Text(
          'Search court',
          style: theme.textTheme.labelSmall?.copyWith(
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _SearchCourt.values.map((c) {
              final selected = selectedCourt == c;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(_courtLabel(c)),
                  selected: selected,
                  onSelected: (_) => onCourtChanged(c),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 14),

        // ── Search type selector ──────────────────────────────────────────
        Text(
          'Search by',
          style: theme.textTheme.labelSmall?.copyWith(
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _availableTypes(selectedCourt).map((t) {
              final selected = selectedType == t;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  avatar: Icon(_searchTypeIcon(t), size: 14),
                  label: Text(_searchTypeName(t)),
                  selected: selected,
                  onSelected: (_) => onTypeChanged(t),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 14),

        // ── Search input ──────────────────────────────────────────────────
        TextField(
          controller: searchController,
          decoration: InputDecoration(
            labelText: _inputLabel(selectedType),
            hintText: _inputHint(selectedType),
            border: const OutlineInputBorder(),
            prefixIcon: Icon(_searchTypeIcon(selectedType)),
            suffixIcon: searching
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
          ),
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => onSearch(),
          keyboardType: selectedType == _SearchType.date
              ? TextInputType.datetime
              : TextInputType.text,
        ),

        const SizedBox(height: 10),

        if (cnic.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _NoCnicBanner(onTap: onNavigateToProfile),
          ),

        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: searching ? null : onSearch,
            icon: const Icon(Icons.search),
            label: const Text('Search'),
          ),
        ),

        const SizedBox(height: 20),

        // ── Results ───────────────────────────────────────────────────────
        if (result != null) ...[
          if (searchLabel != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                searchLabel!,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
          if (!result!.success)
            _ErrorCard(message: result!.errorMessage ?? 'Unknown error')
          else if (result!.hearings.isEmpty)
            _EmptyCard(label: 'No results found for your search.')
          else ...[
            Text(
              '${result!.hearings.length} result${result!.hearings.length == 1 ? '' : 's'}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            ...result!.hearings.asMap().entries.map(
              (e) => _HearingCard(
                hearing: e.value,
                index: e.key,
                onCreateCase: onCreateCase,
                onLinkCase: onLinkCase,
                onOpenCase: onOpenCase,
                onUpdateLinked: onUpdateLinked,
              ),
            ),
          ],
        ] else
          _SearchSuggestionsCard(
            selectedType: selectedType,
            selectedCourt: selectedCourt,
          ),
      ],
    );
  }

  String _courtLabel(_SearchCourt c) {
    switch (c) {
      case _SearchCourt.lhc:
        return 'LHC';
      case _SearchCourt.dsj:
        return 'DSJ Punjab';
      case _SearchCourt.both:
        return 'All Courts';
    }
  }

  List<_SearchType> _availableTypes(_SearchCourt court) {
    if (court == _SearchCourt.dsj) {
      return [
        _SearchType.name,
        _SearchType.caseNumber,
        _SearchType.firNumber,
        _SearchType.date,
      ];
    }
    if (court == _SearchCourt.lhc) {
      return [
        _SearchType.name,
        _SearchType.caseNumber,
        _SearchType.date,
        _SearchType.judgment,
      ];
    }
    return [_SearchType.name, _SearchType.caseNumber, _SearchType.date];
  }

  String _inputLabel(_SearchType t) {
    switch (t) {
      case _SearchType.name:
        return 'Party / Lawyer name';
      case _SearchType.caseNumber:
        return 'Case number';
      case _SearchType.date:
        return 'Date (YYYY-MM-DD)';
      case _SearchType.firNumber:
        return 'FIR number';
      case _SearchType.judgment:
        return 'Keyword / Case number';
    }
  }

  String _inputHint(_SearchType t) {
    switch (t) {
      case _SearchType.name:
        return 'e.g. Tahir, Ali Khan, M/s. XYZ';
      case _SearchType.caseNumber:
        return 'e.g. W.P. 1234/2024 or 2024-001';
      case _SearchType.date:
        return '2026-06-15';
      case _SearchType.firNumber:
        return 'e.g. 45/2023';
      case _SearchType.judgment:
        return 'e.g. contract dispute or W.P. 1234/2024';
    }
  }
}

String _searchTypeName(_SearchType t) {
  switch (t) {
    case _SearchType.name:
      return 'Name';
    case _SearchType.caseNumber:
      return 'Case No';
    case _SearchType.date:
      return 'Date';
    case _SearchType.firNumber:
      return 'FIR No';
    case _SearchType.judgment:
      return 'Judgment';
  }
}

IconData _searchTypeIcon(_SearchType t) {
  switch (t) {
    case _SearchType.name:
      return Icons.person_search_outlined;
    case _SearchType.caseNumber:
      return Icons.tag;
    case _SearchType.date:
      return Icons.calendar_today_outlined;
    case _SearchType.firNumber:
      return Icons.local_police_outlined;
    case _SearchType.judgment:
      return Icons.description_outlined;
  }
}

// ─── Search Suggestions card ─────────────────────────────────────────────────

class _SearchSuggestionsCard extends StatelessWidget {
  const _SearchSuggestionsCard({
    required this.selectedType,
    required this.selectedCourt,
  });
  final _SearchType selectedType;
  final _SearchCourt selectedCourt;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    final scenarios = _scenarios(selectedCourt, selectedType);

    return Card(
      color: cs.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb_outline, size: 18, color: cs.tertiary),
                const SizedBox(width: 8),
                Text(
                  'What you can search',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: cs.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...scenarios.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.arrow_right, size: 16, color: cs.primary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        s,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _scenarios(_SearchCourt court, _SearchType type) {
    final lhcName = [
      'Search "Tahir" to find all LHC cases where Tahir is a party or lawyer',
      'Search "Muhammad Ali" to find cases involving parties with that name',
      'Search "W.P. 1234/2024" to look up a specific writ petition',
      'Search "Cr. Misc. 56/2025" to find a criminal miscellaneous petition',
      'Enter a date (e.g. 2026-06-20) to see all LHC hearings on that day',
      'Search judgments by keyword — e.g. "contract" or "custody"',
      'Search judgments by case number to read the full judgment text',
    ];
    final dsjName = [
      'Search "Khan" to find all DSJ cases where Khan appears as party',
      'Search by FIR number to track a criminal case from the police station',
      'Enter a case number to check next hearing date and stage',
      'Search by CNIC to find all cases linked to a person',
      'Enter a date to see the full cause list for District Courts Punjab',
    ];
    final allScenarios = [
      'Search across LHC and DSJ Punjab simultaneously using "All Courts"',
      'Look up a case number and find its status across both courts',
      'Find all cases where a party name appears in either court system',
    ];

    if (court == _SearchCourt.lhc) return lhcName;
    if (court == _SearchCourt.dsj) return dsjName;
    return [...allScenarios, ...lhcName.take(3), ...dsjName.take(3)];
  }
}

// ─── Shared sub-widgets ───────────────────────────────────────────────────────

class _NoCnicBanner extends StatelessWidget {
  const _NoCnicBanner({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: cs.errorContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              size: 16,
              color: cs.onErrorContainer,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'No CNIC set. Tap to add in Profile.',
                style: TextStyle(color: cs.onErrorContainer, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderCard extends StatelessWidget {
  const _PlaceholderCard({required this.icon, required this.message});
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
            Icon(icon, size: 48, color: cs.onSurfaceVariant),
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

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.check_circle_outline, color: cs.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(label)),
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

class _HearingCard extends StatelessWidget {
  const _HearingCard({
    required this.hearing,
    required this.index,
    required this.onCreateCase,
    required this.onLinkCase,
    required this.onOpenCase,
    required this.onUpdateLinked,
  });
  final CourtHearingResult hearing;
  final int index;
  final ValueChanged<CourtHearingResult> onCreateCase;
  final ValueChanged<CourtHearingResult> onLinkCase;
  final ValueChanged<int> onOpenCase;
  final ValueChanged<CourtHearingResult> onUpdateLinked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final hasDate = hearing.nextHearingDate != null;
    final isJudgment = hearing.judgmentDate != null;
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
                    if (isJudgment) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: cs.secondaryContainer,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'JUDGMENT',
                          style: TextStyle(
                            fontSize: 9,
                            color: cs.onSecondaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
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

                if (hasDate && !isJudgment)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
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
                          'Next: ${_formatDate(hearing.nextHearingDate!)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onTertiaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (hearing.nextHearingPurpose != null) ...[
                          const SizedBox(width: 6),
                          Text(
                            '• ${hearing.nextHearingPurpose}',
                            style: TextStyle(
                              fontSize: 11,
                              color: cs.onTertiaryContainer,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                if (isJudgment && hearing.judgmentDate != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: cs.secondaryContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.description_outlined,
                          size: 12,
                          color: cs.onSecondaryContainer,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Decided: ${_formatDate(hearing.judgmentDate!)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onSecondaryContainer,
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
                    if (hearing.courtName != null)
                      _MetaChip(label: hearing.courtName!),
                    if (hearing.judgeName != null)
                      _MetaChip(label: hearing.judgeName!),
                    if (hearing.firNumber != null)
                      _MetaChip(label: 'FIR: ${hearing.firNumber}'),
                    if (hearing.policeStation != null)
                      _MetaChip(label: hearing.policeStation!),
                    if (hearing.partyName != null)
                      _MetaChip(label: hearing.partyName!),
                    if (hearing.lawyerName != null)
                      _MetaChip(label: 'Adv. ${hearing.lawyerName}'),
                  ],
                ),

                if (hearing.lastOutcome != null &&
                    hearing.lastOutcome!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Last stage: ${hearing.lastOutcome}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],

                // Status signals from diff detection.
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
                              ? 'MOVED from ${_formatDate(hearing.previousHearingDate!)}'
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

                // Actions: turn court data into local case data.
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: linked
                      ? [
                          if (hearing.dateChanged)
                            TextButton.icon(
                              onPressed: () => onUpdateLinked(hearing),
                              icon: const Icon(Icons.event_repeat, size: 16),
                              label: const Text('Update case'),
                            ),
                          TextButton.icon(
                            onPressed: () => onOpenCase(hearing.localCaseId!),
                            icon: const Icon(Icons.folder_open, size: 16),
                            label: const Text('Open case'),
                          ),
                        ]
                      : [
                          TextButton.icon(
                            onPressed: () => onLinkCase(hearing),
                            icon: const Icon(Icons.link, size: 16),
                            label: const Text('Link to case'),
                          ),
                          FilledButton.tonalIcon(
                            onPressed: () => onCreateCase(hearing),
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('Create case'),
                          ),
                        ],
                ),
              ],
            ),
          ),
        )
        .animate(delay: Duration(milliseconds: 60 * index))
        .slideY(begin: 0.1, end: 0)
        .fadeIn();
  }

  String _formatDate(String iso) {
    try {
      final d = DateTime.parse(iso);
      return DateFormat('dd MMM yyyy').format(d);
    } catch (_) {
      return iso;
    }
  }
}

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

/// Searchable picker to link a sync result to an existing case.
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
                            DateFormat(
                              'dd MMM yyyy, hh:mm a',
                            ).format(when),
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
