import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../database/app_database.dart';
import '../../services/hearing_reminder_service.dart';
import '../../utils/constants.dart';
import '../deadlines/deadlines_screen.dart';
import '../documents/document_folder_screen.dart';
import '../fees/fees_screen.dart';
import '../hearings/add_edit_hearing_screen.dart';
import '../hearings/hearing_detail_screen.dart';
import 'add_edit_case_screen.dart';
import 'case_contacts_section.dart';

class CaseDetailScreen extends StatefulWidget {
  const CaseDetailScreen({super.key, required this.caseId});

  final int caseId;

  @override
  State<CaseDetailScreen> createState() => _CaseDetailScreenState();
}

class _CaseDetailScreenState extends State<CaseDetailScreen>
    with SingleTickerProviderStateMixin {
  Case? _case;
  Court? _court;
  bool _loading = true;
  late TabController _tabController;

  // Stream instances are created once; rebuilds (e.g. selection toggles) must
  // not re-open database queries. Tab *content* streams are only subscribed
  // when their tab is actually visited — the labels watch cheap COUNTs.
  late final Stream<int> _docFolderCount = AppDatabase.instance
      .watchDocumentFolderCountForCase(widget.caseId);
  late final Stream<int> _hearingCount = AppDatabase.instance
      .watchHearingCountForCase(widget.caseId);
  late final Stream<List<Hearing>> _hearingsStream = AppDatabase.instance
      .watchHearingsForCase(widget.caseId);
  late final Stream<List<DocumentFolder>> _foldersStream = AppDatabase.instance
      .watchDocumentFoldersForCase(widget.caseId);
  late final Stream<Map<int, int>> _imageCounts = AppDatabase.instance
      .watchImageCountsByFolder(widget.caseId);
  late final Stream<List<Payment>> _paymentsStream = AppDatabase.instance
      .watchPaymentsForCase(widget.caseId);
  late final Stream<List<CaseDeadline>> _deadlinesStream = AppDatabase.instance
      .watchDeadlinesForCase(widget.caseId);

  final Set<int> _selectedHearingIds = {};
  final Set<int> _selectedFolderIds = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          _selectedHearingIds.clear();
          _selectedFolderIds.clear();
        });
      }
    });
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final c = await AppDatabase.instance.getCaseById(widget.caseId);
    Court? court;
    if (c?.courtId != null) {
      court = await AppDatabase.instance.getCourtById(c!.courtId!);
    }
    if (mounted) {
      setState(() {
        _case = c;
        _court = court;
        _loading = false;
      });
    }
  }

  Future<void> _edit() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            AddEditCaseScreen(caseId: widget.caseId, onSaved: _load),
      ),
    );
    if (mounted) _load();
  }

  Future<void> _delete() async {
    HapticFeedback.mediumImpact();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete case?'),
        content: const Text(
          'This will permanently delete the case and any related hearings and documents. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true || _case == null) return;
    // Cancel reminders for the case's hearings before the cascade delete.
    final hearings = await AppDatabase.instance.getHearingsForCase(_case!.id);
    for (final h in hearings) {
      await HearingReminderService.instance.cancelForHearing(h.id);
    }
    await AppDatabase.instance.deleteCase(_case!);
    if (mounted) Navigator.of(context).pop(true);
  }

  void _deleteSelectedHearings() async {
    if (_selectedHearingIds.isEmpty) return;
    for (final id in _selectedHearingIds) {
      final h = await AppDatabase.instance.getHearingById(id);
      if (h != null) {
        await AppDatabase.instance.deleteHearing(h);
        await HearingReminderService.instance.cancelForHearing(id);
      }
    }
    setState(() => _selectedHearingIds.clear());
  }

  void _deleteSelectedFolders() async {
    if (_selectedFolderIds.isEmpty) return;
    for (final id in _selectedFolderIds) {
      final f = await AppDatabase.instance.getDocumentFolderById(id);
      if (f != null) await AppDatabase.instance.deleteDocumentFolder(f);
    }
    setState(() => _selectedFolderIds.clear());
  }

  PreferredSizeWidget _buildAppBar(Case c) {
    if (_tabController.index == 1 && _selectedHearingIds.isNotEmpty) {
      return AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => setState(() => _selectedHearingIds.clear()),
        ),
        title: Text('${_selectedHearingIds.length} Selected'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Delete selected',
            onPressed: _deleteSelectedHearings,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: _buildTabBar(),
        ),
      );
    }

    if (_tabController.index == 2 && _selectedFolderIds.isNotEmpty) {
      return AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => setState(() => _selectedFolderIds.clear()),
        ),
        title: Text('${_selectedFolderIds.length} Selected'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Delete selected',
            onPressed: _deleteSelectedFolders,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: _buildTabBar(),
        ),
      );
    }

    return AppBar(
      title: Text(c.title),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: _buildTabBar(),
      ),
      actions: _tabController.index == 0
          ? [
              IconButton(
                onPressed: _share,
                icon: const Icon(Icons.share_outlined),
                tooltip: 'Share summary',
              ),
              IconButton(
                onPressed: _edit,
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit',
              ),
              IconButton(
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline_rounded),
                tooltip: 'Delete',
              ),
            ]
          : null,
    );
  }

  /// Case summary a lawyer can drop into WhatsApp for a client or colleague.
  Future<void> _share() async {
    final c = _case;
    if (c == null) return;
    HapticFeedback.selectionClick();
    final hearings = await AppDatabase.instance.getHearingsForCase(c.id);
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final upcoming =
        hearings.where((h) => h.hearingDate.compareTo(today) >= 0).toList()
          ..sort((a, b) => a.hearingDate.compareTo(b.hearingDate));

    final lines = <String>[
      c.title,
      if (c.registrationNumber != null) 'Case No: ${c.registrationNumber}',
      if (c.caseType != null) 'Type: ${c.caseType}',
      'Status: ${c.status}',
      if (_court != null) 'Court: ${_court!.name}',
      if (c.bench != null) 'Bench: ${c.bench}',
      if (upcoming.isNotEmpty)
        'Next hearing: ${DateFormat(AppConstants.dateFormatPattern).format(DateTime.parse(upcoming.first.hearingDate))}'
            '${upcoming.first.purpose != null ? ' (${upcoming.first.purpose})' : ''}',
      '',
      'Shared via Advocato',
    ];
    await Share.share(lines.join('\n'));
  }

  Future<void> _callClient(String phone) async {
    HapticFeedback.selectionClick();
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the phone dialer')),
      );
    }
  }

  Widget _buildTabBar() {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AdvocatoRadius.large),
      ),
      padding: const EdgeInsets.all(4),
      height: 48,
      child: TabBar(
        controller: _tabController,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
          border: Border.all(
            color: colorScheme.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 13,
        ),
        tabs: [
          const Tab(text: 'Overview'),
          Tab(
            child: StreamBuilder<int>(
              stream: _docFolderCount,
              builder: (ctx, snap) => Text('Documents (${snap.data ?? 0})'),
            ),
          ),
          Tab(
            child: StreamBuilder<int>(
              stream: _hearingCount,
              builder: (ctx, snap) => Text('Hearings (${snap.data ?? 0})'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Case')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_case == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Case')),
        body: const Center(child: Text('Case not found')),
      );
    }
    final c = _case!;
    final dateFiledStr = c.dateFiled != null && c.dateFiled!.isNotEmpty
        ? DateFormat(
            AppConstants.dateFormatPattern,
          ).format(DateTime.parse(c.dateFiled!))
        : '—';

    return Scaffold(
      appBar: _buildAppBar(c),
      body: TabBarView(
        controller: _tabController,
        children: [
          _overviewTab(c, dateFiledStr),
          _documentsTab(),
          _hearingsTab(),
        ],
      ),
    );
  }

  Widget _overviewTab(Case c, String dateFiledStr) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _section('Case', [
          _row('Title', c.title),
          _row('Type', c.caseType ?? '—'),
          _row('Status', c.status),
          _row('Registration number', c.registrationNumber ?? '—'),
          _row('Date filed', dateFiledStr),
          if (c.notes != null && c.notes!.isNotEmpty) _row('Notes', c.notes!),
        ]),
        _section('Client', [
          _row('Name', c.clientName ?? '—'),
          _row('Contact', c.clientPhone ?? '—'),
          if (c.clientPhone != null && c.clientPhone!.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.tonalIcon(
                  onPressed: () => _callClient(c.clientPhone!),
                  icon: const Icon(Icons.call, size: 18),
                  label: const Text('Call client'),
                ),
              ),
            ),
        ]),
        CaseContactsSection(caseId: widget.caseId),
        const SizedBox(height: 24),
        _feesCard(c),
        const SizedBox(height: 12),
        _deadlinesCard(),
        const SizedBox(height: 24),
        _section('Court', [
          _row('Court', _court?.name ?? '—'),
          _row('Level', _court?.hierarchy ?? '—'),
          _row('City', _court?.city ?? '—'),
          _row('Bench', c.bench ?? '—'),
          _row('Courtroom', c.courtroomNumber ?? '—'),
        ]),
      ],
    );
  }

  /// Compact fees summary that drills into the full ledger — keeps the
  /// overview uncluttered while surfacing the outstanding balance.
  Widget _feesCard(Case c) {
    final money = NumberFormat.currency(
      locale: 'en_PK',
      symbol: 'Rs ',
      decimalDigits: 0,
    );
    final cs = Theme.of(context).colorScheme;
    return StreamBuilder<List<Payment>>(
      stream: _paymentsStream,
      builder: (context, snap) {
        final received = (snap.data ?? [])
            .where((p) => p.kind == 'fee_received')
            .fold<double>(0, (a, p) => a + p.amount);
        final agreed = c.feeAgreed ?? 0;
        final outstanding = agreed - received;
        final subtitle = agreed > 0
            ? '${money.format(received)} received • ${money.format(outstanding)} outstanding'
            : 'Set the agreed fee and track payments';
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: cs.primaryContainer,
              child: Icon(
                Icons.payments_outlined,
                color: cs.onPrimaryContainer,
              ),
            ),
            title: const Text('Fees & payments'),
            subtitle: Text(subtitle),
            trailing: outstanding > 0 && agreed > 0
                ? Text(
                    money.format(outstanding),
                    style: TextStyle(
                      color: cs.error,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : const Icon(Icons.chevron_right),
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => FeesScreen(caseId: widget.caseId),
                ),
              );
              if (mounted) _load();
            },
          ),
        );
      },
    );
  }

  Widget _deadlinesCard() {
    final cs = Theme.of(context).colorScheme;
    return StreamBuilder<List<CaseDeadline>>(
      stream: _deadlinesStream,
      builder: (context, snap) {
        final open = (snap.data ?? []).where((d) => !d.completed).toList()
          ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
        String subtitle;
        Color? accent;
        if (open.isEmpty) {
          subtitle = 'Track appeal windows & limitation dates';
        } else {
          final next = open.first;
          final due = DateTime.tryParse(next.dueDate);
          final days = due != null
              ? DateTime(
                  due.year,
                  due.month,
                  due.day,
                ).difference(DateTime.now()).inDays
              : null;
          subtitle = days != null
              ? '${next.title} — ${days < 0 ? 'overdue' : 'in $days day${days == 1 ? '' : 's'}'}'
              : next.title;
          if (days != null && days <= 10) accent = cs.error;
        }
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: cs.tertiaryContainer,
              child: Icon(
                Icons.event_available_outlined,
                color: cs.onTertiaryContainer,
              ),
            ),
            title: const Text('Deadlines & appeals'),
            subtitle: Text(
              subtitle,
              style: accent != null ? TextStyle(color: accent) : null,
            ),
            trailing: open.isNotEmpty
                ? CircleAvatar(
                    radius: 12,
                    backgroundColor: accent ?? cs.tertiary,
                    child: Text(
                      '${open.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => DeadlinesScreen(caseId: widget.caseId),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _hearingsTab() {
    return StreamBuilder<List<Hearing>>(
      stream: _hearingsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final list = snapshot.data ?? [];
        list.sort((a, b) => b.hearingDate.compareTo(a.hearingDate));

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Case Hearings',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute<bool>(
                          builder: (_) => AddEditHearingScreen(
                            caseId: widget.caseId,
                            onSaved: () => setState(() {}),
                          ),
                        ),
                      );
                      if (mounted) setState(() {});
                    },
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add Hearing'),
                  ),
                ],
              ),
            ),
            if (list.isNotEmpty && _selectedHearingIds.isNotEmpty)
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedHearingIds.addAll(list.map((e) => e.id));
                  });
                },
                child: const Text('Select All'),
              ),
            Expanded(
              child: list.isEmpty
                  ? const Center(
                      child: Text(
                        'No hearings yet. Tap Add Hearing to add one.',
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      children: list.map((h) => _hearingTile(h)).toList(),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _documentsTab() {
    return StreamBuilder<List<DocumentFolder>>(
      stream: _foldersStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        final folders = snapshot.data ?? [];
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Case Documents',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: _showNewFolderDialog,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add Document'),
                  ),
                ],
              ),
            ),
            if (folders.isNotEmpty && _selectedFolderIds.isNotEmpty)
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedFolderIds.addAll(folders.map((e) => e.id));
                  });
                },
                child: const Text('Select All'),
              ),
            Expanded(
              child: folders.isEmpty
                  ? const Center(
                      child: Text(
                        'No document folders yet. Tap New folder to add one.',
                      ),
                    )
                  : StreamBuilder<Map<int, int>>(
                      stream: _imageCounts,
                      builder: (context, countSnap) {
                        final counts = countSnap.data ?? const <int, int>{};
                        return ListView.separated(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          itemCount: folders.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final folder = folders[index];
                            final isSelected = _selectedFolderIds.contains(
                              folder.id,
                            );
                            final count = counts[folder.id] ?? 0;
                            return Card(
                              color: isSelected
                                  ? Theme.of(
                                      context,
                                    ).colorScheme.primaryContainer
                                  : null,
                              child: ListTile(
                                leading: const Icon(Icons.folder_outlined),
                                title: Text(folder.name),
                                subtitle: Text(
                                  count == 1 ? '1 image' : '$count images',
                                ),
                                trailing: isSelected
                                    ? const Icon(Icons.check_circle_rounded)
                                    : const Icon(Icons.chevron_right_rounded),
                                onLongPress: () {
                                  setState(() {
                                    if (isSelected) {
                                      _selectedFolderIds.remove(folder.id);
                                    } else {
                                      _selectedFolderIds.add(folder.id);
                                    }
                                  });
                                },
                                onTap: () {
                                  if (_selectedFolderIds.isNotEmpty) {
                                    setState(() {
                                      if (isSelected) {
                                        _selectedFolderIds.remove(folder.id);
                                      } else {
                                        _selectedFolderIds.add(folder.id);
                                      }
                                    });
                                    return;
                                  }
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => DocumentFolderScreen(
                                        folderId: folder.id,
                                        folderName: folder.name,
                                        caseId: widget.caseId,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showNewFolderDialog() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New folder'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Folder name',
            hintText: 'e.g. Evidence, Contracts',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if (name != null && name.isNotEmpty && mounted) {
      await AppDatabase.instance.insertDocumentFolder(
        DocumentFoldersCompanion.insert(
          caseId: widget.caseId,
          name: name,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
      setState(() {});
    }
  }

  Widget _hearingTile(Hearing h) {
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

    final isSelected = _selectedHearingIds.contains(h.id);

    return Card(
      color: isSelected ? Theme.of(context).colorScheme.primaryContainer : null,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(h.purpose ?? 'Hearing'),
        subtitle: Text('$dateStr • $timeStr'),
        trailing: isSelected
            ? const Icon(Icons.check_circle_rounded)
            : const Icon(Icons.chevron_right_rounded),
        onLongPress: () {
          setState(() {
            if (isSelected) {
              _selectedHearingIds.remove(h.id);
            } else {
              _selectedHearingIds.add(h.id);
            }
          });
        },
        onTap: () async {
          if (_selectedHearingIds.isNotEmpty) {
            setState(() {
              if (isSelected) {
                _selectedHearingIds.remove(h.id);
              } else {
                _selectedHearingIds.add(h.id);
              }
            });
            return;
          }
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => HearingDetailScreen(
                hearingId: h.id,
                caseId: widget.caseId,
                onDeleted: () => setState(() {}),
              ),
            ),
          );
          if (mounted) setState(() {});
        },
      ),
    );
  }

  Widget _section(String title, List<Widget> rows) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
              border: Border.all(
                color: Theme.of(
                  context,
                ).colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
              color: Theme.of(context).colorScheme.surfaceContainerLowest,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: rows,
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
