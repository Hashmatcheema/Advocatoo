import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';

import '../../database/app_database.dart';
import '../../utils/constants.dart';
import '../../widgets/feedback_overlay.dart';
import '../../widgets/skeleton_case_list.dart';
import '../../widgets/slidable_case_card.dart';
import '../case/add_edit_case_screen.dart';
import '../case/case_detail_screen.dart';
import 'package:flutter/services.dart';

enum _FilterMenuKind { type, status, court }

/// Home tab: case list with search, filter, FAB. Uses DB stream for reactive list.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onProfileTap,
    required this.onDashboardTap,
    required this.onAddCase,
    this.largeText = false,
  });

  final VoidCallback onProfileTap;
  final VoidCallback onDashboardTap;
  final VoidCallback onAddCase;
  final bool largeText;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String? _filterCaseType;
  String? _filterCourtLevel;
  String? _filterStatus;
  Timer? _debounce;
  
  final _typeSearchController = TextEditingController();
  final _typeSearchFocus = FocusNode();
  String _typeSearchQuery = '';

  final MenuController _typeMenuCtrl = MenuController();
  final MenuController _statusMenuCtrl = MenuController();
  final MenuController _courtMenuCtrl = MenuController();

  _FilterMenuKind? _openMenu;

  MenuController _ctrlFor(_FilterMenuKind kind) {
    switch (kind) {
      case _FilterMenuKind.type:
        return _typeMenuCtrl;
      case _FilterMenuKind.status:
        return _statusMenuCtrl;
      case _FilterMenuKind.court:
        return _courtMenuCtrl;
    }
  }

  void _toggleMenu(_FilterMenuKind kind) {
    // Optional polish: hide keyboard and remove SearchBar focus before opening menus.
    FocusManager.instance.primaryFocus?.unfocus();

    final target = _ctrlFor(kind);

    // Close any other open menu first.
    if (_openMenu != null && _openMenu != kind) {
      _ctrlFor(_openMenu!).close();
    }

    if (target.isOpen) {
      target.close();
      setState(() => _openMenu = null);
    } else {
      target.open();
      setState(() => _openMenu = kind);
    }
  }

  static const _sessionsCases = [
    'Sessions Cases',
    'Anti-rape Cases',
    'Appeal in Cases of Educational Institutions & Medical Colleges',
    'Appeal in Commercial Cases',
    'Application for Restoration of Appeals/suits/revisions/applications',
    'Application for Setting aside Ex-parte Decrees/Orders (S)',
    'Application u/s 12(2) of CPC (S)',
    'Application u/s 22-A & 22-B of Cr.P.C',
    'Application u/s 476 Cr.P.C',
    'Application u/s 491 of Cr.P.C',
    'Bail Application (S)',
    'Case Under PECA (S)',
    'Case Under Special & Local Law',
    'Civil Appeal',
    'Civil Appeal Against Judgement',
    'Civil Appeal Against Order',
    'Civil Case of Summary Nature Involving Evidence',
    'Civil Misc. (S)',
    'Civil Revision',
    'Complaint under Illegal Dispossession Act',
    'Criminal Appeal',
    'Criminal Appeals Against Judgement',
    'Criminal Appeals Against Order',
    'Criminal Misc. (S)',
    'Criminal Revision',
    'Election Petition (S)',
    'Electricity Criminal Cases',
    'Execution Petition (S)',
    'Family Appeal',
    'Harassment',
    'Hudood Cases',
    'Inquiry (S)',
    'Insurance Cases',
    'Labour Cases',
    'Money Laundering Act',
    'Murder Cases',
    'Narcotics Cases (S)',
    'Original Suit',
    'Other Cases (S)',
    'Other Sessions Cases',
    'Petition for Contempt of Court',
    'Rent Appeal',
    'STA Cases',
    'Sui Gas Civil Cases Petitions',
    'Sui Gas Criminal Cases',
    'Superdari (S)',
  ];

  static const _civilCases = [
    'Application for Succession Certificate',
    'Application u/s 12(2) of CPC (C)',
    'Applications for Restoration of Suit/Applications',
    'Applications for Setting-aside Ex-Parte Decrees/Orders (C)',
    'Cases of Educational Institutions & Medical Colleges',
    'Civil Misc. (C)',
    'Commercial Cases (C)',
    'Contempt of Court (C)',
    'Election Petition (C)',
    'Execution Petition (C)',
    'Family Cases',
    'Guardian Cases',
    'Inquiries (C)',
    'Insolvency Cases',
    'Land Acquisition Cases',
    'Objection Petitions',
    'Other Cases (C)',
    'Pauper Cases',
    'Regular Civil Suit',
    'Rent Cases',
    'Small Claim Cases',
  ];

  static const _magistrateCases = [
    'All types of Qalandras',
    'Application for constitution of Medical Board',
    'Bail Application (M)',
    'Cancellation of Reports',
    'Cases under PECA (M)',
    'Cases under Special & Local Law (M)',
    'Criminal Misc. (M)',
    'Discharge Reports',
    'Ist Class Cases under PPC',
    'Minor Offences',
    'Narcotics Cases (M)',
    'Other Cases (M)',
    'Sections 30 Cases under PPC',
    'Superdari (others)',
    'Superdari of Vehicles',
    'Traffic Challan',
    'Wildlife Act',
  ];

  static final _caseTypes = [
    ..._sessionsCases,
    ..._civilCases,
    ..._magistrateCases,
  ];
  static const _courtLevels = ['District Court', 'High Court', 'Supreme Court'];

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _typeSearchController.dispose();
    _typeSearchFocus.dispose();
    super.dispose();
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        systemOverlayStyle: Theme.of(context).brightness == Brightness.light
            ? const SystemUiOverlayStyle(statusBarColor: Colors.black, statusBarIconBrightness: Brightness.light)
            : const SystemUiOverlayStyle(statusBarColor: Colors.white, statusBarIconBrightness: Brightness.dark),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
        leading: Center(
          child: Tooltip(
            message: 'Profile',
            child: IconButton(
              onPressed: widget.onProfileTap,
              icon: CircleAvatar(
                radius: 16,
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: Icon(
                  Icons.person,
                  size: 18,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),
          ),
        ),
        title: Text(
          'Advocatoo',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: widget.onDashboardTap,
            icon: const Icon(Icons.dashboard_outlined),
            tooltip: 'Dashboard',
          ),
        ],
      ),
      body: Column(
        children: [
          _searchAndFilterBar(),
          Expanded(
            child: StreamBuilder<List<Case>>(
              stream: AppDatabase.instance.watchAllCases(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return SkeletonCaseList(
                    isLoading: true,
                    cases: const [],
                  );
                }
                var list = snapshot.data!;
                final query = _searchController.text.trim().toLowerCase();
                if (query.isNotEmpty) {
                  list = list
                      .where((c) => c.title.toLowerCase().contains(query))
                      .toList();
                }
                if (_filterCaseType != null) {
                  list = list.where((c) => c.caseType == _filterCaseType).toList();
                }
                if (_filterStatus != null) {
                  list = list.where((c) => c.status == _filterStatus).toList();
                }
                if (_filterCourtLevel != null) {
                  return FutureBuilder<List<Case>>(
                    future: _filterByCourtLevel(list),
                    builder: (ctx, asyncSnap) {
                      final filtered = asyncSnap.data ?? list;
                      return _buildRefreshableList(filtered);
                    },
                  );
                }
                return _buildRefreshableList(list);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRefreshableList(List<Case> list) {
    if (list.isEmpty) return _emptyState();
    return RefreshIndicator(
      onRefresh: () async {
        // Force stream to re-evaluate by briefly waiting.
        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted) setState(() {});
      },
      child: _caseList(list),
    );
  }

  Future<List<Case>> _filterByCourtLevel(List<Case> list) async {
    if (_filterCourtLevel == null) return list;
    final courtIds =
        await AppDatabase.instance.getCourtIdsByHierarchy(_filterCourtLevel!);
    return list
        .where((c) => c.courtId != null && courtIds.contains(c.courtId))
        .toList();
  }

  Widget _searchAndFilterBar() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        children: [
          SearchBar(
            controller: _searchController,
            hintText: 'Search by title',
            leading: const Icon(Icons.search),
            onChanged: _onSearchChanged,
            trailing: [
              if (_searchController.text.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.clear, size: 20),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                ),
            ],
            padding: const WidgetStatePropertyAll<EdgeInsets>(
              EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Row(
                    children: [
                      _filterMenuChip(
                        kind: _FilterMenuKind.type,
                        placeholderLabel: 'Type',
                        selectedValue: _filterCaseType,
                        options: _caseTypes,
                        searchable: true,
                        onSelected: (v) => setState(() => _filterCaseType = v),
                        onClear: () => setState(() => _filterCaseType = null),
                      ),
                      const SizedBox(width: 10),
                      _filterMenuChip(
                        kind: _FilterMenuKind.status,
                        placeholderLabel: 'Status',
                        selectedValue: _filterStatus,
                        options: const ['Active', 'Closed'],
                        onSelected: (v) => setState(() => _filterStatus = v),
                        onClear: () => setState(() => _filterStatus = null),
                      ),
                      const SizedBox(width: 10),
                      _filterMenuChip(
                        kind: _FilterMenuKind.court,
                        placeholderLabel: 'Court',
                        selectedValue: _filterCourtLevel,
                        options: _courtLevels,
                        onSelected: (v) => setState(() => _filterCourtLevel = v),
                        onClear: () => setState(() => _filterCourtLevel = null),
                      ),
                    ],
                  ),
                ),
              ),
              if (_filterCaseType != null || _filterStatus != null || _filterCourtLevel != null)
                TextButton(
                  onPressed: () {
                    setState(() {
                      _filterCaseType = null;
                      _filterStatus = null;
                      _filterCourtLevel = null;
                    });
                  },
                  child: const Text('Clear'),
                ),
            ],
          ).animate().fadeIn(duration: 180.ms),
        ],
      ),
    );
  }

  Widget _filterMenuChip({
    required _FilterMenuKind kind,
    required String placeholderLabel,
    required String? selectedValue,
    required List<String> options,
    required ValueChanged<String> onSelected,
    required VoidCallback onClear,
    bool searchable = false,
  }) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final selected = selectedValue != null;

    final controller = _ctrlFor(kind);

    // Rounded dropdown “card” style with black border and shadow
    final menuStyle = MenuStyle(
      elevation: const WidgetStatePropertyAll(10),
      shadowColor: const WidgetStatePropertyAll(Colors.black),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.black, width: 1.5),
        ),
      ),
      backgroundColor: WidgetStatePropertyAll(cs.surface),
    );

    final filteredOptions = searchable && _typeSearchQuery.isNotEmpty
        ? options.where((o) => o.toLowerCase().contains(_typeSearchQuery.toLowerCase())).toList()
        : options;

    final children = <Widget>[];

    if (searchable) {
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: SizedBox(
            width: 250,
            child: TextField(
              controller: _typeSearchController,
              focusNode: _typeSearchFocus,
              decoration: InputDecoration(
                hintText: 'Search cases...',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                prefixIcon: const Icon(Icons.search, size: 18),
              ),
              onChanged: (val) {
                setState(() => _typeSearchQuery = val);
              },
            ),
          ),
        ),
      );
    }

    // Build menu items using MenuItemButton
    children.addAll(filteredOptions.map((opt) {
      final isSelected = selectedValue == opt;

      return MenuItemButton(
        closeOnActivate: true,
        onPressed: () {
          onSelected(opt);
          controller.close();
        },
        child: Row(
          children: [
            SizedBox(
              width: 20,
              child: isSelected ? const Icon(Icons.check, size: 18) : const SizedBox.shrink(),
            ),
            const SizedBox(width: 8),
            Text(opt),
          ],
        ),
      );
    }).toList());

    return MenuAnchor(
      controller: controller,
      style: menuStyle,
      consumeOutsideTap: false,
      onOpen: () => setState(() => _openMenu = kind),
      onClose: () {
        if (_openMenu == kind) setState(() => _openMenu = null);
        if (searchable) {
          _typeSearchController.clear();
          setState(() => _typeSearchQuery = '');
        }
      },
      menuChildren: children,
      builder: (context, _, __) {
        return InputChip(
          elevation: selected ? 2 : 1,
          pressElevation: selected ? 3 : 2,
          shadowColor: cs.shadow.withAlpha(64),
          selectedShadowColor: cs.shadow.withAlpha(77),
          showCheckmark: false,
          backgroundColor: selected ? cs.secondaryContainer : cs.surface,
          selectedColor: cs.secondaryContainer,
          side: selected
              ? BorderSide.none
              : BorderSide(color: cs.outlineVariant.withAlpha(160)),
          shape: const StadiumBorder(),
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(selectedValue ?? placeholderLabel),
              const SizedBox(width: 2),
              Icon(
                Icons.arrow_drop_down,
                size: 18,
                color: selected ? cs.onSecondaryContainer : cs.onSurfaceVariant,
              ),
            ],
          ),
          onPressed: () => _toggleMenu(kind),
          onDeleted: selected ? onClear : null,
          deleteIcon: selected
              ? Icon(Icons.close, size: 18, color: cs.onSecondaryContainer)
              : null,
          tooltip: 'Filter by ${placeholderLabel.toLowerCase()}',
        );
      },
    );
  }

  Widget _emptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.work_outline_rounded,
              size: 80,
              color: Theme.of(context).colorScheme.primary.withAlpha(100),
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scaleXY(begin: 1.0, end: 1.06, duration: 1800.ms, curve: Curves.easeInOut),
            const SizedBox(height: 20),
            Text(
              'No cases yet',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the + button below to add your first case\nand start managing your legal practice.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0, duration: 400.ms),
      ),
    );
  }

  Widget _caseList(List<Case> list) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: list.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final c = list[index];
        return _CaseCardItem(
          caseRow: c,
          onEdit: () async {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AddEditCaseScreen(
                  caseId: c.id,
                  onSaved: () => setState(() {}),
                ),
              ),
            );
          },
          onDelete: () => _deleteCase(c),
        )
            .animate()
            .fadeIn(duration: 200.ms, delay: (index * 40).ms)
            .slideY(begin: 0.06, end: 0, duration: 220.ms, curve: Curves.easeOut);
      },
    );
  }

  Future<void> _deleteCase(Case c) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete case?'),
        content: const Text(
          'This will permanently delete the case and all its hearings and documents.',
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
    if (confirm == true) {
      await AppDatabase.instance.deleteCase(c);
      if (mounted) {
        showSuccessFeedback(context, 'Case "${c.title}" deleted');
        setState(() {});
      }
    }
  }
}

