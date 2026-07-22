import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:advocatoo/database/app_database.dart';

void main() {
  setUp(() {
    AppDatabase.initForTest(NativeDatabase.memory());
  });

  Future<int> makeCase(AppDatabase db, {double? fee}) => db.insertCase(
    CasesCompanion.insert(
      title: 'Test case',
      feeAgreed: Value(fee),
      createdAt: '2026-01-01T00:00:00.000',
      updatedAt: '2026-01-01T00:00:00.000',
    ),
  );

  group('CaseContacts', () {
    test('insert, primary ordering, and read back', () async {
      final db = AppDatabase.instance;
      final caseId = await makeCase(db);
      await db.insertCaseContact(
        CaseContactsCompanion.insert(
          caseId: caseId,
          name: 'Client Ali',
          phone: '03001234567',
          role: const Value('Client'),
          createdAt: '2026-01-01T00:00:00.000',
        ),
      );
      await db.insertCaseContact(
        CaseContactsCompanion.insert(
          caseId: caseId,
          name: 'Witness Bilal',
          phone: '03007654321',
          isPrimary: const Value(true),
          role: const Value('Witness'),
          createdAt: '2026-01-01T00:00:00.000',
        ),
      );
      final contacts = await db.watchContactsForCase(caseId).first;
      expect(contacts, hasLength(2));
      // Primary sorts first.
      expect(contacts.first.name, 'Witness Bilal');
    });
  });

  group('Payments & balance', () {
    test('received total and outstanding compute correctly', () async {
      final db = AppDatabase.instance;
      final caseId = await makeCase(db, fee: 100000);
      await db.insertPayment(
        PaymentsCompanion.insert(
          caseId: caseId,
          amount: 30000,
          date: '2026-02-01',
          createdAt: '2026-02-01T00:00:00.000',
        ),
      );
      await db.insertPayment(
        PaymentsCompanion.insert(
          caseId: caseId,
          amount: 20000,
          date: '2026-03-01',
          createdAt: '2026-03-01T00:00:00.000',
        ),
      );
      // An expense must NOT count as received.
      await db.insertPayment(
        PaymentsCompanion.insert(
          caseId: caseId,
          kind: const Value('expense'),
          amount: 5000,
          date: '2026-03-02',
          createdAt: '2026-03-02T00:00:00.000',
        ),
      );
      final received = await db.totalReceivedForCase(caseId);
      expect(received, 50000);

      final caseRow = await db.getCaseById(caseId);
      expect(caseRow!.feeAgreed! - received, 50000); // outstanding
    });
  });

  group('CaseDeadlines', () {
    test('open deadlines sorted by due date; completed excluded', () async {
      final db = AppDatabase.instance;
      final caseId = await makeCase(db);
      await db.insertDeadline(
        CaseDeadlinesCompanion.insert(
          caseId: caseId,
          title: 'Later appeal',
          dueDate: '2026-06-01',
          createdAt: '2026-01-01T00:00:00.000',
        ),
      );
      final soonId = await db.insertDeadline(
        CaseDeadlinesCompanion.insert(
          caseId: caseId,
          title: 'Sooner appeal',
          dueDate: '2026-02-01',
          createdAt: '2026-01-01T00:00:00.000',
        ),
      );
      final open = await db.getOpenDeadlines();
      expect(open.first.title, 'Sooner appeal');

      // Marking done removes it from the open list.
      final soon = await db
          .getDeadlinesForCase(caseId)
          .then((l) => l.firstWhere((d) => d.id == soonId));
      await db.updateDeadline(soon.copyWith(completed: true));
      final openAfter = await db.getOpenDeadlines();
      expect(openAfter.map((d) => d.title), isNot(contains('Sooner appeal')));
    });
  });

  group('deleteCase cascade covers new tables', () {
    test('contacts, payments, deadlines removed with the case', () async {
      final db = AppDatabase.instance;
      final caseId = await makeCase(db, fee: 50000);
      await db.insertCaseContact(
        CaseContactsCompanion.insert(
          caseId: caseId,
          name: 'X',
          phone: '03001234567',
          createdAt: '2026-01-01T00:00:00.000',
        ),
      );
      await db.insertPayment(
        PaymentsCompanion.insert(
          caseId: caseId,
          amount: 1000,
          date: '2026-01-02',
          createdAt: '2026-01-02T00:00:00.000',
        ),
      );
      await db.insertDeadline(
        CaseDeadlinesCompanion.insert(
          caseId: caseId,
          title: 'D',
          dueDate: '2026-02-01',
          createdAt: '2026-01-01T00:00:00.000',
        ),
      );

      final caseRow = await db.getCaseById(caseId);
      await db.deleteCase(caseRow!);

      expect(await db.getContactsForCase(caseId), isEmpty);
      expect(await db.getPaymentsForCase(caseId), isEmpty);
      expect(await db.getDeadlinesForCase(caseId), isEmpty);
    });
  });
}
