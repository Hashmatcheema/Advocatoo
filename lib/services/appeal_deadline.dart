/// Appeal / limitation deadline maths for Pakistan.
///
/// Periods come from the Limitation Act 1908 (First Schedule), as amended to
/// 2023, plus the Family Courts Act 1964. The computed date is deliberately
/// CONSERVATIVE: under s.12(2) the day of pronouncement is excluded AND the
/// "time requisite for obtaining a certified copy" of the decree/judgment is
/// excluded — so the real deadline is usually LATER than this. Treating the
/// earliest possible expiry as the reminder means a lawyer is warned in good
/// time and never misled into thinking they have less runway than they do.
///
/// This is a scheduling aid, not legal advice — every result carries a
/// verify-with-the-certified-copy caveat, and special statutes use "Custom".
library;

enum AppealUnit { days, months }

class AppealType {
  const AppealType({
    required this.id,
    required this.label,
    required this.amount,
    required this.unit,
    required this.authority,
    this.note,
  });

  final String id;
  final String label;
  final int amount;
  final AppealUnit unit;

  /// The statutory source, shown to the user (e.g. "Art 156, Limitation Act").
  final String authority;
  final String? note;

  String get periodLabel {
    final u = unit == AppealUnit.days ? 'days' : 'months';
    return '$amount $u — $authority';
  }

  /// Conservative deadline = base date + period (day of pronouncement excluded
  /// per s.12(2); certified-copy time — also excluded — is NOT added, keeping
  /// this the earliest date).
  DateTime dueDateFrom(DateTime base) {
    final d = DateTime(base.year, base.month, base.day);
    if (unit == AppealUnit.days) return d.add(Duration(days: amount));
    // Month arithmetic (Art 157 acquittal = 6 months), clamping day overflow.
    final targetMonthIndex = d.month - 1 + amount;
    final year = d.year + targetMonthIndex ~/ 12;
    final month = targetMonthIndex % 12 + 1;
    final lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, d.day > lastDay ? lastDay : d.day);
  }
}

class AppealDeadlines {
  AppealDeadlines._();

  /// The appeal windows offered in the calculator. Ordered most-common first.
  static const List<AppealType> types = [
    AppealType(
      id: 'civil_district',
      label: 'Civil appeal — to District Court',
      amount: 30,
      unit: AppealUnit.days,
      authority: 'Art 152, Limitation Act 1908',
    ),
    AppealType(
      id: 'civil_high',
      label: 'Civil appeal — to High Court',
      amount: 90,
      unit: AppealUnit.days,
      authority: 'Art 156, Limitation Act 1908',
    ),
    AppealType(
      id: 'civil_high_original',
      label: 'Civil appeal — from High Court original side',
      amount: 20,
      unit: AppealUnit.days,
      authority: 'Art 151, Limitation Act 1908',
    ),
    AppealType(
      id: 'family',
      label: 'Family appeal — to District Court',
      amount: 30,
      unit: AppealUnit.days,
      authority: 's.14, Family Courts Act 1964',
    ),
    AppealType(
      id: 'criminal_sessions',
      label: 'Criminal appeal — to Sessions / other court',
      amount: 30,
      unit: AppealUnit.days,
      authority: 'Art 154, Limitation Act 1908',
    ),
    AppealType(
      id: 'criminal_high',
      label: 'Criminal appeal — to High Court',
      amount: 60,
      unit: AppealUnit.days,
      authority: 'Art 155, Limitation Act 1908',
    ),
    AppealType(
      id: 'criminal_death',
      label: 'Criminal appeal — from death sentence',
      amount: 30,
      unit: AppealUnit.days,
      authority: 'Art 150, Limitation Act 1908 (amended 2023)',
    ),
    AppealType(
      id: 'criminal_acquittal',
      label: 'Criminal appeal — against acquittal',
      amount: 6,
      unit: AppealUnit.months,
      authority: 'Art 157, Limitation Act 1908',
    ),
  ];

  static AppealType? byId(String id) {
    for (final t in types) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// A custom period (special statutes: service tribunal, rent, banking, …).
  static AppealType custom(int days) => AppealType(
    id: 'custom',
    label: 'Custom deadline',
    amount: days,
    unit: AppealUnit.days,
    authority: 'custom period',
  );

  /// The fixed caveat shown wherever a computed deadline appears.
  static const String disclaimer =
      'Earliest deadline only. Under s.12(2) the time to obtain the certified '
      'copy of the judgment is also excluded, so your actual deadline is '
      'usually later. File by this date to be safe, and always confirm against '
      'the certified copy. Not legal advice.';
}
