/// A fully-prepared view model for one row in the Home case list.
///
/// Built by a single aggregated SQL query ([AppDatabase.watchCaseListItems])
/// so the Home screen renders every card from one stream — no per-card
/// database listeners. Dates are kept as ISO `YYYY-MM-DD` strings to match the
/// rest of the app, and parsed for display at the edge.
class CaseListItem {
  const CaseListItem({
    required this.caseId,
    required this.title,
    this.caseType,
    this.status,
    this.registrationNumber,
    this.clientName,
    this.notes,
    this.courtId,
    this.courtName,
    this.courtHierarchy,
    this.nextHearingDate,
    this.nextHearingPurpose,
    this.nextHearingTime,
    this.lastHearingDate,
    this.docFolderCount = 0,
    this.hearingCount = 0,
  });

  final int caseId;
  final String title;
  final String? caseType;
  final String? status;
  final String? registrationNumber;
  final String? clientName;
  final String? notes;
  final int? courtId;
  final String? courtName;
  final String? courtHierarchy;

  /// Earliest hearing on or after today (ISO `YYYY-MM-DD`), if any.
  final String? nextHearingDate;
  final String? nextHearingPurpose;

  /// 24h `HH:mm`, if recorded.
  final String? nextHearingTime;

  /// Most recent past hearing (ISO `YYYY-MM-DD`), if any.
  final String? lastHearingDate;

  final int docFolderCount;
  final int hearingCount;

  bool get isActive => (status ?? 'Active') == 'Active';

  /// Whole days from today until the next hearing (0 = today, negative = past).
  /// Null when there is no upcoming hearing — drives the urgency colour.
  int? get daysUntilNextHearing {
    final iso = nextHearingDate;
    if (iso == null || iso.isEmpty) return null;
    final date = DateTime.tryParse(iso);
    if (date == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    return target.difference(today).inDays;
  }
}
