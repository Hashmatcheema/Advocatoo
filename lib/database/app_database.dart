import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'case_list_item.dart';

export 'case_list_item.dart';

part 'app_database.g.dart';

class Courts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get hierarchy => text()(); // District/High/Supreme
  TextColumn get city => text().nullable()();
}

class Cases extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get caseType =>
      text().nullable()(); // Civil/Criminal/Family/Corporate
  TextColumn get status =>
      text().withDefault(const Constant('Active'))(); // Active/Closed
  TextColumn get registrationNumber => text().nullable()();
  TextColumn get dateFiled => text().nullable()(); // ISO date
  IntColumn get courtId => integer().nullable().references(Courts, #id)();
  TextColumn get bench => text().nullable()();
  TextColumn get courtroomNumber => text().nullable()();
  TextColumn get clientName => text().nullable()();
  TextColumn get clientPhone => text().nullable()();
  TextColumn get clientCnic => text().nullable()();
  TextColumn get clientAddress => text().nullable()();
  TextColumn get oppositeParty => text().nullable()();
  TextColumn get oppositeCounsel => text().nullable()();
  TextColumn get notes => text().nullable()();
  // Total professional fee agreed with the client (rupees). Balance is this
  // minus the sum of received payments.
  RealColumn get feeAgreed => real().nullable()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
}

/// Phone contacts attached to a case. A case can have several (client,
/// opposing party, witness…) — each can receive WhatsApp updates.
class CaseContacts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get caseId =>
      integer().references(Cases, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get phone => text()();
  TextColumn get role =>
      text().withDefault(const Constant('Client'))(); // Client/Party/Witness…
  BoolColumn get isPrimary => boolean().withDefault(const Constant(false))();
  TextColumn get createdAt => text()();
}

/// Money in/out per case: fee received or an expense (court fee, travel…).
class Payments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get caseId =>
      integer().references(Cases, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => text().withDefault(
    const Constant('fee_received'),
  )(); // fee_received|expense
  RealColumn get amount => real()();
  TextColumn get date => text()(); // ISO date
  TextColumn get note => text().nullable()();
  TextColumn get createdAt => text()();
}

/// Statutory deadlines (appeal windows, limitation) with a computed due date
/// and reminders. The due date is conservative — see the appeal calculator.
class CaseDeadlines extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get caseId =>
      integer().references(Cases, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  TextColumn get kind => text().withDefault(
    const Constant('appeal'),
  )(); // appeal|limitation|custom
  TextColumn get baseDate => text().nullable()(); // ISO judgment/order date
  TextColumn get dueDate => text()(); // ISO computed deadline
  TextColumn get periodLabel => text().nullable()(); // e.g. "90 days — Art 156"
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  TextColumn get createdAt => text()();
}

class Hearings extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get caseId =>
      integer().references(Cases, #id, onDelete: KeyAction.cascade)();
  TextColumn get hearingDate => text()(); // ISO date YYYY-MM-DD
  TextColumn get hearingTime => text().nullable()(); // 24h HH:mm
  TextColumn get purpose => text().nullable()(); // Bail/Evidence/Arguments/etc.
  TextColumn get outcome => text().nullable()();
  TextColumn get notes => text().nullable()();
}

class DocumentFolders extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get caseId =>
      integer().references(Cases, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  TextColumn get createdAt => text()();
}

class DocumentImages extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get folderId =>
      integer().references(DocumentFolders, #id, onDelete: KeyAction.cascade)();
  TextColumn get filePath => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get addedAt => text()();
}

class ActivityLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type =>
      text()(); // case_added, hearing_added, document_uploaded
  IntColumn get caseId => integer().nullable().references(Cases, #id)();
  IntColumn get hearingId => integer().nullable()();
  TextColumn get title => text()(); // short description for list
  TextColumn get createdAt => text()();
}

class NotificationHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get triggeredAt => text()(); // ISO datetime
  TextColumn get summary => text()();
}

