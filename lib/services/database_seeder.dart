import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/app_database.dart';

class DatabaseSeeder {
  static const _seededKey = 'db_seeded_v1';

  static Future<void> seedIfEmpty() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_seededKey) == true) return;

    final db = AppDatabase.instance;
    final existing = await db.getAllCases();
    if (existing.isNotEmpty) {
      await prefs.setBool(_seededKey, true);
      return;
    }

    await _seed(db);
    await prefs.setBool(_seededKey, true);
  }

  static Future<void> _seed(AppDatabase db) async {
    final now = DateTime.now();
    final today = _iso(now);

    // ── Courts ────────────────────────────────────────────────────────────
    final lhcId = await db.insertCourt(
      CourtsCompanion.insert(
        name: 'Lahore High Court',
        hierarchy: 'High Court',
        city: const Value('Lahore'),
      ),
    );
    final districtLahoreId = await db.insertCourt(
      CourtsCompanion.insert(
        name: 'District & Sessions Court Lahore',
        hierarchy: 'District Court',
        city: const Value('Lahore'),
      ),
    );
    final familyCourtId = await db.insertCourt(
      CourtsCompanion.insert(
        name: 'Family Court Lahore',
        hierarchy: 'District Court',
        city: const Value('Lahore'),
      ),
    );

    // ── Cases ─────────────────────────────────────────────────────────────

    // 1 — Civil writ petition at LHC
    final c1 = await db.insertCase(
      CasesCompanion.insert(
        title: 'M/s. Al-Noor Traders vs. Federation of Pakistan',
        caseType: const Value('Civil'),
        status: const Value('Active'),
        registrationNumber: const Value('W.P. 4521/2024'),
        dateFiled: const Value('2024-03-15'),
        courtId: Value(lhcId),
        bench: const Value('Justice Malik Shehzad Ahmad Khan'),
        clientName: const Value('Al-Noor Traders (Pvt.) Ltd.'),
        clientPhone: const Value('03001234567'),
        oppositeParty: const Value(
          'Federation of Pakistan through Secretary Finance',
        ),
        notes: const Value(
          'Challenge to SRO regarding import duties on raw materials. Client seeks stay of recovery proceedings.',
        ),
        createdAt: today,
        updatedAt: today,
      ),
    );

    // 2 — Criminal case at District Court
    final c2 = await db.insertCase(
      CasesCompanion.insert(
        title: 'State vs. Imran Hussain & Others',
        caseType: const Value('Criminal'),
        status: const Value('Active'),
        registrationNumber: const Value('Cr. Case 112/2023'),
        dateFiled: const Value('2023-07-22'),
        courtId: Value(districtLahoreId),
        bench: const Value('Addl. Sessions Judge (I) Lahore'),
        clientName: const Value('Imran Hussain'),
        clientPhone: const Value('03331122334'),
        clientCnic: const Value('3520212345678'),
        oppositeParty: const Value('State'),
        notes: const Value(
          'FIR No. 234/2023 P.S. Garden Town. Sec 302/34 PPC. Client is accused No. 1. Bail application pending.',
        ),
        createdAt: today,
        updatedAt: today,
      ),
    );

    // 3 — Family (khula) case
    final c3 = await db.insertCase(
      CasesCompanion.insert(
        title: 'Sana Fatima vs. Usman Qureshi',
        caseType: const Value('Family'),
        status: const Value('Active'),
        registrationNumber: const Value('Family Suit 78/2025'),
        dateFiled: const Value('2025-01-10'),
        courtId: Value(familyCourtId),
        bench: const Value('Family Court Judge II'),
        clientName: const Value('Sana Fatima'),
        clientPhone: const Value('03451234567'),
        clientCnic: const Value('3520198765432'),
        oppositeParty: const Value('Usman Qureshi'),
        oppositeCounsel: const Value('Malik Tariq Javed Advocate'),
        notes: const Value(
          'Khula suit. Dower claim Rs. 5 Lacs. Client seeks dissolution of marriage and custody of minor daughter.',
        ),
        createdAt: today,
        updatedAt: today,
      ),
    );

    // 4 — Service matter at LHC
    final c4 = await db.insertCase(
      CasesCompanion.insert(
        title: 'Dr. Asif Mehmood vs. University of the Punjab',
        caseType: const Value('Civil'),
        status: const Value('Active'),
        registrationNumber: const Value('W.P. 11203/2025'),
        dateFiled: const Value('2025-02-20'),
        courtId: Value(lhcId),
        bench: const Value('Justice Anwaar Hussain'),
        clientName: const Value('Dr. Asif Mehmood'),
        clientPhone: const Value('03219988776'),
        oppositeParty: const Value(
          'University of the Punjab through Vice Chancellor',
        ),
        notes: const Value(
          'Service matter. Wrongful termination from post of Assistant Professor. Seeking reinstatement with back salary.',
        ),
        createdAt: today,
        updatedAt: today,
      ),
    );

    // 5 — Corporate/commercial at LHC
    final c5 = await db.insertCase(
      CasesCompanion.insert(
        title: 'Pak Cement Industries vs. M/s. BuildRight Contractors',
        caseType: const Value('Civil'),
        status: const Value('Active'),
        registrationNumber: const Value('O.S. 345/2024'),
        dateFiled: const Value('2024-09-05'),
        courtId: Value(lhcId),
        bench: const Value('Justice Shahid Bilal Hassan'),
        clientName: const Value('Pak Cement Industries Ltd.'),
        clientPhone: const Value('04235678901'),
        oppositeParty: const Value('M/s. BuildRight Contractors'),
        oppositeCounsel: const Value('Ch. Naveed Akhtar Advocate'),
        notes: const Value(
          'Recovery of Rs. 28 million against outstanding invoices. Defendant filed written statement. Issues framed.',
        ),
        createdAt: today,
        updatedAt: today,
      ),
    );

    // 6 — Bail application (closed)
    final c6 = await db.insertCase(
      CasesCompanion.insert(
        title: 'Zahid Iqbal — Bail Before Arrest Application',
        caseType: const Value('Criminal'),
        status: const Value('Closed'),
        registrationNumber: const Value('Cr. Misc. 1120/2024'),
        dateFiled: const Value('2024-11-01'),
        courtId: Value(lhcId),
        clientName: const Value('Zahid Iqbal'),
        clientPhone: const Value('03121234567'),
        oppositeParty: const Value('State'),
        notes: const Value(
          'Pre-arrest bail in FIR No. 88/2024 P.S. Cantt. Sec 420 PPC. Bail granted on 15-Nov-2024.',
        ),
        createdAt: today,
        updatedAt: today,
      ),
    );

    // ── Hearings ──────────────────────────────────────────────────────────

    String d(int days) => _iso(now.add(Duration(days: days)));
    String p(int days) => _iso(now.subtract(Duration(days: days)));

    // Case 1 hearings
    await _tryInsertHearing(
      db,
      HearingsCompanion.insert(
        caseId: c1,
        hearingDate: d(7),
        purpose: const Value('Arguments'),
        notes: const Value('Written arguments to be submitted'),
      ),
    );
    await _tryInsertHearing(
      db,
      HearingsCompanion.insert(
        caseId: c1,
        hearingDate: p(30),
        hearingTime: const Value('10:00'),
        purpose: const Value('Stay Order'),
        outcome: const Value('Stay of demand granted for 4 weeks'),
      ),
    );

    // Case 2 hearings
    await _tryInsertHearing(
      db,
      HearingsCompanion.insert(
        caseId: c2,
        hearingDate: d(3),
        hearingTime: const Value('09:30'),
        purpose: const Value('Evidence'),
        notes: const Value('PW-3 (Complainant brother) to appear'),
      ),
    );
    await _tryInsertHearing(
      db,
      HearingsCompanion.insert(
        caseId: c2,
        hearingDate: p(14),
        purpose: const Value('Bail'),
        outcome: const Value('Bail rejected. Surety furnished for appeal.'),
      ),
    );
    await _tryInsertHearing(
      db,
      HearingsCompanion.insert(
        caseId: c2,
        hearingDate: p(60),
        purpose: const Value('Framing of Charges'),
        outcome: const Value('Charges framed. Case fixed for evidence.'),
      ),
    );

    // Case 3 hearings
    await _tryInsertHearing(
      db,
      HearingsCompanion.insert(
        caseId: c3,
        hearingDate: d(14),
        purpose: const Value('Cross-examination'),
        notes: const Value('Petitioner to cross-examine respondent'),
      ),
    );
    await _tryInsertHearing(
      db,
      HearingsCompanion.insert(
        caseId: c3,
        hearingDate: p(21),
        purpose: const Value('Evidence'),
        outcome: const Value(
          'Petitioner examined. Exhibited nikahnama, dower deed.',
        ),
      ),
    );

    // Case 4 hearings
    await _tryInsertHearing(
      db,
      HearingsCompanion.insert(
        caseId: c4,
        hearingDate: d(21),
        purpose: const Value('Arguments'),
      ),
    );
    await _tryInsertHearing(
      db,
      HearingsCompanion.insert(
        caseId: c4,
        hearingDate: p(7),
        purpose: const Value('Return of notice'),
        outcome: const Value(
          'University response received. Detailed para-wise comments filed.',
        ),
      ),
    );

    // Case 5 hearings
    await _tryInsertHearing(
      db,
      HearingsCompanion.insert(
        caseId: c5,
        hearingDate: d(10),
        purpose: const Value('Evidence'),
        notes: const Value('Plaintiff witness PW-1 — accounts manager'),
      ),
    );
    await _tryInsertHearing(
      db,
      HearingsCompanion.insert(
        caseId: c5,
        hearingDate: p(45),
        purpose: const Value('Issues'),
        outcome: const Value(
          '3 issues framed. Case fixed for plaintiff evidence.',
        ),
      ),
    );

    // Case 6 (closed) — historical hearings
    await _tryInsertHearing(
      db,
      HearingsCompanion.insert(
        caseId: c6,
        hearingDate: p(190),
        purpose: const Value('Bail Hearing'),
        outcome: const Value(
          'Bail granted. Surety of 2 sureties each Rs. 100,000.',
        ),
      ),
    );

    // ── Activity log ──────────────────────────────────────────────────────
    final titles = [
      (
        'Case added',
        c1,
        'M/s. Al-Noor Traders vs. Federation (W.P. 4521/2024)',
      ),
      ('Case added', c2, 'State vs. Imran Hussain (Cr. Case 112/2023)'),
      ('Case added', c3, 'Sana Fatima vs. Usman Qureshi (Family Suit 78/2025)'),
      (
        'Case added',
        c4,
        'Dr. Asif Mehmood vs. University of Punjab (W.P. 11203/2025)',
      ),
      (
        'Case added',
        c5,
        'Pak Cement Industries vs. BuildRight (O.S. 345/2024)',
      ),
      (
        'Case added',
        c6,
        'Zahid Iqbal — Bail Application (Cr. Misc. 1120/2024)',
      ),
    ];

    for (final (type, cId, title) in titles) {
      await db.insertActivityLog(
        ActivityLogCompanion.insert(
          type: type,
          caseId: Value(cId),
          title: title,
          createdAt: today,
        ),
      );
    }
  }

  static String _iso(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  static Future<void> _tryInsertHearing(
    AppDatabase db,
    HearingsCompanion h,
  ) async {
    try {
      await db.insertHearing(h);
    } catch (_) {
      // Skip duplicate hearings (unique constraint on case_id + date)
    }
  }
}
