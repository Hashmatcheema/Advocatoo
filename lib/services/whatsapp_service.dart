import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../database/app_database.dart';
import '../utils/constants.dart';

/// Sends case updates to a saved contact over WhatsApp. Composes the message
/// from the case's next hearing (and last outcome) so a lawyer answers the
/// constant "what's happening with my case?" question in one tap.
class WhatsAppService {
  WhatsAppService._();
  static final WhatsAppService instance = WhatsAppService._();

  /// Convert a Pakistani number to the international form wa.me expects
  /// (923xxxxxxxxx). Returns null if it can't be made sense of.
  static String? normalizePk(String raw) {
    var d = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.isEmpty) return null;
    if (d.startsWith('0092')) d = d.substring(4);
    if (d.startsWith('92') && d.length == 12) return d;
    if (d.startsWith('0') && d.length == 11) return '92${d.substring(1)}';
    if (d.length == 10 && d.startsWith('3')) return '92$d';
    if (d.startsWith('92')) return d; // already international-ish
    return d; // last resort — let WhatsApp decide
  }

  /// Case-update message, English or Urdu, from the soonest upcoming hearing.
  static Future<String> buildUpdateMessage(
    int caseId, {
    required bool urdu,
    String? senderName,
  }) async {
    final db = AppDatabase.instance;
    final c = await db.getCaseById(caseId);
    final title = c?.title ?? 'your case';
    final court = c?.courtId != null
        ? (await db.getCourtById(c!.courtId!))?.name
        : null;

    final hearings = await db.getHearingsForCase(caseId);
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final upcoming =
        hearings.where((h) => h.hearingDate.compareTo(today) >= 0).toList()
          ..sort((a, b) => a.hearingDate.compareTo(b.hearingDate));
    final next = upcoming.isNotEmpty ? upcoming.first : null;
    final dateStr = next != null
        ? DateFormat(
            AppConstants.dateFormatPattern,
          ).format(DateTime.parse(next.hearingDate))
        : null;
    final timeStr = _formatTime(next?.hearingTime);

    if (urdu) {
      final lines = <String>['السلام علیکم،', 'آپ کے مقدمہ "$title" کی اپڈیٹ:'];
      if (dateStr != null) {
        lines.add(
          'اگلی پیشی: $dateStr${timeStr != null ? ' وقت $timeStr' : ''}',
        );
      } else {
        lines.add('فی الحال کوئی اگلی تاریخ مقرر نہیں۔');
      }
      if (court != null) lines.add('عدالت: $court');
      if (next?.purpose != null) lines.add('مقصد: ${next!.purpose}');
      lines.add(
        senderName != null && senderName.isNotEmpty
            ? '— $senderName'
            : '— آپ کا وکیل',
      );
      return lines.join('\n');
    }

    final lines = <String>[
      'Assalam-o-Alaikum,',
      'Update on your case "$title":',
    ];
    if (dateStr != null) {
      lines.add(
        'Next hearing: $dateStr${timeStr != null ? ' at $timeStr' : ''}',
      );
    } else {
      lines.add('No next hearing date is fixed yet.');
    }
    if (court != null) lines.add('Court: $court');
    if (next?.purpose != null) lines.add('Purpose: ${next!.purpose}');
    lines.add(
      senderName != null && senderName.isNotEmpty
          ? '— $senderName'
          : '— Your counsel',
    );
    return lines.join('\n');
  }

  /// Opens WhatsApp to [phone] with [message] prefilled. Returns false if no
  /// handler could be launched.
  Future<bool> send(String phone, String message) async {
    final number = normalizePk(phone);
    if (number == null) return false;
    final uri = Uri.parse(
      'https://wa.me/$number?text=${Uri.encodeComponent(message)}',
    );
    if (await canLaunchUrl(uri)) {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return false;
  }

  static String? _formatTime(String? time24h) {
    if (time24h == null || time24h.isEmpty) return null;
    final parts = time24h.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    final period = h >= 12 ? 'PM' : 'AM';
    var h12 = h % 12;
    if (h12 == 0) h12 = 12;
    return '$h12:${m.toString().padLeft(2, '0')} $period';
  }
}