/// Court-sync results persisted locally so they survive navigation, can be
/// diffed against later syncs, and can be linked to (or turned into) cases.
class SyncedHearings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get source => text()(); // 'lhc' | 'dsjPunjab'
  TextColumn get caseTitle => text()();
  TextColumn get caseNumber => text().nullable()();
  TextColumn get courtName => text().nullable()();
  TextColumn get judgeName => text().nullable()();
  TextColumn get nextHearingDate => text().nullable()(); // ISO date
  // Set when a re-sync sees a different next date than we had stored — this is
  // the "court moved your hearing" signal.
  TextColumn get previousHearingDate => text().nullable()();
  TextColumn get nextHearingPurpose => text().nullable()();
  TextColumn get lastOutcome => text().nullable()();
  TextColumn get firNumber => text().nullable()();
  TextColumn get offence => text().nullable()();
  TextColumn get policeStation => text().nullable()();
  TextColumn get partyName => text().nullable()();
  TextColumn get lawyerName => text().nullable()();
  TextColumn get judgmentDate => text().nullable()();
  TextColumn get judgmentUrl => text().nullable()();
  IntColumn get linkedCaseId => integer().nullable().references(
    Cases,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get firstSeenAt => text()(); // ISO datetime
  TextColumn get lastSeenAt => text()(); // ISO datetime
  BoolColumn get dateChanged => boolean().withDefault(const Constant(false))();
}

/// One row per sync attempt so failures leave a visible trail the user can
/// review and retry from, instead of a dismissed SnackBar.
class SyncLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get source => text()(); // 'lhc' | 'dsjPunjab'
  TextColumn get ranAt => text()(); // ISO datetime
  BoolColumn get success => boolean()();
  TextColumn get message => text().nullable()();
  IntColumn get foundCount => integer().withDefault(const Constant(0))();
  IntColumn get newCount => integer().withDefault(const Constant(0))();
  IntColumn get changedCount => integer().withDefault(const Constant(0))();
}

