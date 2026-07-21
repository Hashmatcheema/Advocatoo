import 'dart:async';
import 'dart:convert';
import 'package:drift/drift.dart' show Value;
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'package:shared_preferences/shared_preferences.dart';

import '../database/app_database.dart';
import '../utils/constants.dart';
import 'notification_service.dart';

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
    this.previousHearingDate,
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
    this.syncedId,
    this.isNew = false,
    this.dateChanged = false,
  });

  final CourtSyncSource source;
  final String caseTitle;
  final String? caseNumber;
  final String? courtName;
  final String? judgeName;
  final String? nextHearingDate;

  /// The date we had stored before the court moved it (diff detection).
  final String? previousHearingDate;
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

  /// Row id in synced_hearings once persisted (null for ad-hoc search results).
  final int? syncedId;

  /// First time this record has ever been seen by a sync.
  final bool isNew;

  /// The court changed the hearing date since the last sync.
  final bool dateChanged;

  String get sourceLabel =>
      source == CourtSyncSource.lhc ? 'LHC' : 'DSJ Punjab';

  CourtHearingResult copyWith({
    int? localCaseId,
    int? syncedId,
    bool? isNew,
    bool? dateChanged,
    String? previousHearingDate,
  }) {
    return CourtHearingResult(
      source: source,
      caseTitle: caseTitle,
      caseNumber: caseNumber,
      courtName: courtName,
      judgeName: judgeName,
      nextHearingDate: nextHearingDate,
      previousHearingDate: previousHearingDate ?? this.previousHearingDate,
      nextHearingPurpose: nextHearingPurpose,
      lastOutcome: lastOutcome,
      firNumber: firNumber,
      offence: offence,
      policeStation: policeStation,
      localCaseId: localCaseId ?? this.localCaseId,
      partyName: partyName,
      lawyerName: lawyerName,
      judgmentDate: judgmentDate,
      judgmentUrl: judgmentUrl,
      syncedId: syncedId ?? this.syncedId,
      isNew: isNew ?? this.isNew,
      dateChanged: dateChanged ?? this.dateChanged,
    );
  }
}

class CourtSyncResult {
  const CourtSyncResult({
    required this.success,
    required this.hearings,
    this.errorMessage,
    this.syncedAt,
    this.newCount = 0,
    this.changedCount = 0,
  });

  final bool success;
  final List<CourtHearingResult> hearings;
  final String? errorMessage;
  final DateTime? syncedAt;

  /// Records first seen in this sync.
  final int newCount;

  /// Records whose hearing date the court moved since the last sync.
  final int changedCount;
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

      final getResp = await _getWithRetry(url, headers: _browserHeaders());

      final cookieHeader = getResp.headers['set-cookie'] ?? '';
      final csrfToken = _extractCsrfToken(getResp.body);

      final postBody = <String, String>{
        'lawyer_cnic': cnic,
        'Lawyer_CNIC': cnic,
        'date': targetDate,
        'csrf_test_name': ?csrfToken,
        'ci_csrf_token': ?csrfToken,
      };

      final postResp = await _postWithRetry(
        url,
        headers: {
          ..._browserHeaders(),
          'Content-Type': 'application/x-www-form-urlencoded',
          if (cookieHeader.isNotEmpty) 'Cookie': cookieHeader,
          'Referer': url.toString(),
        },
        body: postBody,
      );

      final problem = _responseProblem(postResp);
      if (problem != null) {
        await _logSync(CourtSyncSource.lhc, success: false, message: problem);
        return CourtSyncResult(
          success: false,
          hearings: const [],
          errorMessage: problem,
        );
      }

