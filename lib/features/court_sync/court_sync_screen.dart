import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../../services/court_sync_service.dart';
import '../../services/profile_service.dart';
import '../../utils/constants.dart';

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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadProfile();
    _loadLastSyncTimes();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final profile = await ProfileService.instance.getProfile();
    if (mounted) setState(() => _lawyerCnic = profile.cnic);
  }

  Future<void> _loadLastSyncTimes() async {
    final lhc = await CourtSyncService.instance.getLastSyncTime(CourtSyncSource.lhc);
    final dsj = await CourtSyncService.instance.getLastSyncTime(CourtSyncSource.dsjPunjab);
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
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Court Sync'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Lahore High Court'),
            Tab(text: 'DSJ Punjab'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _CourtTab(
            sourceName: 'Lahore High Court',
            description:
                'Searches data.lhc.gov.pk for your upcoming hearings using your CNIC.',
            cnic: _lawyerCnic,
            loading: _loadingLhc,
            result: _lhcResult,
            lastSync: _lhcLastSync,
            onSync: _syncLhc,
            onNavigateToProfile: _navigateToProfile,
          ),
          _CourtTab(
            sourceName: 'DSJ Punjab',
            description:
                'Queries the District Session Judge Punjab API for your cause list.',
            cnic: _lawyerCnic,
            loading: _loadingDsj,
            result: _dsjResult,
            lastSync: _dsjLastSync,
            onSync: _syncDsj,
            onNavigateToProfile: _navigateToProfile,
          ),
        ],
      ),
    );
  }

  void _navigateToProfile() {
    Navigator.pop(context);
    // Caller handles navigation to profile
  }
}

// ─── Individual tab ──────────────────────────────────────────────────────────

class _CourtTab extends StatelessWidget {
  const _CourtTab({
    required this.sourceName,
    required this.description,
    required this.cnic,
    required this.loading,
    required this.result,
    required this.lastSync,
    required this.onSync,
    required this.onNavigateToProfile,
  });

  final String sourceName;
  final String description;
  final String cnic;
  final bool loading;
  final CourtSyncResult? result;
  final DateTime? lastSync;
  final VoidCallback onSync;
  final VoidCallback onNavigateToProfile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.all(AppConstants.screenPadding),
      children: [
        // ── Header card ──────────────────────────────────────────────────
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sourceName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(description, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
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
                        style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                if (lastSync != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Last synced: ${DateFormat('dd MMM yyyy, hh:mm a').format(lastSync!)}',
                    style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: loading ? null : onSync,
                    icon: loading
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.sync),
                    label: Text(loading ? 'Fetching…' : 'Sync Now'),
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(duration: 300.ms),

        const SizedBox(height: 16),

        // ── Results ──────────────────────────────────────────────────────
        if (result != null) ...[
          if (!result!.success)
            _ErrorCard(message: result!.errorMessage ?? 'Unknown error')
          else if (result!.hearings.isEmpty)
            _EmptyCard(sourceName: sourceName)
          else ...[
            Text(
              '${result!.hearings.length} hearing${result!.hearings.length == 1 ? '' : 's'} found',
              style: theme.textTheme.labelMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            ...result!.hearings.asMap().entries.map(
              (e) => _HearingCard(
                hearing: e.value,
                index: e.key,
              ),
            ),
          ],
        ] else
          _InstructionsCard(sourceName: sourceName),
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

// ─── Sub-widgets ─────────────────────────────────────────────────────────────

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
            Icon(Icons.warning_amber_rounded, size: 16, color: cs.onErrorContainer),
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

class _InstructionsCard extends StatelessWidget {
  const _InstructionsCard({required this.sourceName});
  final String sourceName;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      color: cs.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(Icons.gavel_outlined, size: 48, color: cs.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              'Tap "Sync Now" to fetch your upcoming hearings from $sourceName.',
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
  const _EmptyCard({required this.sourceName});
  final String sourceName;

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
            Text('No upcoming hearings found on $sourceName.'),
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
  const _HearingCard({required this.hearing, required this.index});
  final CourtHearingResult hearing;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final hasDate = hearing.nextHearingDate != null;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    hearing.sourceLabel,
                    style: TextStyle(fontSize: 10, color: cs.onPrimaryContainer, fontWeight: FontWeight.bold),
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

            // Next date chip
            if (hasDate)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: cs.tertiaryContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.calendar_today, size: 12, color: cs.onTertiaryContainer),
                    const SizedBox(width: 4),
                    Text(
                      'Next: ${_formatDate(hearing.nextHearingDate!)}',
                      style: TextStyle(fontSize: 12, color: cs.onTertiaryContainer, fontWeight: FontWeight.w600),
                    ),
                    if (hearing.nextHearingPurpose != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        '• ${hearing.nextHearingPurpose}',
                        style: TextStyle(fontSize: 11, color: cs.onTertiaryContainer),
                      ),
                    ],
                  ],
                ),
              ),

            // Meta info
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
              ],
            ),

            if (hearing.lastOutcome != null && hearing.lastOutcome!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Last stage: ${hearing.lastOutcome}',
                style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    ).animate(delay: Duration(milliseconds: 60 * index)).slideY(begin: 0.1, end: 0).fadeIn();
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
      child: Text(label, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
    );
  }
}