@DriftDatabase(
  tables: [
    Courts,
    Cases,
    Hearings,
    DocumentFolders,
    DocumentImages,
    ActivityLog,
    NotificationHistory,
    SyncedHearings,
    SyncLogs,
    CaseContacts,
    Payments,
    CaseDeadlines,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase._(super.e);

  static AppDatabase? _instance;
  static AppDatabase get instance => _instance!;

  static Future<void> init() async {
    if (_instance != null) return;
    _instance = AppDatabase._(
      driftDatabase(
        name: 'advocato_db',
        web: kIsWeb
            ? DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
              )
            : null,
      ),
    );
  }

  /// For tests only: init with an in-memory (or other) executor to avoid path_provider.
  static void initForTest(QueryExecutor executor) {
    _instance = AppDatabase.forTesting(executor);
  }

  /// For tests only: init with an in-memory (or other) executor.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(hearings);
      }
      if (from < 3) {
        await migrator.createTable(documentFolders);
        await migrator.createTable(documentImages);
      }
      if (from < 4) {
        await migrator.createTable(activityLog);
        await migrator.createTable(notificationHistory);
      }
      if (from < 5) {
        // Performance indexes.
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_hearings_case_id ON hearings(case_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_hearings_date ON hearings(hearing_date)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_cases_status ON cases(status)',
        );
        // UNIQUE constraint: one hearing per case per day (SRD §7.3).
        await customStatement(
          'CREATE UNIQUE INDEX IF NOT EXISTS idx_hearings_unique_per_day ON hearings(case_id, hearing_date)',
        );
      }
      if (from < 6) {
        // Normalize short hierarchy values to full names (matching dropdown options).
        await customStatement(
          "UPDATE courts SET hierarchy = 'High Court' WHERE hierarchy = 'High'",
        );
        await customStatement(
          "UPDATE courts SET hierarchy = 'District Court' WHERE hierarchy = 'District'",
        );
      }
      if (from < 7) {
        await migrator.createTable(syncedHearings);
        await migrator.createTable(syncLogs);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_synced_hearings_key ON synced_hearings(source, case_number)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_synced_hearings_linked ON synced_hearings(linked_case_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_cases_court_id ON cases(court_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_cases_case_type ON cases(case_type)',
        );
      }
      if (from < 8) {
        await migrator.addColumn(cases, cases.feeAgreed);
        await migrator.createTable(caseContacts);
        await migrator.createTable(payments);
        await migrator.createTable(caseDeadlines);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_contacts_case ON case_contacts(case_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_payments_case ON payments(case_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_deadlines_case ON case_deadlines(case_id)',
        );
      }
    },
  );

  // Courts
  Future<int> insertCourt(CourtsCompanion court) => into(courts).insert(court);
  Future<bool> updateCourt(Court court) => update(courts).replace(court);
  Future<int> deleteCourt(Court court) => delete(courts).delete(court);
  Future<List<Court>> getAllCourts() => select(courts).get();
  Stream<List<Court>> watchCourts() => select(courts).watch();
  Future<Court?> getCourtById(int id) =>
      (select(courts)..where((t) => t.id.equals(id))).getSingleOrNull();
  Future<Set<int>> getCourtIdsByHierarchy(String hierarchy) =>
      (select(courts)..where((t) => t.hierarchy.equals(hierarchy))).get().then(
        (l) => l.map((c) => c.id).toSet(),
      );
  Future<int> countCasesByCourtId(int courtId) => (select(
    cases,
  )..where((c) => c.courtId.equals(courtId))).get().then((l) => l.length);

  // Cases
  Future<int> insertCase(CasesCompanion caseRow) => into(cases).insert(caseRow);
  Future<bool> updateCase(Case caseRow) => update(cases).replace(caseRow);

  /// Deletes a case and all dependent rows in one transaction.
  ///
  /// SQLite foreign-key enforcement is not enabled at runtime (and
  /// ActivityLog's plain FK would block deletes if it were), so the schema's
  /// `onDelete` clauses never fire — the cascade must be explicit here or
  /// hearings/folders/images are orphaned.
  Future<int> deleteCase(Case caseRow) => transaction(() async {
    final folders = await getDocumentFoldersForCase(caseRow.id);
    for (final f in folders) {
      await (delete(
        documentImages,
      )..where((i) => i.folderId.equals(f.id))).go();
    }
    await (delete(
      documentFolders,
    )..where((f) => f.caseId.equals(caseRow.id))).go();
    await (delete(hearings)..where((h) => h.caseId.equals(caseRow.id))).go();
    await (delete(
      caseContacts,
    )..where((c) => c.caseId.equals(caseRow.id))).go();
    await (delete(payments)..where((p) => p.caseId.equals(caseRow.id))).go();
    await (delete(
      caseDeadlines,
    )..where((d) => d.caseId.equals(caseRow.id))).go();
    await (update(syncedHearings)
          ..where((t) => t.linkedCaseId.equals(caseRow.id)))
        .write(const SyncedHearingsCompanion(linkedCaseId: Value(null)));
    return delete(cases).delete(caseRow);
  });
  Future<Case?> getCaseById(int id) =>
      (select(cases)..where((c) => c.id.equals(id))).getSingleOrNull();
  Future<List<Case>> getAllCases() => select(cases).get();
  Stream<List<Case>> watchAllCases() => select(cases).watch();

  /// Single aggregated stream powering the Home case list.
  ///
  /// One query returns everything a case card needs (court name, next/last
  /// hearing, document-folder count) so the Home screen never opens a database
  /// stream per card. `readsFrom` keeps it reactive to changes in any of the
  /// source tables. "Today" is computed in SQL via `date('now','localtime')`
  /// so no bind variables are needed.
  Stream<List<CaseListItem>> watchCaseListItems() {
    const sql = '''
      SELECT
        c.id                  AS id,
        c.title               AS title,
        c.case_type           AS case_type,
        c.status              AS status,
        c.registration_number AS registration_number,
        c.client_name         AS client_name,
        c.notes               AS notes,
        c.court_id            AS court_id,
        co.name               AS court_name,
        co.hierarchy          AS court_hierarchy,
        (SELECT MIN(h.hearing_date) FROM hearings h
           WHERE h.case_id = c.id AND h.hearing_date >= date('now','localtime')
        ) AS next_date,
        (SELECT h2.purpose FROM hearings h2
           WHERE h2.case_id = c.id
             AND h2.hearing_date = (
               SELECT MIN(h3.hearing_date) FROM hearings h3
                 WHERE h3.case_id = c.id AND h3.hearing_date >= date('now','localtime'))
           LIMIT 1
        ) AS next_purpose,
        (SELECT h2.hearing_time FROM hearings h2
           WHERE h2.case_id = c.id
             AND h2.hearing_date = (
               SELECT MIN(h3.hearing_date) FROM hearings h3
                 WHERE h3.case_id = c.id AND h3.hearing_date >= date('now','localtime'))
           LIMIT 1
        ) AS next_time,
        (SELECT MAX(h.hearing_date) FROM hearings h
           WHERE h.case_id = c.id AND h.hearing_date < date('now','localtime')
        ) AS last_date,
        (SELECT COUNT(*) FROM document_folders df WHERE df.case_id = c.id) AS doc_count,
        (SELECT COUNT(*) FROM hearings h WHERE h.case_id = c.id) AS hearing_count
      FROM cases c
      LEFT JOIN courts co ON co.id = c.court_id
      ORDER BY c.updated_at DESC
    ''';

    return customSelect(
      sql,
      readsFrom: {cases, courts, hearings, documentFolders},
    ).watch().map(
      (rows) => rows
          .map(
            (row) => CaseListItem(
              caseId: row.read<int>('id'),
              title: row.read<String>('title'),
              caseType: row.readNullable<String>('case_type'),
              status: row.readNullable<String>('status'),
              registrationNumber: row.readNullable<String>(
                'registration_number',
              ),
              clientName: row.readNullable<String>('client_name'),
              notes: row.readNullable<String>('notes'),
              courtId: row.readNullable<int>('court_id'),
              courtName: row.readNullable<String>('court_name'),
              courtHierarchy: row.readNullable<String>('court_hierarchy'),
              nextHearingDate: row.readNullable<String>('next_date'),
              nextHearingPurpose: row.readNullable<String>('next_purpose'),
              nextHearingTime: row.readNullable<String>('next_time'),
              lastHearingDate: row.readNullable<String>('last_date'),
              docFolderCount: row.read<int>('doc_count'),
              hearingCount: row.read<int>('hearing_count'),
            ),
          )
          .toList(),
    );
  }

  Future<List<Case>> getCasesFiltered({
    String? searchQuery,
    String? caseType,
    String? courtLevel,
    String? status,
  }) async {
    final query = select(cases);

    query.where((c) {
      Expression<bool> predicate = const Constant(true);

      if (searchQuery != null && searchQuery.isNotEmpty) {
        final q = '%${searchQuery.trim().toLowerCase()}%';
        predicate = predicate & c.title.lower().like(q);
      }
      if (caseType != null && caseType.isNotEmpty) {
        predicate = predicate & c.caseType.equals(caseType);
      }
      if (status != null && status.isNotEmpty) {
        predicate = predicate & c.status.equals(status);
      }

      return predicate;
    });

    var list = await query.get();

    // Court-level filter requires a secondary lookup (JOIN isn't trivial with drift simple API).
    if (courtLevel != null && courtLevel.isNotEmpty) {
      final courtIds = await getCourtIdsByHierarchy(courtLevel);
      list = list
          .where((c) => c.courtId != null && courtIds.contains(c.courtId))
          .toList();
    }

    return list;
  }

  // Hearings
  Future<int> insertHearing(HearingsCompanion hearing) =>
      into(hearings).insert(hearing);
  Future<bool> updateHearing(Hearing hearing) =>
      update(hearings).replace(hearing);
  Future<int> deleteHearing(Hearing hearing) =>
      delete(hearings).delete(hearing);
  Future<Hearing?> getHearingById(int id) =>
      (select(hearings)..where((h) => h.id.equals(id))).getSingleOrNull();
  Stream<List<Hearing>> watchHearingsForCase(int caseId) =>
      (select(hearings)..where((h) => h.caseId.equals(caseId))).watch();

  /// Reactive `COUNT(*)` — for badges/labels that don't need the rows.
  Stream<int> watchHearingCountForCase(int caseId) {
    final countExp = hearings.id.count();
    final query = selectOnly(hearings)
      ..addColumns([countExp])
      ..where(hearings.caseId.equals(caseId));
    return query.watchSingle().map((row) => row.read(countExp) ?? 0);
  }

  Future<List<Hearing>> getHearingsForCase(int caseId) =>
      (select(hearings)..where((h) => h.caseId.equals(caseId))).get();
  Future<List<Hearing>> getHearingsForDate(String isoDate) =>
      (select(hearings)..where((h) => h.hearingDate.equals(isoDate))).get();

  /// Upcoming = hearing_date >= today (ISO string comparison).
  Future<List<Hearing>> getUpcomingHearings() async {
    final today = DateTime.now();
    final todayStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    return (select(
      hearings,
    )..where((h) => h.hearingDate.isBiggerOrEqualValue(todayStr))).get();
  }

  /// Count hearings per calendar day for badge. Keys: DateTime(year,month,day).
  Future<Map<DateTime, int>> getHearingCountByDay() async {
    final all = await select(hearings).get();
    final map = <DateTime, int>{};
    for (final h in all) {
      final parts = h.hearingDate.split('-');
      if (parts.length == 3) {
        final k = DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );
        map[k] = (map[k] ?? 0) + 1;
      }
    }
    return map;
  }

  /// True if this case already has a hearing on the given ISO date (for duplicate check).
  /// Pass [excludeHearingId] when editing to allow same date for the current hearing.
  Future<bool> hasHearingOnDate(
    int caseId,
    String isoDate, {
    int? excludeHearingId,
  }) async {
    final list =
        await (select(hearings)..where((h) {
              var p = h.caseId.equals(caseId) & h.hearingDate.equals(isoDate);
              if (excludeHearingId != null) {
                p = p & h.id.isNotValue(excludeHearingId);
              }
              return p;
            }))
            .get();
    return list.isNotEmpty;
  }

  // Document folders
  Future<int> insertDocumentFolder(DocumentFoldersCompanion folder) =>
      into(documentFolders).insert(folder);
  Future<bool> updateDocumentFolder(DocumentFolder folder) =>
      update(documentFolders).replace(folder);
  Future<int> deleteDocumentFolder(DocumentFolder folder) =>
      delete(documentFolders).delete(folder);
  Future<DocumentFolder?> getDocumentFolderById(int id) => (select(
    documentFolders,
  )..where((f) => f.id.equals(id))).getSingleOrNull();
  Stream<List<DocumentFolder>> watchDocumentFoldersForCase(int caseId) =>
      (select(documentFolders)..where((f) => f.caseId.equals(caseId))).watch();

  /// Reactive `COUNT(*)` — for badges/labels that don't need the rows.
  Stream<int> watchDocumentFolderCountForCase(int caseId) {
    final countExp = documentFolders.id.count();
    final query = selectOnly(documentFolders)
      ..addColumns([countExp])
      ..where(documentFolders.caseId.equals(caseId));
    return query.watchSingle().map((row) => row.read(countExp) ?? 0);
  }

  /// Image counts per folder for one case in a single grouped query, so the
  /// documents list never fires one count query per folder.
  Stream<Map<int, int>> watchImageCountsByFolder(int caseId) {
    final countExp = documentImages.id.count();
    final query =
        selectOnly(documentImages).join([
            innerJoin(
              documentFolders,
              documentFolders.id.equalsExp(documentImages.folderId),
              useColumns: false,
            ),
          ])
          ..addColumns([documentImages.folderId, countExp])
          ..where(documentFolders.caseId.equals(caseId))
          ..groupBy([documentImages.folderId]);
    return query.watch().map(
      (rows) => {
        for (final row in rows)
          row.read(documentImages.folderId)!: row.read(countExp) ?? 0,
      },
    );
  }

  Future<List<DocumentFolder>> getDocumentFoldersForCase(int caseId) =>
      (select(documentFolders)..where((f) => f.caseId.equals(caseId))).get();

  // Document images
  Future<int> insertDocumentImage(DocumentImagesCompanion image) =>
      into(documentImages).insert(image);
  Future<bool> updateDocumentImage(DocumentImage image) =>
      update(documentImages).replace(image);
  Future<int> deleteDocumentImage(DocumentImage image) =>
      delete(documentImages).delete(image);
  Future<DocumentImage?> getDocumentImageById(int id) =>
      (select(documentImages)..where((i) => i.id.equals(id))).getSingleOrNull();
  Stream<List<DocumentImage>> watchDocumentImagesForFolder(int folderId) =>
      (select(documentImages)
            ..where((i) => i.folderId.equals(folderId))
            ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
          .watch();
  Future<List<DocumentImage>> getDocumentImagesForFolder(int folderId) =>
      (select(documentImages)
            ..where((i) => i.folderId.equals(folderId))
            ..orderBy([(t) => OrderingTerm(expression: t.sortOrder)]))
          .get();
  Future<int> countImagesInFolder(int folderId) {
    final countExp = documentImages.id.count();
    final query = selectOnly(documentImages)
      ..addColumns([countExp])
      ..where(documentImages.folderId.equals(folderId));
    return query.getSingle().then((row) => row.read(countExp) ?? 0);
  }

  /// Hearings in date range (inclusive); dates as ISO YYYY-MM-DD.
  Future<List<Hearing>> getHearingsFromUntil(
    String fromIso,
    String toIso,
  ) async {
    final all =
        await (select(hearings)..where(
              (h) =>
                  h.hearingDate.isBiggerOrEqualValue(fromIso) &
                  h.hearingDate.isSmallerOrEqualValue(toIso),
            ))
            .get();
    return all;
  }

  /// Hearings with date < today and no outcome (overdue).
  Future<List<Hearing>> getOverdueHearings() async {
    final today = DateTime.now();
    final todayStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final list =
        await (select(hearings)..where(
              (h) =>
                  h.hearingDate.isSmallerThanValue(todayStr) &
                  (h.outcome.isNull() | h.outcome.equals('')),
            ))
            .get();
    return list;
  }

  // Activity log
  Future<int> insertActivityLog(ActivityLogCompanion entry) =>
      into(activityLog).insert(entry);
  Future<List<ActivityLogData>> getRecentActivityLog({int limit = 30}) =>
      (select(activityLog)
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
            ..limit(limit))
          .get();

  // Notification history
  Future<int> insertNotificationHistory(NotificationHistoryCompanion entry) =>
      into(notificationHistory).insert(entry);
  Future<List<NotificationHistoryData>> getNotificationHistory({
    int limit = 50,
  }) =>
      (select(notificationHistory)
            ..orderBy([(t) => OrderingTerm.desc(t.triggeredAt)])
            ..limit(limit))
          .get();

  // Synced hearings (court sync persistence)

  /// Identity of a court record: (source, caseNumber) when the court gave us a
  /// case number, else (source, caseTitle) as a fallback.
  Future<SyncedHearing?> getSyncedHearingByKey(
    String source,
    String? caseNumber,
    String caseTitle,
  ) {
    final query = select(syncedHearings)
      ..where((t) {
        final bySource = t.source.equals(source);
        if (caseNumber != null && caseNumber.isNotEmpty) {
          return bySource & t.caseNumber.equals(caseNumber);
        }
        return bySource & t.caseTitle.equals(caseTitle);
      })
      ..limit(1);
    return query.getSingleOrNull();
  }

  Future<int> insertSyncedHearing(SyncedHearingsCompanion row) =>
      into(syncedHearings).insert(row);
  Future<bool> updateSyncedHearing(SyncedHearing row) =>
      update(syncedHearings).replace(row);
  Future<int> deleteSyncedHearing(SyncedHearing row) =>
      delete(syncedHearings).delete(row);
  Future<SyncedHearing?> getSyncedHearingById(int id) =>
      (select(syncedHearings)..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<List<SyncedHearing>> watchSyncedHearings({String? source}) {
    final query = select(syncedHearings)
      ..orderBy([
        (t) => OrderingTerm.desc(t.dateChanged),
        (t) => OrderingTerm(expression: t.nextHearingDate),
      ]);
    if (source != null) {
      query.where((t) => t.source.equals(source));
    }
    return query.watch();
  }

  Future<List<SyncedHearing>> getChangedSyncedHearings() =>
      (select(syncedHearings)..where((t) => t.dateChanged.equals(true))).get();

  Future<void> linkSyncedHearingToCase(int syncedHearingId, int? caseId) =>
      (update(syncedHearings)..where((t) => t.id.equals(syncedHearingId)))
          .write(SyncedHearingsCompanion(linkedCaseId: Value(caseId)));

  Future<void> acknowledgeSyncedHearingChange(int syncedHearingId) =>
      (update(syncedHearings)..where((t) => t.id.equals(syncedHearingId)))
          .write(const SyncedHearingsCompanion(dateChanged: Value(false)));

  // Sync logs
  Future<int> insertSyncLog(SyncLogsCompanion entry) =>
      into(syncLogs).insert(entry);
  Future<List<SyncLog>> getRecentSyncLogs({int limit = 20}) =>
      (select(syncLogs)
            ..orderBy([(t) => OrderingTerm.desc(t.ranAt)])
            ..limit(limit))
          .get();
  Stream<List<SyncLog>> watchRecentSyncLogs({int limit = 20}) =>
      (select(syncLogs)
            ..orderBy([(t) => OrderingTerm.desc(t.ranAt)])
            ..limit(limit))
          .watch();

  // Case contacts
  Future<int> insertCaseContact(CaseContactsCompanion c) =>
      into(caseContacts).insert(c);
  Future<bool> updateCaseContact(CaseContact c) =>
      update(caseContacts).replace(c);
  Future<int> deleteCaseContact(CaseContact c) =>
      delete(caseContacts).delete(c);
  Stream<List<CaseContact>> watchContactsForCase(int caseId) =>
      (select(caseContacts)
            ..where((c) => c.caseId.equals(caseId))
            ..orderBy([
              (c) => OrderingTerm.desc(c.isPrimary),
              (c) => OrderingTerm(expression: c.id),
            ]))
          .watch();
  Future<List<CaseContact>> getContactsForCase(int caseId) =>
      (select(caseContacts)..where((c) => c.caseId.equals(caseId))).get();

  // Payments
  Future<int> insertPayment(PaymentsCompanion p) => into(payments).insert(p);
  Future<int> deletePayment(Payment p) => delete(payments).delete(p);
  Stream<List<Payment>> watchPaymentsForCase(int caseId) =>
      (select(payments)
            ..where((p) => p.caseId.equals(caseId))
            ..orderBy([(p) => OrderingTerm.desc(p.date)]))
          .watch();
  Future<List<Payment>> getPaymentsForCase(int caseId) =>
      (select(payments)..where((p) => p.caseId.equals(caseId))).get();

  /// Total fee received (kind = fee_received) across all cases — powers the
  /// "outstanding" figure on the dashboard.
  Future<double> totalReceivedForCase(int caseId) async {
    final rows =
        await (select(payments)..where(
              (p) => p.caseId.equals(caseId) & p.kind.equals('fee_received'),
            ))
            .get();
    return rows.fold<double>(0, (a, p) => a + p.amount);
  }

  // Case deadlines
  Future<int> insertDeadline(CaseDeadlinesCompanion d) =>
      into(caseDeadlines).insert(d);
  Future<bool> updateDeadline(CaseDeadline d) =>
      update(caseDeadlines).replace(d);
  Future<int> deleteDeadline(CaseDeadline d) => delete(caseDeadlines).delete(d);
  Stream<List<CaseDeadline>> watchDeadlinesForCase(int caseId) =>
      (select(caseDeadlines)
            ..where((d) => d.caseId.equals(caseId))
            ..orderBy([(d) => OrderingTerm(expression: d.dueDate)]))
          .watch();
  Future<List<CaseDeadline>> getDeadlinesForCase(int caseId) =>
      (select(caseDeadlines)..where((d) => d.caseId.equals(caseId))).get();

  /// Open (not completed) deadlines across all cases, soonest first — for the
  /// dashboard/activity "upcoming deadlines" strip.
  Future<List<CaseDeadline>> getOpenDeadlines({int limit = 50}) =>
      (select(caseDeadlines)
            ..where((d) => d.completed.equals(false))
            ..orderBy([(d) => OrderingTerm(expression: d.dueDate)])
            ..limit(limit))
          .get();
}
