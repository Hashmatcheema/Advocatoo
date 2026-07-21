import '../../database/app_database.dart';

/// Data for the Dashboard modal (Increment 6).
class DashboardData {
  const DashboardData({
    required this.totalCases,
    required this.activeCases,
    required this.pendingHearings,
    required this.hearingsThisWeekCounts,
    required this.casesByType,
    this.nextHearing,
    this.nextHearingCaseTitle,
    required this.casesAddedThisMonth,
    required this.totalOutstanding,
    required this.openDeadlines,
    this.nextDeadlineTitle,
    this.nextDeadlineDate,
  });

  final int totalCases;
  final int activeCases;
  final int pendingHearings;

  /// Counts for 7 days starting today (index 0 = today).
  final List<int> hearingsThisWeekCounts;
  final Map<String, int> casesByType;
  final Hearing? nextHearing;
  final String? nextHearingCaseTitle;
  final int casesAddedThisMonth;

  /// Sum of (agreed fee − received) across cases with a fee set.
  final double totalOutstanding;
  final int openDeadlines;
  final String? nextDeadlineTitle;
  final String? nextDeadlineDate;

  static Future<DashboardData> load() async {
    final db = AppDatabase.instance;
    final cases = await db.getAllCases();
    final totalCases = cases.length;
    final activeCases = cases.where((c) => c.status != 'Closed').length;
    final upcoming = await db.getUpcomingHearings();
    final pendingHearings = upcoming.length;

    final now = DateTime.now();
    final counts = <int>[];
    final countByDay = await db.getHearingCountByDay();
    for (var i = 0; i < 7; i++) {
      final d = DateTime(now.year, now.month, now.day).add(Duration(days: i));
      counts.add(countByDay[d] ?? 0);
    }

    final casesByType = <String, int>{};
    for (final c in cases) {
      final t = c.caseType ?? 'Other';
      casesByType[t] = (casesByType[t] ?? 0) + 1;
    }

    Hearing? nextHearing;
    String? nextHearingCaseTitle;
    if (upcoming.isNotEmpty) {
      // getUpcomingHearings returns rows in table order — sort by date+time
      // or "next" may be an arbitrary future hearing.
      final sorted = [...upcoming]
        ..sort((a, b) {
          final byDate = a.hearingDate.compareTo(b.hearingDate);
          if (byDate != 0) return byDate;
          return (a.hearingTime ?? '99:99').compareTo(b.hearingTime ?? '99:99');
        });
      nextHearing = sorted.first;
      final c = await db.getCaseById(nextHearing.caseId);
      nextHearingCaseTitle = c?.title;
    }

    final monthPrefix = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final casesAddedThisMonth = cases
        .where((c) => c.createdAt.startsWith(monthPrefix))
        .length;

    // Outstanding fees across all cases that have an agreed fee.
    double totalOutstanding = 0;
    for (final c in cases) {
      if (c.feeAgreed != null && c.feeAgreed! > 0) {
        final received = await db.totalReceivedForCase(c.id);
        final bal = c.feeAgreed! - received;
        if (bal > 0) totalOutstanding += bal;
      }
    }

    final openDeadlines = await db.getOpenDeadlines();
    final nextDeadline = openDeadlines.isNotEmpty ? openDeadlines.first : null;

    return DashboardData(
      totalCases: totalCases,
      activeCases: activeCases,
      pendingHearings: pendingHearings,
      totalOutstanding: totalOutstanding,
      openDeadlines: openDeadlines.length,
      nextDeadlineTitle: nextDeadline?.title,
      nextDeadlineDate: nextDeadline?.dueDate,
      hearingsThisWeekCounts: counts,
      casesByType: casesByType,
      nextHearing: nextHearing,
      nextHearingCaseTitle: nextHearingCaseTitle,
      casesAddedThisMonth: casesAddedThisMonth,
    );
  }
}
