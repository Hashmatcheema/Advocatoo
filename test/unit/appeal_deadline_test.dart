import 'package:flutter_test/flutter_test.dart';
import 'package:advocatoo/services/appeal_deadline.dart';
import 'package:advocatoo/services/whatsapp_service.dart';

void main() {
  group('AppealDeadlines', () {
    test('civil appeal to District Court is 30 days from judgment', () {
      final t = AppealDeadlines.byId('civil_district')!;
      // Judgment on 1 Jan 2026 -> file by 31 Jan 2026 (30 days added).
      final due = t.dueDateFrom(DateTime(2026, 1, 1));
      expect(due, DateTime(2026, 1, 31));
      expect(t.amount, 30);
    });

    test('civil appeal to High Court is 90 days', () {
      final t = AppealDeadlines.byId('civil_high')!;
      final due = t.dueDateFrom(DateTime(2026, 1, 1));
      expect(due, DateTime(2026, 4, 1)); // 31+28+31 = 90 days
      expect(t.periodLabel, contains('90 days'));
      expect(t.periodLabel, contains('Art 156'));
    });

    test('death sentence appeal reflects the 2023 amendment (30 days)', () {
      final t = AppealDeadlines.byId('criminal_death')!;
      expect(t.amount, 30);
      expect(t.authority, contains('2023'));
    });

    test('acquittal appeal uses 6-month arithmetic, not 180 days', () {
      final t = AppealDeadlines.byId('criminal_acquittal')!;
      expect(t.unit, AppealUnit.months);
      // 15 Jan 2026 + 6 months = 15 Jul 2026.
      expect(t.dueDateFrom(DateTime(2026, 1, 15)), DateTime(2026, 7, 15));
    });

    test('month arithmetic clamps end-of-month overflow', () {
      final t = AppealDeadlines.byId('criminal_acquittal')!;
      // 31 Aug + 6 months = Feb -> clamp to 28 Feb 2027.
      expect(t.dueDateFrom(DateTime(2026, 8, 31)), DateTime(2027, 2, 28));
    });

    test('custom period computes correctly', () {
      final t = AppealDeadlines.custom(45);
      expect(t.dueDateFrom(DateTime(2026, 3, 1)), DateTime(2026, 4, 15));
    });

    test('all shipped types have an authority citation', () {
      for (final t in AppealDeadlines.types) {
        expect(t.authority.trim(), isNotEmpty, reason: t.id);
        expect(t.amount, greaterThan(0));
      }
    });
  });

  group('WhatsApp number normalization (Pakistan)', () {
    test('local 0300 format -> 92300…', () {
      expect(WhatsAppService.normalizePk('0300 1234567'), '923001234567');
      expect(WhatsAppService.normalizePk('0301-2345678'), '923012345678');
    });

    test('already international stays', () {
      expect(WhatsAppService.normalizePk('923001234567'), '923001234567');
      expect(WhatsAppService.normalizePk('+92 300 1234567'), '923001234567');
    });

    test('0092 prefix handled', () {
      expect(WhatsAppService.normalizePk('00923001234567'), '923001234567');
    });

    test('10-digit starting with 3', () {
      expect(WhatsAppService.normalizePk('3001234567'), '923001234567');
    });

    test('empty -> null', () {
      expect(WhatsAppService.normalizePk('   '), isNull);
    });
  });
}