      final parsed = _parseLhcHtml(postResp.body);
      final (hearings, newCount, changedCount) = await _persistResults(
        CourtSyncSource.lhc,
        parsed,
      );
      await _saveLastSync(CourtSyncSource.lhc);
      await _logSync(
        CourtSyncSource.lhc,
        success: true,
        found: hearings.length,
        newCount: newCount,
        changedCount: changedCount,
      );
      return CourtSyncResult(
        success: true,
        hearings: hearings,
        syncedAt: DateTime.now(),
        newCount: newCount,
        changedCount: changedCount,
      );
    } on Exception catch (e) {
      final friendly = _friendlyNetworkError(e);
      await _logSync(CourtSyncSource.lhc, success: false, message: friendly);
      return CourtSyncResult(
        success: false,
        hearings: const [],
        errorMessage: friendly,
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
      final getResp = await _getWithRetry(url, headers: _browserHeaders());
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

      final postResp = await _postWithRetry(
        url,
        headers: {
          ..._browserHeaders(),
          'Content-Type': 'application/x-www-form-urlencoded',
          if (cookieHeader.isNotEmpty) 'Cookie': cookieHeader,
          'Referer': url.toString(),
        },
        body: postBody,
      );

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
        errorMessage: _friendlyNetworkError(e),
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
      final getResp = await _getWithRetry(url, headers: _browserHeaders());
      final cookieHeader = getResp.headers['set-cookie'] ?? '';
      final csrfToken = _extractCsrfToken(getResp.body);

      final postBody = <String, String>{
        'case_no': caseNo.trim(),
        'case_number': caseNo.trim(),
        'reg_no': caseNo.trim(),
        'csrf_test_name': ?csrfToken,
        'ci_csrf_token': ?csrfToken,
      };

      final postResp = await _postWithRetry(
        url,
        headers: {
          ..._browserHeaders(),
          'Content-Type': 'application/x-www-form-urlencoded',
          if (cookieHeader.isNotEmpty) 'Cookie': cookieHeader,
          'Referer': url.toString(),
        },
        body: postBody,
      );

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
        errorMessage: _friendlyNetworkError(e),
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
      final getResp = await _getWithRetry(url, headers: _browserHeaders());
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

      final postResp = await _postWithRetry(
        url,
        headers: {
          ..._browserHeaders(),
          'Content-Type': 'application/x-www-form-urlencoded',
          if (cookieHeader.isNotEmpty) 'Cookie': cookieHeader,
          'Referer': url.toString(),
        },
        body: postBody,
      );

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
        errorMessage: _friendlyNetworkError(e),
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
        errorMessage: _friendlyNetworkError(e),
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

      final resp = await _postWithRetry(
        url,
        headers: {
          'hashkey': _DsjConfig.secKey,
          'HEADER_API_KEY': _DsjConfig.secKey,
          'HEADER_APP_KEY': _DsjConfig.appKey,
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: body,
      );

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
        errorMessage: _friendlyNetworkError(e),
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

    final resp = await _postWithRetry(
      url,
      headers: {
        'hashkey': _DsjConfig.secKey,
        'HEADER_API_KEY': _DsjConfig.secKey,
        'HEADER_APP_KEY': _DsjConfig.appKey,
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: body,
    );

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

    final resp = await _postWithRetry(
      url,
      headers: {
        'hashkey': _DsjConfig.secKey,
        'HEADER_API_KEY': _DsjConfig.secKey,
        'HEADER_APP_KEY': _DsjConfig.appKey,
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: body,
    );

    final problem = _responseProblem(resp);
    if (problem != null) {
      await _logSync(CourtSyncSource.dsjPunjab, success: false, message: problem);
      return CourtSyncResult(
        success: false,
        hearings: const [],
        errorMessage: problem,
      );
    }

    try {
      final json = jsonDecode(resp.body) as Map<String, dynamic>;
      final data = json['data'] as Map<String, dynamic>?;
      final causeListRaw = data?['cause_list'] as List<dynamic>?;
      final header = data?['header'] as Map<String, dynamic>?;
      final courtName = header?['court_name'] as String?;
      final judgeName = header?['judge_name'] as String?;

      final parsed = <CourtHearingResult>[];
      for (final item in causeListRaw ?? []) {
        final sub = item as Map<String, dynamic>;
        final listing = sub['listing'] as List<dynamic>? ?? [];
        for (final row in listing) {
          final r = row as Map<String, dynamic>;
          parsed.add(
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

      final (hearings, newCount, changedCount) = await _persistResults(
        CourtSyncSource.dsjPunjab,
        parsed,
      );
      await _saveLastSync(CourtSyncSource.dsjPunjab);
      await _logSync(
        CourtSyncSource.dsjPunjab,
        success: true,
        found: hearings.length,
        newCount: newCount,
        changedCount: changedCount,
      );
      return CourtSyncResult(
        success: true,
        hearings: hearings,
        syncedAt: DateTime.now(),
        newCount: newCount,
        changedCount: changedCount,
      );
    } catch (_) {
      const msg =
          'The DSJ Punjab response could not be read. The service may have changed — please update the app or try later.';
      await _logSync(CourtSyncSource.dsjPunjab, success: false, message: msg);
      return const CourtSyncResult(
        success: false,
        hearings: [],
        errorMessage: msg,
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
      final resp = await _postWithRetry(
        url,
        headers: {
          ..._browserHeaders(),
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {'case_number': caseNumber},
      );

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
        errorMessage: _friendlyNetworkError(e),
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

  // ── Network robustness ───────────────────────────────────────────────────

  static const _timeout = Duration(seconds: 20);

  /// Sends a request with up to 2 retries (2s, 4s backoff) on timeouts,
  /// connection errors, and 5xx responses. Non-transient responses are
  /// returned to the caller untouched.
  Future<http.Response> _withRetry(
    Future<http.Response> Function() send,
  ) async {
    Exception lastError = Exception('request failed');
    for (var attempt = 0; attempt < 3; attempt++) {
      if (attempt > 0) {
        await Future<void>.delayed(Duration(seconds: 2 * attempt));
      }
      try {
        final resp = await send();
        if (resp.statusCode >= 500 && attempt < 2) continue;
        return resp;
      } on Exception catch (e) {
        lastError = e;
        if (attempt == 2) rethrow;
      }
    }
    throw lastError;
  }

  Future<http.Response> _getWithRetry(
    Uri url, {
    Map<String, String>? headers,
  }) => _withRetry(() => _client.get(url, headers: headers).timeout(_timeout));

  Future<http.Response> _postWithRetry(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
  }) => _withRetry(
    () => _client.post(url, headers: headers, body: body).timeout(_timeout),
  );

  /// Maps a raw network exception to a message a lawyer can act on.
  String _friendlyNetworkError(Object e) {
    final s = e.toString();
    if (e is TimeoutException) {
      return 'The court server took too long to respond. Check your connection and try again.';
    }
    if (s.contains('SocketException') ||
        s.contains('Failed host lookup') ||
        s.contains('Connection refused') ||
        e is http.ClientException) {
      return 'Could not reach the court server. Check your internet connection.';
    }
    if (s.contains('HandshakeException') || s.contains('CERTIFICATE')) {
      return 'Secure connection to the court server failed. Try again later.';
    }
    return 'Sync failed: ${s.replaceAll('Exception: ', '')}';
  }

  /// Returns a user-facing problem description for a non-usable response,
  /// or null when the response looks fine to parse.
  String? _responseProblem(http.Response resp) {
    switch (resp.statusCode) {
      case 200:
        break;
      case 429:
        return 'The court server is rate-limiting requests. Wait a few minutes and try again.';
      case 403:
        return 'The court server refused the request. Try again later.';
      case 502:
      case 503:
        return 'The court website appears to be down for maintenance. Try again later.';
      default:
        return 'The court server returned an unexpected response (${resp.statusCode}). Try again later.';
    }
    final body = resp.body.toLowerCase();
    if (body.contains('captcha') ||
        body.contains('are you a robot') ||
        body.contains('cf-challenge')) {
      return 'The court website is asking for human verification. Open it in a browser once, then retry.';
    }
    return null;
  }

  // ── Persistence & diff detection ─────────────────────────────────────────

  /// Upserts sync results into synced_hearings, detecting date changes
  /// against what we last stored. Returns the enriched results plus counts.
  /// Fires a notification when the court moved a hearing.
  Future<(List<CourtHearingResult>, int, int)> _persistResults(
    CourtSyncSource source,
    List<CourtHearingResult> hearings,
  ) async {
    final db = AppDatabase.instance;
    final now = DateTime.now().toIso8601String();
    final enriched = <CourtHearingResult>[];
    var newCount = 0;
    var changedCount = 0;

    for (final h in hearings) {
      final existing = await db.getSyncedHearingByKey(
        source.name,
        h.caseNumber,
        h.caseTitle,
      );

      if (existing == null) {
        newCount++;
        final id = await db.insertSyncedHearing(
          SyncedHearingsCompanion.insert(
            source: source.name,
            caseTitle: h.caseTitle,
            caseNumber: Value(h.caseNumber),
            courtName: Value(h.courtName),
            judgeName: Value(h.judgeName),
            nextHearingDate: Value(h.nextHearingDate),
            nextHearingPurpose: Value(h.nextHearingPurpose),
            lastOutcome: Value(h.lastOutcome),
            firNumber: Value(h.firNumber),
            offence: Value(h.offence),
            policeStation: Value(h.policeStation),
            partyName: Value(h.partyName),
            lawyerName: Value(h.lawyerName),
            judgmentDate: Value(h.judgmentDate),
            judgmentUrl: Value(h.judgmentUrl),
            firstSeenAt: now,
            lastSeenAt: now,
          ),
        );
        enriched.add(h.copyWith(syncedId: id, isNew: true));
        continue;
      }

      final moved =
          h.nextHearingDate != null &&
          existing.nextHearingDate != null &&
          h.nextHearingDate != existing.nextHearingDate;
      if (moved) changedCount++;

      await db.updateSyncedHearing(
        existing.copyWith(
          caseTitle: h.caseTitle,
          courtName: Value(h.courtName ?? existing.courtName),
          judgeName: Value(h.judgeName ?? existing.judgeName),
          nextHearingDate: Value(h.nextHearingDate ?? existing.nextHearingDate),
          previousHearingDate: moved
              ? Value(existing.nextHearingDate)
              : Value(existing.previousHearingDate),
          nextHearingPurpose: Value(
            h.nextHearingPurpose ?? existing.nextHearingPurpose,
          ),
          lastOutcome: Value(h.lastOutcome ?? existing.lastOutcome),
          firNumber: Value(h.firNumber ?? existing.firNumber),
          offence: Value(h.offence ?? existing.offence),
          policeStation: Value(h.policeStation ?? existing.policeStation),
          partyName: Value(h.partyName ?? existing.partyName),
          lawyerName: Value(h.lawyerName ?? existing.lawyerName),
          judgmentDate: Value(h.judgmentDate ?? existing.judgmentDate),
          judgmentUrl: Value(h.judgmentUrl ?? existing.judgmentUrl),
          lastSeenAt: now,
          dateChanged: moved || existing.dateChanged,
        ),
      );

      enriched.add(
        h.copyWith(
          syncedId: existing.id,
          localCaseId: existing.linkedCaseId,
          dateChanged: moved || existing.dateChanged,
          previousHearingDate: moved
              ? existing.nextHearingDate
              : existing.previousHearingDate,
        ),
      );

      if (moved) {
        await _notifyDateChange(existing, h);
      }
    }
    return (enriched, newCount, changedCount);
  }

  Future<void> _notifyDateChange(
    SyncedHearing existing,
    CourtHearingResult fresh,
  ) async {
    final db = AppDatabase.instance;
    final summary =
        'Court moved "${fresh.caseTitle}" from '
        '${_displayDate(existing.nextHearingDate)} to '
        '${_displayDate(fresh.nextHearingDate)}';
    await db.insertNotificationHistory(
      NotificationHistoryCompanion.insert(
        triggeredAt: DateTime.now().toIso8601String(),
        summary: summary,
      ),
    );
    await NotificationService.instance.showNow(
      // Stable per-record id keeps repeat alerts for the same case collapsed.
      id: 700000 + existing.id,
      title: 'Hearing date changed',
      body: summary,
    );
  }

  String _displayDate(String? iso) {
    if (iso == null || iso.isEmpty) return 'unknown';
    final parts = iso.split('-');
    if (parts.length != 3) return iso;
    return '${parts[2]}/${parts[1]}/${parts[0]}';
  }

  Future<void> _logSync(
    CourtSyncSource source, {
    required bool success,
    String? message,
    int found = 0,
    int newCount = 0,
    int changedCount = 0,
  }) async {
    try {
      await AppDatabase.instance.insertSyncLog(
        SyncLogsCompanion.insert(
          source: source.name,
          ranAt: DateTime.now().toIso8601String(),
          success: success,
          message: Value(message),
          foundCount: Value(found),
          newCount: Value(newCount),
          changedCount: Value(changedCount),
        ),
      );
    } catch (_) {
      // Logging must never break a sync.
    }
  }

  /// Rehydrates a persisted synced_hearings row into the UI model.
  static CourtHearingResult resultFromRow(SyncedHearing row) {
    return CourtHearingResult(
      source: row.source == CourtSyncSource.lhc.name
          ? CourtSyncSource.lhc
          : CourtSyncSource.dsjPunjab,
      caseTitle: row.caseTitle,
      caseNumber: row.caseNumber,
      courtName: row.courtName,
      judgeName: row.judgeName,
      nextHearingDate: row.nextHearingDate,
      previousHearingDate: row.previousHearingDate,
      nextHearingPurpose: row.nextHearingPurpose,
      lastOutcome: row.lastOutcome,
      firNumber: row.firNumber,
      offence: row.offence,
      policeStation: row.policeStation,
      partyName: row.partyName,
      lawyerName: row.lawyerName,
      judgmentDate: row.judgmentDate,
      judgmentUrl: row.judgmentUrl,
      localCaseId: row.linkedCaseId,
      syncedId: row.id,
      dateChanged: row.dateChanged,
    );
  }

  /// Loads the last persisted "My Hearings" results for a source, so the sync
  /// screen shows known data before the user re-syncs.
  Future<List<CourtHearingResult>> getPersistedResults(
    CourtSyncSource source,
  ) async {
    final rows = await AppDatabase.instance
        .watchSyncedHearings(source: source.name)
        .first;
    return rows.map(resultFromRow).toList();
  }

  /// Persists an ad-hoc search result (search results are not stored during
  /// search) so it can be linked to a case and diffed on future syncs.
  /// Returns the enriched result with its synced_hearings row id.
  Future<CourtHearingResult> ensurePersisted(CourtHearingResult h) async {
    if (h.syncedId != null) return h;
    final (enriched, _, _) = await _persistResults(h.source, [h]);
    return enriched.first;
  }

  // ── Auto-sync on launch when stale ───────────────────────────────────────

  /// Runs "My Hearings" syncs for both sources when the last successful sync
  /// is older than [staleness]. No-op without a CNIC or when disabled in
  /// settings. Safe to call on every app launch.
  Future<void> maybeAutoSync({
    Duration staleness = const Duration(hours: 12),
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(AppConstants.keyAutoSyncEnabled) ?? true)) return;

    final cnic = prefs.getString(AppConstants.keyProfileCnic) ?? '';
    if (cnic.trim().isEmpty) return;

    final now = DateTime.now();
    for (final source in CourtSyncSource.values) {
      final last = await getLastSyncTime(source);
      if (last != null && now.difference(last) < staleness) continue;
      try {
        if (source == CourtSyncSource.lhc) {
          await syncLhc(cnic);
        } else {
          await syncDsj(cnic: cnic);
        }
      } catch (_) {
        // Background attempt — failures are recorded in sync logs.
      }
    }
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
