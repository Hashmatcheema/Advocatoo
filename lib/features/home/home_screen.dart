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

enum _FilterMenuKind { status, court }

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onProfileTap,
    required this.onDashboardTap,
    required this.onAddCase,
  });

  final VoidCallback onProfileTap;
  final VoidCallback onDashboardTap;
  final VoidCallback onAddCase;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String? _filterCaseType;
  String? _filterCourtLevel;
  String? _filterStatus;
  Timer? _debounce;

  final MenuController _statusMenuCtrl = MenuController();
  final MenuController _courtMenuCtrl = MenuController();

  _FilterMenuKind? _openMenu;

  MenuController _ctrlFor(_FilterMenuKind kind) {
    switch (kind) {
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

  static const _courtLevels = ['District Court', 'High Court', 'Supreme Court'];

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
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
                  Icons.person_rounded,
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
            icon: const Icon(Icons.insights_rounded),
            tooltip: 'Dashboard',
          ),
        ],
      ),
      body: Column(
        children: [
          _searchAndFilterBar(),
          const Divider(),
          Expanded(
            child: StreamBuilder<List<CaseListItem>>(
              stream: AppDatabase.instance.watchCaseListItems(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SkeletonCaseList();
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
      padding: const EdgeInsets.fromLTRB(
        AdvocatoSpacing.lg,
        6,
        AdvocatoSpacing.lg,
        AdvocatoSpacing.md,
      ),
      child: Column(
        children: [
          SearchBar(
            controller: _searchController,
            hintText: 'Search cases, clients, numbers...',
            leading: Icon(
              Icons.search_rounded,
              color: colorScheme.onSurfaceVariant,
            ),
            onChanged: _onSearchChanged,
            trailing: [
              if (_searchController.text.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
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
                      _chipSurface(
                        placeholderLabel: 'Type',
                        selectedValue: _filterCaseType,
                        onPressed: _pickCaseType,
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

  /// The case-type list is ~80 entries, far too long for a dropdown menu.
  /// A searchable, court-grouped bottom sheet handles it properly.
  Future<void> _pickCaseType() async {
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.selectionClick();
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => CaseTypePickerSheet(current: _filterCaseType),
    );
    if (selected != null && mounted) {
      setState(() => _filterCaseType = selected);
    }
  }

  /// The visual chip shared by all three filters.
  Widget _chipSurface({
    required String placeholderLabel,
    required String? selectedValue,
    required VoidCallback onPressed,
    required VoidCallback onClear,
  }) {
    final cs = Theme.of(context).colorScheme;
    final selected = selectedValue != null;
    return InputChip(
      elevation: 0,
      pressElevation: 1,
      shadowColor: Colors.transparent,
      selectedShadowColor: Colors.transparent,
      showCheckmark: false,
      backgroundColor: selected ? cs.secondaryContainer : Colors.transparent,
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
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 168),
            child: Text(
              selectedValue ?? placeholderLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected ? cs.onSecondaryContainer : cs.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(width: AdvocatoSpacing.xs),
          Icon(
            Icons.arrow_drop_down_rounded,
            size: 18,
            color: selected ? cs.onSecondaryContainer : cs.onSurfaceVariant,
          ),
        ],
      ),
      onPressed: onPressed,
      onDeleted: selected ? onClear : null,
      deleteIcon: Icon(
        Icons.close_rounded,
        size: 16,
        color: cs.onSecondaryContainer,
      ),
      tooltip: 'Filter by ${placeholderLabel.toLowerCase()}',
    );
  }

  Widget _filterMenuChip({
    required _FilterMenuKind kind,
    required String placeholderLabel,
    required String? selectedValue,
    required List<String> options,
    required ValueChanged<String> onSelected,
    required VoidCallback onClear,
  }) {
    final cs = Theme.of(context).colorScheme;
    final controller = _ctrlFor(kind);

    return MenuAnchor(
      controller: controller,
      consumeOutsideTap: false,
      onOpen: () => setState(() => _openMenu = kind),
      onClose: () {
        if (_openMenu == kind) setState(() => _openMenu = null);
      },
      menuChildren: options.map((opt) {
        final isSelected = selectedValue == opt;
        return MenuItemButton(
          closeOnActivate: true,
          onPressed: () {
            onSelected(opt);
            controller.close();
          },
          trailingIcon: isSelected
              ? Icon(Icons.check_rounded, size: 18, color: cs.primary)
              : null,
          child: Text(opt),
        );
      }).toList(),
      builder: (context, _, _) => _chipSurface(
        placeholderLabel: placeholderLabel,
        selectedValue: selectedValue,
        onPressed: () => _toggleMenu(kind),
        onClear: onClear,
      ),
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
                Icons.gavel_rounded,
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
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Your First Case'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _caseList(List<CaseListItem> list) {
    // The shell's frosted nav bar overlaps the body; pad the tail so the
    // last card can scroll fully clear of it.
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        AdvocatoSpacing.lg,
        AdvocatoSpacing.lg,
        AdvocatoSpacing.lg,
        AdvocatoSpacing.lg + bottomInset,
      ),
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
    // Root navigator: edit opens above the shell (no FAB / nav bar).
    await Navigator.of(context, rootNavigator: true).push(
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

/// Searchable, court-grouped case-type picker. Pops with the chosen type.
class CaseTypePickerSheet extends StatefulWidget {
  const CaseTypePickerSheet({super.key, this.current});

  final String? current;

  static const List<({String label, List<String> types})> groups = [
    (label: 'Sessions Court', types: _sessionsCases),
    (label: 'Civil Court', types: _civilCases),
    (label: 'Magistrate', types: _magistrateCases),
  ];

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

  @override
  State<CaseTypePickerSheet> createState() => _CaseTypePickerSheetState();
}

class _CaseTypePickerSheetState extends State<CaseTypePickerSheet> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final query = _searchController.text.trim().toLowerCase();

    final visibleGroups = CaseTypePickerSheet.groups
        .map(
          (g) => (
            label: g.label,
            types: query.isEmpty
                ? g.types
                : g.types
                      .where((t) => t.toLowerCase().contains(query))
                      .toList(),
          ),
        )
        .where((g) => g.types.isNotEmpty)
        .toList();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Case type',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                autofocus: false,
                decoration: InputDecoration(
                  hintText: 'Search case types...',
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: cs.onSurfaceVariant,
                  ),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: visibleGroups.isEmpty
                  ? Center(
                      child: Text(
                        'No matching case types',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.only(bottom: 16),
                      children: [
                        for (final group in visibleGroups) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                            child: Text(
                              group.label.toUpperCase(),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: cs.primary,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          for (final type in group.types)
                            ListTile(
                              dense: true,
                              visualDensity: const VisualDensity(vertical: -2),
                              title: Text(type),
                              trailing: widget.current == type
                                  ? Icon(
                                      Icons.check_rounded,
                                      size: 18,
                                      color: cs.primary,
                                    )
                                  : null,
                              onTap: () => Navigator.of(context).pop(type),
                            ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
