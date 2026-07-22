import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:advocatoo/database/app_database.dart';
import 'package:advocatoo/services/court_sync_service.dart';

void main() {
  setUp(() {
    AppDatabase.initForTest(NativeDatabase.memory());
  });

  group('SyncedHearings persistence', () {
    test('ensurePersisted stores a result and returns its row id', () async {
      const result = CourtHearingResult(
        source: CourtSyncSource.lhc,
        caseTitle: 'Ali v State',
        caseNumber: 'W.P. 1234/2026',
        courtName: 'Lahore High Court',
        nextHearingDate: '2026-08-10',
      );

      final persisted = await CourtSyncService.instance.ensurePersisted(result);
      expect(persisted.syncedId, isNotNull);
      expect(persisted.isNew, isTrue);

      final row = await AppDatabase.instance.getSyncedHearingByKey(
        'lhc',
        'W.P. 1234/2026',
        'Ali v State',
      );
      expect(row, isNotNull);
      expect(row!.nextHearingDate, '2026-08-10');
    });

    test(
      're-sync with a moved date flags dateChanged and keeps old date',
      () async {
        const first = CourtHearingResult(
          source: CourtSyncSource.lhc,
          caseTitle: 'Ali v State',
          caseNumber: 'W.P. 1234/2026',
          nextHearingDate: '2026-08-10',
        );
        await CourtSyncService.instance.ensurePersisted(first);

        const moved = CourtHearingResult(
          source: CourtSyncSource.lhc,
          caseTitle: 'Ali v State',
          caseNumber: 'W.P. 1234/2026',
          nextHearingDate: '2026-08-19',
        );
        final second = await CourtSyncService.instance.ensurePersisted(moved);

        expect(second.dateChanged, isTrue);
        expect(second.previousHearingDate, '2026-08-10');
        expect(second.nextHearingDate, '2026-08-19');
        expect(second.isNew, isFalse);

        final changed = await AppDatabase.instance.getChangedSyncedHearings();
        expect(changed, hasLength(1));

        // A "court moved your hearing" entry lands in notification history.
        final history = await AppDatabase.instance.getNotificationHistory();
        expect(history.any((h) => h.summary.contains('Court moved')), isTrue);
      },
    );

    test('re-sync with the same date does not flag a change', () async {
      const result = CourtHearingResult(
        source: CourtSyncSource.dsjPunjab,
        caseTitle: 'State v Bashir',
        caseNumber: '445/2026',
        nextHearingDate: '2026-09-01',
      );
      await CourtSyncService.instance.ensurePersisted(result);
      final again = await CourtSyncService.instance.ensurePersisted(result);

      expect(again.dateChanged, isFalse);
      expect(await AppDatabase.instance.getChangedSyncedHearings(), isEmpty);
    });

    test(
      'linking to a case persists and acknowledge clears the flag',
      () async {
        final db = AppDatabase.instance;
        final caseId = await db.insertCase(
          CasesCompanion.insert(
            title: 'Local case',
            createdAt: '2026-01-01T00:00:00.000',
            updatedAt: '2026-01-01T00:00:00.000',
          ),
        );

        const result = CourtHearingResult(
          source: CourtSyncSource.lhc,
          caseTitle: 'Local case',
          caseNumber: 'C-1/2026',
          nextHearingDate: '2026-08-10',
        );
        final persisted = await CourtSyncService.instance.ensurePersisted(
          result,
        );
        await db.linkSyncedHearingToCase(persisted.syncedId!, caseId);

        var row = await db.getSyncedHearingById(persisted.syncedId!);
        expect(row!.linkedCaseId, caseId);

        // Simulate a moved date, then acknowledge.
        const moved = CourtHearingResult(
          source: CourtSyncSource.lhc,
          caseTitle: 'Local case',
          caseNumber: 'C-1/2026',
          nextHearingDate: '2026-08-20',
        );
        await CourtSyncService.instance.ensurePersisted(moved);
        await db.acknowledgeSyncedHearingChange(persisted.syncedId!);

        row = await db.getSyncedHearingById(persisted.syncedId!);
        expect(row!.dateChanged, isFalse);
        expect(row.linkedCaseId, caseId, reason: 'ack must not unlink');
      },
    );

    test('deleting a linked case unlinks the synced record', () async {
      final db = AppDatabase.instance;
      final caseId = await db.insertCase(
        CasesCompanion.insert(
          title: 'Doomed case',
          createdAt: '2026-01-01T00:00:00.000',
          updatedAt: '2026-01-01T00:00:00.000',
        ),
      );
      const result = CourtHearingResult(
        source: CourtSyncSource.lhc,
        caseTitle: 'Doomed case',
        caseNumber: 'D-1/2026',
      );
      final persisted = await CourtSyncService.instance.ensurePersisted(result);
      await db.linkSyncedHearingToCase(persisted.syncedId!, caseId);

      final caseRow = await db.getCaseById(caseId);
      await db.deleteCase(caseRow!);

      final row = await db.getSyncedHearingById(persisted.syncedId!);
      expect(row, isNotNull, reason: 'synced record must survive');
      expect(row!.linkedCaseId, isNull);
    });
  });

  group('SyncLogs', () {
    test('insert and read back in descending order', () async {
      final db = AppDatabase.instance;
      await db.insertSyncLog(
        SyncLogsCompanion.insert(
          source: 'lhc',
          ranAt: '2026-07-01T08:00:00.000',
          success: true,
          foundCount: const Value(5),
          newCount: const Value(2),
        ),
      );
      await db.insertSyncLog(
        SyncLogsCompanion.insert(
          source: 'dsjPunjab',
          ranAt: '2026-07-02T08:00:00.000',
          success: false,
          message: const Value('Court server timed out'),
        ),
      );

      final logs = await db.getRecentSyncLogs();
      expect(logs, hasLength(2));
      expect(logs.first.source, 'dsjPunjab');
      expect(logs.first.success, isFalse);
      expect(logs.last.foundCount, 5);
    });
  });
}
