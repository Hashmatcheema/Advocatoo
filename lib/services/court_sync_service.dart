import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/constants.dart';

// ─── Data models ────────────────────────────────────────────────────────────

enum CourtSyncSource { lhc, dsjPunjab }

class CourtHearingResult {
  const CourtHearingResult({
    required this.source,
    required this.caseTitle,
    this.caseNumber,
    this.courtName,
    this.judgeName,
    this.nextHearingDate,
    this.nextHearingPurpose,
    this.lastOutcome,
    this.firNumber,
    this.offence,
    this.policeStation,
    this.localCaseId,
    this.partyName,
    this.lawyerName,
    this.judgmentDate,
    this.judgmentUrl,
  });

  final CourtSyncSource source;
  final String caseTitle;
  final String? caseNumber;
  final String? courtName;
  final String? judgeName;
  final String? nextHearingDate;
  final String? nextHearingPurpose;
  final String? lastOutcome;
  final String? firNumber;
  final String? offence;
  final String? policeStation;
  final int? localCaseId;
  final String? partyName;
  final String? lawyerName;
  final String? judgmentDate;
  final String? judgmentUrl;

  String get sourceLabel =>
      source == CourtSyncSource.lhc ? 'LHC' : 'DSJ Punjab';
}

class CourtSyncResult {
  const CourtSyncResult({
    required this.success,
    required this.hearings,
    this.errorMessage,
    this.syncedAt,
  });

  final bool success;
  final List<CourtHearingResult> hearings;
  final String? errorMessage;
  final DateTime? syncedAt;
}

// ─── Service ────────────────────────────────────────────────────────────────

// DSJ Punjab API — extracted from APK native library via jadx
// Base: https://dsj.punjab.gov.pk/api/processserver/
// Keys extracted from libnative-lib.so
class _DsjConfig {
  static const baseUrl = 'https://dsj.punjab.gov.pk/api/processserver/';
  static const secKey =
      '8c#oawSLPSyH4&CzQC1SC@uE3bO2lW6!f4hSSYIK8TO\$sflmyYXIMJqkMd4R';
  static const appKey = 'loot8154clouddry';
  static const appVersion = '1.0.11';
  static const deviceType = 'android';
}

// LHC — public HTML endpoints (confirmed via jadx + web research)
class _LhcConfig {
  static const dataBaseUrl = 'https://data.lhc.gov.pk/';
  static const lastHearingStatusPath = 'case_management/last_hearing_status';
  static const searchListPath = 'case_management/search_list';
  static const judgmentPath = 'case_management/judgement';
}

class CourtSyncService {
  CourtSyncService._();
  static final CourtSyncService instance = CourtSyncService._();

  final _client = http.Client();

  // Cached DSJ session — avoids re-login on each search
  String? _dsjUserId;
  String? _dsjUserToken;
  String? _dsjLoggedInCnic;

  // ── LHC sync (My Hearings by CNIC) ──────────────────────────────────────

