import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../app/theme/advocato_tokens.dart';
import '../../database/app_database.dart';
import '../../services/hearing_reminder_service.dart';
import '../../utils/constants.dart';
import '../../widgets/case_list_card.dart';
import '../../widgets/feedback_overlay.dart';
import '../../widgets/skeleton_case_list.dart';
import '../case/add_edit_case_screen.dart';
import '../case/case_detail_screen.dart';

enum _FilterMenuKind { type, status, court }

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
    FocusManager.instance.primaryFocus?.unfocus();

    final target = _ctrlFor(kind);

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
    _debounce = Timer(const Duration(milliseconds: 200), () {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Center(
          child: Tooltip(
            message: 'Profile',
            child: IconButton(
              onPressed: widget.onProfileTap,
              icon: CircleAvatar(
                radius: 16,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(
                  Icons.person,
                  size: 18,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
        ),
        title: Text(
          'Advocato',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
          ),
        ),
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
            child: StreamBuilder<List<CaseListItem>>(
              stream: AppDatabase.instance.watchCaseListItems(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SkeletonCaseList(isLoading: true, cases: []);
                }
                final list = _applyFilters(snapshot.data!);
                return _buildRefreshableList(list);
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Pure, synchronous filtering over the prepared view models — no extra
  /// database round-trips (court level is matched via the joined hierarchy).
  List<CaseListItem> _applyFilters(List<CaseListItem> source) {
    var list = source;
    final query = _searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      list = list.where((c) {
        return c.title.toLowerCase().contains(query) ||
            (c.clientName?.toLowerCase().contains(query) ?? false) ||
            (c.registrationNumber?.toLowerCase().contains(query) ?? false) ||
            (c.caseType?.toLowerCase().contains(query) ?? false) ||
            (c.notes?.toLowerCase().contains(query) ?? false);
      }).toList();
    }
    if (_filterCaseType != null) {
      list = list.where((c) => c.caseType == _filterCaseType).toList();
    }
    if (_filterStatus != null) {
      list = list
          .where((c) => (c.status ?? 'Active') == _filterStatus)
          .toList();
    }
    if (_filterCourtLevel != null) {
      list = list.where((c) => c.courtHierarchy == _filterCourtLevel).toList();
    }
    return list;
  }

  Widget _buildRefreshableList(List<CaseListItem> list) {
    if (list.isEmpty) return _emptyState();
    return RefreshIndicator(
      onRefresh: () async {
        HapticFeedback.mediumImpact();
        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted) setState(() {});
      },
      child: _caseList(list),
    );
  }

  Widget _searchAndFilterBar() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AdvocatoSpacing.lg,
        vertical: 6,
      ),
      child: Column(
        children: [
          SearchBar(
            controller: _searchController,
            hintText: 'Search cases, clients, numbers...',
            leading: Icon(Icons.search, color: colorScheme.onSurfaceVariant),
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
          ),
          const SizedBox(height: AdvocatoSpacing.sm),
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
                      const SizedBox(width: AdvocatoSpacing.sm),
                      _filterMenuChip(
                        kind: _FilterMenuKind.status,
                        placeholderLabel: 'Status',
                        selectedValue: _filterStatus,
                        options: const ['Active', 'Closed'],
                        onSelected: (v) => setState(() => _filterStatus = v),
                        onClear: () => setState(() => _filterStatus = null),
                      ),
                      const SizedBox(width: AdvocatoSpacing.sm),
                      _filterMenuChip(
                        kind: _FilterMenuKind.court,
                        placeholderLabel: 'Court',
                        selectedValue: _filterCourtLevel,
                        options: _courtLevels,
                        onSelected: (v) =>
                            setState(() => _filterCourtLevel = v),
                        onClear: () => setState(() => _filterCourtLevel = null),
                      ),
                    ],
                  ),
                ),
              ),
              if (_filterCaseType != null ||
                  _filterStatus != null ||
                  _filterCourtLevel != null)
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
          ),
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

    final menuStyle = MenuStyle(
      elevation: const WidgetStatePropertyAll(3),
      shadowColor: WidgetStatePropertyAll(cs.shadow.withValues(alpha: 0.12)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdvocatoRadius.medium),
          side: BorderSide(color: cs.outlineVariant, width: 0.5),
        ),
      ),
      backgroundColor: WidgetStatePropertyAll(cs.surface),
    );

    final filteredOptions = searchable && _typeSearchQuery.isNotEmpty
        ? options
              .where(
                (o) => o.toLowerCase().contains(_typeSearchQuery.toLowerCase()),
              )
              .toList()
        : options;

    final children = <Widget>[];

    if (searchable) {
      children.add(
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AdvocatoSpacing.lg,
            vertical: AdvocatoSpacing.sm,
          ),
          child: SizedBox(
            width: 280,
            child: TextField(
              controller: _typeSearchController,
              focusNode: _typeSearchFocus,
              decoration: InputDecoration(
                hintText: 'Search cases...',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AdvocatoRadius.small),
                  borderSide: BorderSide(color: cs.outlineVariant),
                ),
                prefixIcon: Icon(
                  Icons.search,
                  size: 18,
                  color: cs.onSurfaceVariant,
                ),
              ),
              onChanged: (val) {
                setState(() => _typeSearchQuery = val);
              },
            ),
          ),
        ),
      );
    }

    children.addAll(
      filteredOptions.map((opt) {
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
                child: isSelected
                    ? Icon(Icons.check, size: 18, color: cs.primary)
                    : const SizedBox.shrink(),
              ),
              const SizedBox(width: AdvocatoSpacing.sm),
              Text(opt),
            ],
          ),
        );
      }).toList(),
    );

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
      builder: (context, _, _) {
        return InputChip(
          elevation: 0,
          pressElevation: 1,
          shadowColor: Colors.transparent,
          selectedShadowColor: Colors.transparent,
          showCheckmark: false,
          backgroundColor: selected ? cs.secondaryContainer : cs.surface,
          selectedColor: cs.secondaryContainer,
          side: BorderSide(
            color: selected
                ? cs.secondaryContainer
                : cs.outlineVariant.withValues(alpha: 0.6),
            width: 1,
          ),
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                selectedValue ?? placeholderLabel,
                style: TextStyle(
                  color: selected
                      ? cs.onSecondaryContainer
                      : cs.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              const SizedBox(width: AdvocatoSpacing.xs),
              Icon(
                Icons.arrow_drop_down,
                size: 18,
                color: selected ? cs.onSecondaryContainer : cs.onSurfaceVariant,
              ),
            ],
          ),
          onPressed: () => _toggleMenu(kind),
          onDeleted: selected ? onClear : null,
          deleteIcon: Icon(
            Icons.close,
            size: 16,
            color: cs.onSecondaryContainer,
          ),
          tooltip: 'Filter by ${placeholderLabel.toLowerCase()}',
        );
      },
    );
  }

  Widget _emptyState() {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AdvocatoSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(AdvocatoRadius.large),
              ),
              child: Icon(
                Icons.work_outline_rounded,
                size: AdvocatoIconSize.xl,
                color: colorScheme.secondary.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: AdvocatoSpacing.xl),
            Text(
              'No cases yet',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AdvocatoSpacing.sm),
            Text(
              'Tap the + button below to add your first case\nand start managing your legal practice.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AdvocatoSpacing.xl),
            FilledButton.icon(
              onPressed: widget.onAddCase,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Your First Case'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _caseList(List<CaseListItem> list) {
    return ListView.separated(
      padding: const EdgeInsets.all(AdvocatoSpacing.lg),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: list.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = list[index];
        final card = CaseListCard(
          item: item,
          onEdit: () => _editCase(item),
          onDelete: () => _deleteCase(item),
          detailBuilder: (_) => CaseDetailScreen(caseId: item.caseId),
        );
        // Cap the cumulative stagger so long lists don't feel slow.
        final delayMs = (index < 8 ? index * 50 : 0);
        return card
            .animate()
            .fadeIn(
              duration: 300.ms,
              delay: delayMs.ms,
              curve: AdvocatoMotion.standard,
            )
            .slideY(
              begin: 0.04,
              end: 0,
              duration: 300.ms,
              curve: Curves.easeOutCubic,
            );
      },
    );
  }

  Future<void> _editCase(CaseListItem item) async {
    HapticFeedback.selectionClick();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddEditCaseScreen(caseId: item.caseId, onSaved: () {}),
      ),
    );
    // The aggregated stream refreshes automatically; nothing else needed.
  }

  Future<void> _deleteCase(CaseListItem item) async {
    HapticFeedback.mediumImpact();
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
      // Cancel reminders for the case's hearings before the cascade delete.
      final hearings = await AppDatabase.instance.getHearingsForCase(
        item.caseId,
      );
      for (final h in hearings) {
        await HearingReminderService.instance.cancelForHearing(h.id);
      }
      final row = await AppDatabase.instance.getCaseById(item.caseId);
      if (row != null) {
        await AppDatabase.instance.deleteCase(row);
      }
      if (mounted) {
        showUndoFeedback(context, 'Case "${item.title}" deleted');
      }
    }
  }
}
