import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../../database/app_database.dart';
import '../../services/court_sync_service.dart';
import '../../services/profile_service.dart';
import '../../utils/constants.dart';
import '../hearings/hearings_screen.dart';

enum _SelectedCourt { lhc, dsj, all }

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key, this.largeText = false});

  final bool largeText;

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  _SelectedCourt _selectedCourt = _SelectedCourt.all;

  bool _loading = true;
  List<ActivityLogData> _recentActivity = [];
  List<Hearing> _upcomingHearings = [];
  Map<int, String> _caseTitles = {};
  String _lawyerCnic = '';
  DateTime? _lhcLastSync;
  DateTime? _dsjLastSync;
  bool _syncingLhc = false;
  bool _syncingDsj = false;
  int _totalCases = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final db = AppDatabase.instance;
    final profile = await ProfileService.instance.getProfile();

    final activity = await db.getRecentActivityLog(limit: 50);
    final upcoming = await db.getUpcomingHearings();
    final allCases = await db.getAllCases();

    final caseIds = upcoming.map((h) => h.caseId).toSet();
    final titles = <int, String>{};
    for (final id in caseIds) {
      final c = await db.getCaseById(id);
      if (c != null) titles[id] = c.title;
    }

    final lhcSync = await CourtSyncService.instance.getLastSyncTime(
      CourtSyncSource.lhc,
    );
    final dsjSync = await CourtSyncService.instance.getLastSyncTime(
      CourtSyncSource.dsjPunjab,
    );

    if (mounted) {
      setState(() {
        _recentActivity = activity;
        _upcomingHearings = upcoming;
        _caseTitles = titles;
        _lawyerCnic = profile.cnic;
        _lhcLastSync = lhcSync;
        _dsjLastSync = dsjSync;
        _totalCases = allCases.length;
        _loading = false;
      });
    }
  }

  Future<void> _syncLhc() async {
    if (_lawyerCnic.isEmpty) {
      _showNoCnicDialog();
      return;
    }
    setState(() => _syncingLhc = true);
    await CourtSyncService.instance.syncLhc(_lawyerCnic);
    final sync = await CourtSyncService.instance.getLastSyncTime(
      CourtSyncSource.lhc,
    );
    if (mounted) {
      setState(() {
        _lhcLastSync = sync;
        _syncingLhc = false;
      });
    }
  }

  Future<void> _syncDsj() async {
    if (_lawyerCnic.isEmpty) {
      _showNoCnicDialog();
      return;
    }
    setState(() => _syncingDsj = true);
    await CourtSyncService.instance.syncDsj(cnic: _lawyerCnic);
    final sync = await CourtSyncService.instance.getLastSyncTime(
      CourtSyncSource.dsjPunjab,
    );
    if (mounted) {
      setState(() {
        _dsjLastSync = sync;
        _syncingDsj = false;
      });
    }
  }

  void _showNoCnicDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('CNIC Required'),
        content: const Text(
          'Add your CNIC in Profile settings to sync court records.',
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

  List<ActivityLogData> get _filteredActivity {
    if (_selectedCourt == _SelectedCourt.all) return _recentActivity;
    return _recentActivity;
  }

  List<Hearing> get _filteredHearings {
    return _upcomingHearings;
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Activity')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_overviewTab(cs), _historyTab(cs)],
      ),
    );
  }

  Widget _courtSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: _SelectedCourt.values.map((c) {
          final selected = _selectedCourt == c;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              avatar: Icon(
                c == _SelectedCourt.lhc
                    ? Icons.gavel
                    : c == _SelectedCourt.dsj
                    ? Icons.account_balance
                    : Icons.dashboard,
                size: 14,
              ),
              label: Text(_chipLabel(c)),
              selected: selected,
              onSelected: (_) => setState(() => _selectedCourt = c),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _chipLabel(_SelectedCourt c) {
    switch (c) {
      case _SelectedCourt.lhc:
        return 'LHC';
      case _SelectedCourt.dsj:
        return 'DSJ Punjab';
      case _SelectedCourt.all:
        return 'All Courts';
    }
  }

  // ── Overview Tab ──────────────────────────────────────────────────────────

  Widget _overviewTab(ColorScheme cs) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          _courtSelector(),
          const SizedBox(height: 12),
          _statsRow(cs),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Court Sync',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),
          _syncCard(
            cs,
            icon: Icons.gavel,
            title: 'Lahore High Court',
            subtitle: 'data.lhc.gov.pk',
            lastSync: _lhcLastSync,
            syncing: _syncingLhc,
            onSync: _syncLhc,
            color: cs.primary,
          ),
          const SizedBox(height: 8),
          _syncCard(
            cs,
            icon: Icons.account_balance,
            title: 'DSJ Punjab',
            subtitle: 'dsj.punjab.gov.pk',
            lastSync: _dsjLastSync,
            syncing: _syncingDsj,
            onSync: _syncDsj,
            color: cs.tertiary,
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Upcoming Hearings',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${_filteredHearings.length} total',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (_filteredHearings.isEmpty)
            _emptyCard(cs, Icons.event_available, 'No upcoming hearings')
          else
            ..._filteredHearings.take(5).map((h) => _hearingTile(cs, h)),
          if (_filteredHearings.length > 5)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const HearingsScreen()),
                  );
                },
                child: const Text('View all hearings'),
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _statsRow(ColorScheme cs) {
    final now = DateTime.now();
    final todayStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final todayCount = _upcomingHearings
        .where((h) => h.hearingDate == todayStr)
        .length;
    final overdue = _upcomingHearings
        .where((h) => h.hearingDate.compareTo(todayStr) < 0)
        .length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _statCard(
            cs,
            icon: Icons.folder_outlined,
            label: 'Cases',
            value: '$_totalCases',
            color: cs.primary,
          ),
          const SizedBox(width: 8),
          _statCard(
            cs,
            icon: Icons.calendar_today,
            label: 'Today',
            value: '$todayCount',
            color: cs.tertiary,
          ),
          const SizedBox(width: 8),
          _statCard(
            cs,
            icon: Icons.warning_amber_rounded,
            label: 'Overdue',
            value: '$overdue',
            color: cs.error,
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    ColorScheme cs, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          child: Column(
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 6),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ).animate().fadeIn(duration: 300.ms),
    );
  }

  Widget _syncCard(
    ColorScheme cs, {
    required IconData icon,
    required String title,
    required String subtitle,
    required DateTime? lastSync,
    required bool syncing,
    required VoidCallback onSync,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      lastSync != null
                          ? 'Last synced: ${DateFormat('dd MMM, hh:mm a').format(lastSync)}'
                          : subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: syncing ? null : onSync,
                icon: syncing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(Icons.sync, color: cs.primary),
                tooltip: 'Sync now',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hearingTile(ColorScheme cs, Hearing h) {
    final title = _caseTitles[h.caseId] ?? 'Case #${h.caseId}';
    final dateStr = h.hearingDate.length >= 10
        ? DateFormat(
            AppConstants.dateFormatPattern,
          ).format(DateTime.parse(h.hearingDate))
        : h.hearingDate;
    String timeStr = '—';
    if (h.hearingTime != null && h.hearingTime!.length >= 5) {
      final parts = h.hearingTime!.split(':');
      if (parts.length >= 2) {
        final hour = int.tryParse(parts[0]) ?? 0;
        final minute = int.tryParse(parts[1]) ?? 0;
        timeStr = TimeOfDay(hour: hour, minute: minute).format(context);
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      child: Card(
        child: ListTile(
          dense: true,
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: cs.secondaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.event, size: 18, color: cs.onSecondaryContainer),
          ),
          title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            '$dateStr • ${h.purpose ?? 'Hearing'}  $timeStr',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }

  // ── History Tab ───────────────────────────────────────────────────────────

  Widget _historyTab(ColorScheme cs) {
    final activity = _filteredActivity;

    if (activity.isEmpty) {
      return _emptyCard(cs, Icons.history, 'No recent activity');
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: activity.length,
        separatorBuilder: (_, _) => const SizedBox(height: 4),
        itemBuilder: (context, index) {
          final entry = activity[index];
          return _activityTile(cs, entry, index);
        },
      ),
    );
  }

  Widget _activityTile(ColorScheme cs, ActivityLogData entry, int index) {
    IconData icon;
    Color color;
    switch (entry.type) {
      case 'case_added':
        icon = Icons.folder_outlined;
        color = cs.primary;
        break;
      case 'hearing_added':
        icon = Icons.event_outlined;
        color = cs.tertiary;
        break;
      case 'document_uploaded':
        icon = Icons.upload_file_outlined;
        color = cs.brightness == Brightness.dark
            ? const Color(0xFF7FBF8C)
            : AdvocatoColors.success;
        break;
      case 'hearing_updated':
        icon = Icons.edit_calendar_outlined;
        color = cs.tertiary;
        break;
      case 'court_sync':
        icon = Icons.sync;
        color = cs.secondary;
        break;
      default:
        icon = Icons.circle;
        color = cs.onSurfaceVariant;
    }

    final timeStr = _formatActivityTime(entry.createdAt);

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        dense: true,
        leading: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        title: Text(
          entry.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        trailing: Text(
          timeStr,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
      ),
    ).animate().fadeIn(duration: 250.ms, delay: (index * 30).ms);
  }

  String _formatActivityTime(String iso) {
    try {
      final dt = DateTime.parse(iso);
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';
      return DateFormat('dd MMM').format(dt);
    } catch (_) {
      return '';
    }
  }

  Widget _emptyCard(ColorScheme cs, IconData icon, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: cs.secondaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(AdvocatoRadius.large),
              ),
              child: Icon(icon, size: 32, color: cs.secondary),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