/// Individual case card with real-time next hearing + document count.
class _CaseCardItem extends StatelessWidget {
  const _CaseCardItem({
    required this.caseRow,
    required this.onEdit,
    required this.onDelete,
  });

  final Case caseRow;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final db = AppDatabase.instance;
    final c = caseRow;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return StreamBuilder<List<Hearing>>(
      stream: db.watchHearingsForCase(c.id),
      builder: (context, hearingSnap) {
        return StreamBuilder<List<DocumentFolder>>(
          stream: db.watchDocumentFoldersForCase(c.id),
          builder: (context, docSnap) {
            final hearings = hearingSnap.data ?? [];
            final docCount = docSnap.data?.length ?? 0;

            // Compute next hearing.
            final today = DateTime.now();
            final todayStr =
                '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
            final upcoming = hearings
                .where((h) => h.hearingDate.compareTo(todayStr) >= 0)
                .toList()
              ..sort((a, b) => a.hearingDate.compareTo(b.hearingDate));
            final nextHearing = upcoming.isNotEmpty ? upcoming.first : null;

            String subtitle;
            if (nextHearing != null) {
              try {
                final date = DateTime.parse(nextHearing.hearingDate);
                subtitle = 'Next: ${DateFormat(AppConstants.dateFormatPattern).format(date)}';
                if (nextHearing.purpose != null && nextHearing.purpose!.isNotEmpty) {
                  subtitle += ' • ${nextHearing.purpose}';
                }
              } catch (_) {
                subtitle = 'Next: ${nextHearing.hearingDate}';
              }
            } else {
              subtitle = 'No upcoming hearings';
            }

            return SlidableCaseCard(
              title: c.title,
              subtitle: subtitle,
              onEdit: onEdit,
              onDelete: onDelete,
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CaseDetailScreen(caseId: c.id),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(16),
                child: Card(
                  elevation: 0.5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                c.title,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (c.caseType != null && c.caseType!.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: _typeColor(c.caseType!, colorScheme),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  c.caseType!,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(Icons.event_rounded, size: 14, color: colorScheme.onSurfaceVariant),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                subtitle,
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (docCount > 0) ...[
                              const SizedBox(width: 8),
                              Icon(Icons.folder_outlined, size: 14, color: colorScheme.onSurfaceVariant),
                              const SizedBox(width: 3),
                              Text(
                                '$docCount',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (c.clientName != null && c.clientName!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.person_outline_rounded, size: 14, color: colorScheme.onSurfaceVariant),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  c.clientName!,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Color _typeColor(String type, ColorScheme cs) {
    switch (type) {
      case 'Civil':
        return cs.primary;
      case 'Criminal':
        return const Color(0xFFC62828);
      case 'Family':
        return const Color(0xFF6A1B9A);
      case 'Corporate':
        return const Color(0xFF00695C);
      default:
        return cs.tertiary;
    }
  }
}