  Future<CourtSyncResult> syncLhc(String lawyerCnic, {String? date}) async {
    final cnic = lawyerCnic.replaceAll('-', '').trim();
    if (cnic.isEmpty) {
      return const CourtSyncResult(
        success: false,
        hearings: [],
        errorMessage:
            'Please add your CNIC in Profile settings to use LHC sync.',
      );
    }

    try {
      final targetDate = date ?? _todayIso();
      final url = Uri.parse(
        '${_LhcConfig.dataBaseUrl}${_LhcConfig.lastHearingStatusPath}',
      );

      final getResp = await _client
          .get(url, headers: _browserHeaders())
          .timeout(const Duration(seconds: 20));

      final cookieHeader = getResp.headers['set-cookie'] ?? '';
      final csrfToken = _extractCsrfToken(getResp.body);

      final postBody = <String, String>{
        'lawyer_cnic': cnic,
        'Lawyer_CNIC': cnic,
        'date': targetDate,
        'csrf_test_name': ?csrfToken,
        'ci_csrf_token': ?csrfToken,
      };

      final postResp = await _client
          .post(
            url,
            headers: {
              ..._browserHeaders(),
              'Content-Type': 'application/x-www-form-urlencoded',
              if (cookieHeader.isNotEmpty) 'Cookie': cookieHeader,
              'Referer': url.toString(),
            },
            body: postBody,
          )
          .timeout(const Duration(seconds: 20));

      final hearings = _parseLhcHtml(postResp.body);
      await _saveLastSync(CourtSyncSource.lhc);
      return CourtSyncResult(
        success: true,
        hearings: hearings,
        syncedAt: DateTime.now(),
      );
    } on Exception catch (e) {
      return CourtSyncResult(
        success: false,
        hearings: [],
        errorMessage:
            'LHC sync failed: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  // ── LHC search by keyword (party name / lawyer name / case title) ────────

  Future<CourtSyncResult> searchLhcByKeyword(String query) async {
    if (query.trim().isEmpty) {
      return const CourtSyncResult(
        success: false,
        hearings: [],
        errorMessage: 'Enter a search term.',
      );
    }
    try {
      final url = Uri.parse(
        '${_LhcConfig.dataBaseUrl}${_LhcConfig.searchListPath}',
      );
      final getResp = await _client
          .get(url, headers: _browserHeaders())
          .timeout(const Duration(seconds: 20));
      final cookieHeader = getResp.headers['set-cookie'] ?? '';
      final csrfToken = _extractCsrfToken(getResp.body);

      final postBody = <String, String>{
        'name': query.trim(),
        'search_name': query.trim(),
        'party_name': query.trim(),
        'keyword': query.trim(),
        'csrf_test_name': ?csrfToken,
        'ci_csrf_token': ?csrfToken,
      };

      final postResp = await _client
          .post(
            url,
            headers: {
              ..._browserHeaders(),
              'Content-Type': 'application/x-www-form-urlencoded',
              if (cookieHeader.isNotEmpty) 'Cookie': cookieHeader,
              'Referer': url.toString(),
            },
            body: postBody,
          )
          .timeout(const Duration(seconds: 20));

      final hearings = _parseLhcHtml(postResp.body);
      return CourtSyncResult(
        success: true,
        hearings: hearings,
        syncedAt: DateTime.now(),
      );
    } on Exception catch (e) {
      return CourtSyncResult(
        success: false,
        hearings: [],
        errorMessage: 'LHC search failed: $e',
      );
    }
  }

  // ── LHC search by case number ────────────────────────────────────────────

  Future<CourtSyncResult> searchLhcByCaseNumber(String caseNo) async {
    if (caseNo.trim().isEmpty) {
      return const CourtSyncResult(
        success: false,
        hearings: [],
        errorMessage: 'Enter a case number.',
      );
    }
    try {
      final url = Uri.parse(
        '${_LhcConfig.dataBaseUrl}${_LhcConfig.searchListPath}',
      );
      final getResp = await _client
          .get(url, headers: _browserHeaders())
          .timeout(const Duration(seconds: 20));
      final cookieHeader = getResp.headers['set-cookie'] ?? '';
      final csrfToken = _extractCsrfToken(getResp.body);

      final postBody = <String, String>{
        'case_no': caseNo.trim(),
        'case_number': caseNo.trim(),
        'reg_no': caseNo.trim(),
        'csrf_test_name': ?csrfToken,
        'ci_csrf_token': ?csrfToken,
      };

      final postResp = await _client
          .post(
            url,
            headers: {
              ..._browserHeaders(),
              'Content-Type': 'application/x-www-form-urlencoded',
              if (cookieHeader.isNotEmpty) 'Cookie': cookieHeader,
              'Referer': url.toString(),
            },
            body: postBody,
          )
          .timeout(const Duration(seconds: 20));

      final hearings = _parseLhcHtml(postResp.body);
      return CourtSyncResult(
        success: true,
        hearings: hearings,
        syncedAt: DateTime.now(),
      );
    } on Exception catch (e) {
      return CourtSyncResult(
        success: false,
        hearings: [],
        errorMessage: 'LHC case search failed: $e',
      );
    }
  }

  // ── LHC judgment search ──────────────────────────────────────────────────

  Future<CourtSyncResult> searchLhcJudgments({
    String? keyword,
    String? caseNo,
    String? date,
  }) async {
    if ((keyword == null || keyword.isEmpty) &&
        (caseNo == null || caseNo.isEmpty)) {
      return const CourtSyncResult(
        success: false,
        hearings: [],
        errorMessage: 'Enter a keyword or case number to search judgments.',
      );
    }
    try {
      final url = Uri.parse(
        '${_LhcConfig.dataBaseUrl}${_LhcConfig.judgmentPath}',
      );
      final getResp = await _client
          .get(url, headers: _browserHeaders())
          .timeout(const Duration(seconds: 20));
      final cookieHeader = getResp.headers['set-cookie'] ?? '';
      final csrfToken = _extractCsrfToken(getResp.body);

      final postBody = <String, String>{
        if (keyword != null && keyword.isNotEmpty) 'keyword': keyword.trim(),
        if (keyword != null && keyword.isNotEmpty) 'name': keyword.trim(),
        if (caseNo != null && caseNo.isNotEmpty) 'case_no': caseNo.trim(),
        if (date != null && date.isNotEmpty) 'date': date.trim(),
        'csrf_test_name': ?csrfToken,
        'ci_csrf_token': ?csrfToken,
      };

      final postResp = await _client
          .post(
            url,
            headers: {
              ..._browserHeaders(),
              'Content-Type': 'application/x-www-form-urlencoded',
              if (cookieHeader.isNotEmpty) 'Cookie': cookieHeader,
              'Referer': url.toString(),
            },
            body: postBody,
          )
          .timeout(const Duration(seconds: 20));

      final hearings = _parseLhcJudgmentsHtml(postResp.body);
      return CourtSyncResult(
        success: true,
        hearings: hearings,
        syncedAt: DateTime.now(),
      );
    } on Exception catch (e) {
      return CourtSyncResult(
        success: false,
        hearings: [],
        errorMessage: 'LHC judgment search failed: $e',
      );
    }
  }

  // ── DSJ Punjab sync (My Cause List) ─────────────────────────────────────

  Future<CourtSyncResult> syncDsj({
    required String cnic,
    String? caseNumber,
    String? districtSubdomain,
    String? date,
  }) async {
    final cleanCnic = cnic.replaceAll('-', '').trim();
    if (cleanCnic.isEmpty && (caseNumber == null || caseNumber.isEmpty)) {
      return const CourtSyncResult(
        success: false,
        hearings: [],
        errorMessage:
            'Please provide your CNIC or a case number to search DSJ Punjab.',
      );
    }

    try {
      final loginResult = await _dsjEnsureLoggedIn(cleanCnic);
      if (!loginResult.$1) {
        if (caseNumber != null && caseNumber.isNotEmpty) {
          return _dsjSearchCaseUnauthenticated(caseNumber, districtSubdomain);
        }
        return CourtSyncResult(
          success: false,
          hearings: [],
          errorMessage: 'DSJ Punjab login failed. Check CNIC or try later.',
        );
      }

      final userId = loginResult.$2!;
      final userToken = loginResult.$3!;

      return _dsjFetchCauseList(
        userId: userId,
        userToken: userToken,
        date: date ?? _todayDdMmYyyy(),
      );
    } on Exception catch (e) {
      return CourtSyncResult(
        success: false,
        hearings: [],
        errorMessage:
            'DSJ sync failed: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  // ── DSJ Punjab search (multi-criteria, requires CNIC login) ─────────────

  Future<CourtSyncResult> searchDsjByCriteria({
    required String cnic,
    String? partyName,
    String? caseNumber,
    String? firNo,
    String? cnicQuery,
    String? date,
  }) async {
    final cleanCnic = cnic.replaceAll('-', '').trim();
    if (cleanCnic.isEmpty) {
      return const CourtSyncResult(
        success: false,
        hearings: [],
        errorMessage: 'CNIC required for DSJ Punjab search. Add it in Profile.',
      );
    }

    try {
      final loginResult = await _dsjEnsureLoggedIn(cleanCnic);
      if (!loginResult.$1) {
        return CourtSyncResult(
          success: false,
          hearings: [],
          errorMessage: 'DSJ Punjab login failed. Check your CNIC in Profile.',
        );
      }
      final userId = loginResult.$2!;
      final userToken = loginResult.$3!;

      final url = Uri.parse('${_DsjConfig.baseUrl}search');
      final body = {
        'sec_key': _DsjConfig.secKey,
        'app_key': _DsjConfig.appKey,
        'APP_VERSION_NO': _DsjConfig.appVersion,
        'user_device_type': _DsjConfig.deviceType,
        'HEADER_APP_KEY': _DsjConfig.appKey,
        'user_id': userId,
        'user_token': userToken,
        if (partyName != null && partyName.isNotEmpty)
          'party_name': partyName.trim(),
        if (caseNumber != null && caseNumber.isNotEmpty)
          'case_number': caseNumber.trim(),
        if (firNo != null && firNo.isNotEmpty) 'fir_no': firNo.trim(),
        if (cnicQuery != null && cnicQuery.isNotEmpty)
          'cnic': cnicQuery.replaceAll('-', '').trim(),
        if (date != null && date.isNotEmpty) 'date': date.trim(),
      };

      final resp = await _client
          .post(
            url,
            headers: {
              'hashkey': _DsjConfig.secKey,
              'HEADER_API_KEY': _DsjConfig.secKey,
              'HEADER_APP_KEY': _DsjConfig.appKey,
              'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: body,
          )
          .timeout(const Duration(seconds: 25));

      if (resp.statusCode != 200) {
        return CourtSyncResult(
          success: false,
          hearings: [],
          errorMessage: 'DSJ Punjab server returned ${resp.statusCode}.',
        );
      }

      try {
        final json = jsonDecode(resp.body) as Map<String, dynamic>;
        final status = json['status'] as int? ?? 0;
        if (status != 1) {
          final msg = json['message']?.toString() ?? 'No results found.';
          return CourtSyncResult(
            success: true,
            hearings: [],
            errorMessage: msg,
          );
        }
        final data = json['data'];
        final hearings = <CourtHearingResult>[];

        if (data is List) {
          for (final item in data) {
            final r = item as Map<String, dynamic>;
            hearings.add(_parseDsjSearchItem(r));
          }
        } else if (data is Map<String, dynamic>) {
          final list =
              data['case_list'] as List<dynamic>? ??
              data['search_list'] as List<dynamic>? ??
              [];
          for (final item in list) {
            hearings.add(_parseDsjSearchItem(item as Map<String, dynamic>));
          }
        }

        return CourtSyncResult(
          success: true,
          hearings: hearings,
          syncedAt: DateTime.now(),
        );
      } catch (_) {
        return CourtSyncResult(
          success: false,
          hearings: [],
          errorMessage: 'Failed to parse DSJ Punjab search response.',
        );
      }
    } on Exception catch (e) {
      return CourtSyncResult(
        success: false,
        hearings: [],
        errorMessage: 'DSJ search failed: $e',
      );
    }
  }

  CourtHearingResult _parseDsjSearchItem(Map<String, dynamic> r) {
    return CourtHearingResult(
      source: CourtSyncSource.dsjPunjab,
      caseTitle:
          r['case_title']?.toString() ??
          r['title']?.toString() ??
          'Unknown Case',
      caseNumber: r['case_number']?.toString() ?? r['case_no']?.toString(),
      courtName: r['court_name']?.toString(),
      judgeName: r['judge_name']?.toString(),
      nextHearingDate: _parseDateToIso(
        r['next_date']?.toString() ?? r['hearing_date']?.toString() ?? '',
      ),
      nextHearingPurpose:
          r['next_stage_name']?.toString() ?? r['stage_name']?.toString(),
      lastOutcome: r['last_stage']?.toString() ?? r['outcome']?.toString(),
      firNumber: r['fir_number']?.toString() ?? r['fir_no']?.toString(),
      offence: r['offence']?.toString(),
      policeStation: r['police_station']?.toString(),
      partyName: r['party_name']?.toString(),
      lawyerName: r['lawyer_name']?.toString(),
    );
  }

  // ── DSJ Punjab session management ────────────────────────────────────────

  Future<(bool, String?, String?)> _dsjEnsureLoggedIn(String cleanCnic) async {
    if (_dsjLoggedInCnic == cleanCnic &&
        _dsjUserId != null &&
        _dsjUserToken != null) {
      return (true, _dsjUserId, _dsjUserToken);
    }
    final result = await _dsjLoginCnic(cleanCnic);
    if (result.$1) {
      _dsjUserId = result.$2;
      _dsjUserToken = result.$3;
      _dsjLoggedInCnic = cleanCnic;
    }
    return result;
  }

  Future<(bool, String?, String?)> _dsjLoginCnic(String cnic) async {
    final url = Uri.parse('${_DsjConfig.baseUrl}user_login_cnic');
    final body = {
      'sec_key': _DsjConfig.secKey,
      'app_key': _DsjConfig.appKey,
      'APP_VERSION_NO': _DsjConfig.appVersion,
      'user_device_type': _DsjConfig.deviceType,
      'HEADER_APP_KEY': _DsjConfig.appKey,
      'user_cnic': cnic,
    };

    final resp = await _client
        .post(
          url,
          headers: {
            'hashkey': _DsjConfig.secKey,
            'HEADER_API_KEY': _DsjConfig.secKey,
            'HEADER_APP_KEY': _DsjConfig.appKey,
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: body,
        )
        .timeout(const Duration(seconds: 20));

    if (resp.statusCode != 200) return (false, null, null);
    try {
      final json = jsonDecode(resp.body) as Map<String, dynamic>;
      final status = json['status'] as int?;
      if (status != 1) return (false, null, null);
      final data = json['data'] as Map<String, dynamic>?;
      final userId = data?['user_id']?.toString();
      final token = data?['user_token']?.toString();
      return (userId != null && token != null, userId, token);
    } catch (_) {
      return (false, null, null);
    }
  }

  Future<CourtSyncResult> _dsjFetchCauseList({
    required String userId,
    required String userToken,
    required String date,
  }) async {
    final url = Uri.parse('${_DsjConfig.baseUrl}cause_list');
    final body = {
      'sec_key': _DsjConfig.secKey,
      'app_key': _DsjConfig.appKey,
      'APP_VERSION_NO': _DsjConfig.appVersion,
      'user_device_type': _DsjConfig.deviceType,
      'HEADER_APP_KEY': _DsjConfig.appKey,
      'user_id': userId,
      'user_token': userToken,
      'date': date,
    };

    final resp = await _client
        .post(
          url,
          headers: {
            'hashkey': _DsjConfig.secKey,
            'HEADER_API_KEY': _DsjConfig.secKey,
            'HEADER_APP_KEY': _DsjConfig.appKey,
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: body,
        )
        .timeout(const Duration(seconds: 20));

    if (resp.statusCode != 200) {
      return CourtSyncResult(
        success: false,
        hearings: [],
        errorMessage: 'DSJ Punjab server returned ${resp.statusCode}.',
      );
    }

    try {
      final json = jsonDecode(resp.body) as Map<String, dynamic>;
      final data = json['data'] as Map<String, dynamic>?;
      final causeListRaw = data?['cause_list'] as List<dynamic>?;
      final header = data?['header'] as Map<String, dynamic>?;
      final courtName = header?['court_name'] as String?;
      final judgeName = header?['judge_name'] as String?;

      final hearings = <CourtHearingResult>[];
      for (final item in causeListRaw ?? []) {
        final sub = item as Map<String, dynamic>;
        final listing = sub['listing'] as List<dynamic>? ?? [];
        for (final row in listing) {
          final r = row as Map<String, dynamic>;
          hearings.add(
            CourtHearingResult(
              source: CourtSyncSource.dsjPunjab,
              caseTitle: r['case_title']?.toString() ?? 'Unknown Case',
              caseNumber: r['case_number']?.toString(),
              courtName: courtName,
              judgeName: judgeName,
              nextHearingDate: _parseDateToIso(
                r['next_date']?.toString() ?? '',
              ),
              nextHearingPurpose: r['next_stage_name']?.toString(),
              lastOutcome: r['stage_name']?.toString(),
              firNumber: r['fir_number']?.toString(),
              offence: r['offence']?.toString(),
              policeStation: r['police_station']?.toString(),
            ),
          );
        }
      }

      await _saveLastSync(CourtSyncSource.dsjPunjab);
      return CourtSyncResult(
        success: true,
        hearings: hearings,
        syncedAt: DateTime.now(),
      );
    } catch (_) {
      return CourtSyncResult(
        success: false,
        hearings: [],
        errorMessage: 'Failed to parse DSJ Punjab response.',
      );
    }
  }

  // Unauthenticated fallback: search DSJ public web for a specific case number
  Future<CourtSyncResult> _dsjSearchCaseUnauthenticated(
    String caseNumber,
    String? district,
  ) async {
    final subdomain = district ?? 'dsj';
    final baseUrl = subdomain == 'dsj'
        ? 'https://dsj.punjab.gov.pk'
        : 'https://dsj${subdomain.toLowerCase()}.punjab.gov.pk';

    try {
      final url = Uri.parse('$baseUrl/search');
      final resp = await _client
          .post(
            url,
            headers: {
              ..._browserHeaders(),
              'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: {'case_number': caseNumber},
          )
          .timeout(const Duration(seconds: 20));

      final hearings = _parseDsjWebHtml(resp.body, caseNumber);
      return CourtSyncResult(
        success: hearings.isNotEmpty,
        hearings: hearings,
        syncedAt: DateTime.now(),
        errorMessage: hearings.isEmpty ? 'No matching cases found.' : null,
      );
    } on Exception catch (e) {
      return CourtSyncResult(
        success: false,
        hearings: [],
        errorMessage: 'DSJ web search failed: $e',
      );
    }
  }

  // ── HTML parsers ─────────────────────────────────────────────────────────

  List<CourtHearingResult> _parseLhcHtml(String html) {
    final doc = html_parser.parse(html);
    final rows = doc.querySelectorAll('table tbody tr');
    final results = <CourtHearingResult>[];

    for (final row in rows) {
      final cells = row.querySelectorAll('td');
      if (cells.length < 4) continue;
      final texts = cells.map((c) => c.text.trim()).toList();

      if (texts[0].isEmpty || texts[0] == 'S.No' || texts[0] == '#') continue;

      final caseTitle = texts.length > 2 ? texts[2] : texts[1];
      if (caseTitle.isEmpty) continue;

      results.add(
        CourtHearingResult(
          source: CourtSyncSource.lhc,
          caseTitle: caseTitle,
          caseNumber: texts.length > 1 ? texts[1] : null,
          courtName: texts.length > 3 ? texts[3] : null,
          nextHearingDate: texts.length > 4 ? _parseDateToIso(texts[4]) : null,
          nextHearingPurpose: texts.length > 5 ? texts[5] : null,
          lastOutcome: texts.length > 6 ? texts[6] : null,
        ),
      );
    }
    return results;
  }

  List<CourtHearingResult> _parseLhcJudgmentsHtml(String html) {
    final doc = html_parser.parse(html);
    final rows = doc.querySelectorAll('table tbody tr');
    final results = <CourtHearingResult>[];

    for (final row in rows) {
      final cells = row.querySelectorAll('td');
      if (cells.length < 3) continue;
      final texts = cells.map((c) => c.text.trim()).toList();
      if (texts[0].isEmpty || texts[0] == 'S.No' || texts[0] == '#') continue;

      // Check for anchor tag with judgment URL
      String? judgmentUrl;
      for (final cell in cells) {
        final anchor = cell.querySelector('a');
        if (anchor != null) {
          judgmentUrl = anchor.attributes['href'];
          break;
        }
      }

      final caseTitle = texts.length > 2 ? texts[2] : texts[1];
      if (caseTitle.isEmpty) continue;

      results.add(
        CourtHearingResult(
          source: CourtSyncSource.lhc,
          caseTitle: caseTitle,
          caseNumber: texts.length > 1 ? texts[1] : null,
          judgmentDate: texts.length > 3 ? _parseDateToIso(texts[3]) : null,
          judgeName: texts.length > 4 ? texts[4] : null,
          judgmentUrl: judgmentUrl,
        ),
      );
    }
    return results;
  }

  List<CourtHearingResult> _parseDsjWebHtml(String html, String caseNumber) {
    final doc = html_parser.parse(html);
    final rows = doc.querySelectorAll('table tbody tr');
    final results = <CourtHearingResult>[];

    for (final row in rows) {
      final cells = row.querySelectorAll('td');
      if (cells.length < 3) continue;
      final texts = cells.map((c) => c.text.trim()).toList();
      if (texts.first.isEmpty) continue;

      results.add(
        CourtHearingResult(
          source: CourtSyncSource.dsjPunjab,
          caseTitle: texts.length > 3 ? texts[3] : texts[1],
          caseNumber: caseNumber,
          nextHearingDate: texts.length > 5 ? _parseDateToIso(texts[5]) : null,
          nextHearingPurpose: texts.length > 4 ? texts[4] : null,
        ),
      );
    }
    return results;
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Map<String, String> _browserHeaders() => {
    'User-Agent':
        'Mozilla/5.0 (Linux; Android 12) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
    'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
    'Accept-Language': 'en-US,en;q=0.5',
  };

  String? _extractCsrfToken(String html) {
    final re = RegExp(
      r"""<input[^>]*name=["'](?:csrf_test_name|ci_csrf_token)["'][^>]*value=["'](.*?)["']""",
      caseSensitive: false,
    );
    return re.firstMatch(html)?.group(1);
  }

  String? _parseDateToIso(String raw) {
    if (raw.isEmpty) return null;
    raw = raw.trim();

    if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(raw)) return raw;

    final slashDash = RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{4})$');
    var m = slashDash.firstMatch(raw);
    if (m != null) {
      final d = m.group(1)!.padLeft(2, '0');
      final mo = m.group(2)!.padLeft(2, '0');
      final y = m.group(3)!;
      return '$y-$mo-$d';
    }

    final monthNames = {
      'jan': '01',
      'feb': '02',
      'mar': '03',
      'apr': '04',
      'may': '05',
      'jun': '06',
      'jul': '07',
      'aug': '08',
      'sep': '09',
      'oct': '10',
      'nov': '11',
      'dec': '12',
    };
    final monthRe = RegExp(r'^(\d{1,2})[- ]([a-zA-Z]{3})[- ](\d{4})$');
    m = monthRe.firstMatch(raw);
    if (m != null) {
      final d = m.group(1)!.padLeft(2, '0');
      final mo = monthNames[m.group(2)!.toLowerCase()] ?? '01';
      final y = m.group(3)!;
      return '$y-$mo-$d';
    }

    return null;
  }

  String _todayIso() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  String _todayDdMmYyyy() {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
  }

  Future<void> _saveLastSync(CourtSyncSource source) async {
    final prefs = await SharedPreferences.getInstance();
    final key = source == CourtSyncSource.lhc
        ? '${AppConstants.keyCourtSyncLastRun}_lhc'
        : '${AppConstants.keyCourtSyncLastRun}_dsj';
    await prefs.setString(key, DateTime.now().toIso8601String());
  }

  Future<DateTime?> getLastSyncTime(CourtSyncSource source) async {
    final prefs = await SharedPreferences.getInstance();
    final key = source == CourtSyncSource.lhc
        ? '${AppConstants.keyCourtSyncLastRun}_lhc'
        : '${AppConstants.keyCourtSyncLastRun}_dsj';
    final raw = prefs.getString(key);
    return raw != null ? DateTime.tryParse(raw) : null;
  }
}
