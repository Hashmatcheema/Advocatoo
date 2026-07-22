import 'dart:async';
import 'dart:convert';
import 'package:drift/drift.dart' show Value;
import 'package:html/parser.dart' as html_parser;
import 'package:http/http.dart' as http;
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

/// DSJ metadata from the `syn` endpoint (districts, their courts, categories).
class DsjDistrict {
  const DsjDistrict(this.id, this.name);
  final int id;
  final String name;
}

class DsjCourt {
  const DsjCourt(this.id, this.districtId, this.judgeName);
  final int id;
  final int districtId;
  final String judgeName;
}

class DsjCategory {
  const DsjCategory(this.id, this.name, this.jurisdiction);
  final int id;
  final String name;
  final String jurisdiction;
}

class DsjMetadata {
  const DsjMetadata({
    required this.districts,
    required this.courts,
    required this.categories,
  });
  final List<DsjDistrict> districts;
  final List<DsjCourt> courts;
  final List<DsjCategory> categories;

  List<DsjCourt> courtsIn(int districtId) =>
      courts.where((c) => c.districtId == districtId).toList();
}

// ─── Service ────────────────────────────────────────────────────────────────

// DSJ Punjab mobile API. Base + keys recovered from libnative-lib.so (jadx) and
// verified live: the request keys go in the POST body. The app_key is the
// base64-looking value — NOT the `loot8154clouddry` string, which the server
// rejects with "Invalid App Key".
class _DsjConfig {
  static const baseUrl = 'https://dsj.punjab.gov.pk/api/processserver/';
  static const secKey =
      '8c#oawSLPSyH4&CzQC1SC@uE3bO2lW6!f4hSSYIK8TO\$sflmyYXIMJqkMd4R';
  static const appKey = 'KqlKcWIu6pYecme464zSCzVajNTV4dzWpHnPXGsbJvM=';
  static const appVersion = '1.0.11';
  static const deviceType = 'android';

  static Map<String, String> baseParams() => {
    'sec_key': secKey,
    'app_key': appKey,
    'APP_VERSION_NO': appVersion,
    'user_device_type': deviceType,
  };
}

// LHC — the public site's own AJAX endpoint (data.lhc.gov.pk). No captcha/CSRF
// for this GET; the LHC app itself is only a WebView wrapper.
class _LhcConfig {
  static const dataBaseUrl = 'https://data.lhc.gov.pk/';
  static const resultPath = 'dynamic/case_status_result.php';
  static const formPath = 'case_management/last_hearing_status';

  /// LHC bench ids as used by the site's bench <select>.
  static const benches = <int, String>{
    1: 'Principal Seat, Lahore',
    2: 'Rawalpindi Bench',
    3: 'Multan Bench',
    4: 'Bahawalpur Bench',
  };
}

class CourtSyncService {
  CourtSyncService._();
  static final CourtSyncService instance = CourtSyncService._();

  final _client = http.Client();

  DsjMetadata? _dsjMeta;

  // ── DSJ metadata (syn) ────────────────────────────────────────────────────

  /// Districts / courts / categories from `syn`, cached for the session.
  /// Powers the district → court pickers so a lawyer can pull every case in
  /// their court. Returns null on failure (caller shows a retry).
  Future<DsjMetadata?> getDsjMetadata({bool forceRefresh = false}) async {
    if (_dsjMeta != null && !forceRefresh) return _dsjMeta;
    try {
      final resp = await _postWithRetry(
        Uri.parse('${_DsjConfig.baseUrl}syn'),
        headers: const {'Content-Type': 'application/x-www-form-urlencoded'},
        body: _DsjConfig.baseParams(),
      );
      if (_responseProblem(resp) != null) return null;
      final json = jsonDecode(resp.body) as Map<String, dynamic>;
      final data = json['data'] as Map<String, dynamic>?;
      if (data == null) return null;

      final districts = <DsjDistrict>[];
      for (final d in (data['district'] as List? ?? [])) {
        final m = d as Map<String, dynamic>;
        final id = _asInt(m['districtId']);
        if (id != null) {
          districts.add(DsjDistrict(id, m['districtName']?.toString() ?? '—'));
        }
      }
      districts.sort((a, b) => a.name.compareTo(b.name));

      final courts = <DsjCourt>[];
      for (final c in (data['courts'] as List? ?? [])) {
        final m = c as Map<String, dynamic>;
        final id = _asInt(m['court_id']);
        final did = _asInt(m['district_id']);
        if (id != null && did != null) {
          courts.add(DsjCourt(id, did, m['judge_name']?.toString() ?? 'Court'));
        }
      }

      final categories = <DsjCategory>[];
      for (final j in (data['category'] as List? ?? [])) {
        final jm = j as Map<String, dynamic>;
        final jn = jm['jurisdiction_name']?.toString() ?? '';
        for (final cat in (jm['categories'] as List? ?? [])) {
          final cm = cat as Map<String, dynamic>;
          final id = _asInt(cm['id']);
          if (id != null) {
            categories.add(DsjCategory(id, cm['name']?.toString() ?? '—', jn));
          }
        }
      }

      _dsjMeta = DsjMetadata(
        districts: districts,
        courts: courts,
        categories: categories,
      );
      return _dsjMeta;
    } catch (_) {
      return null;
    }
  }

  // ── DSJ search (no login; district-scoped) ────────────────────────────────

  Future<CourtSyncResult> _dsjSearch(
    Map<String, String> params, {
    required String emptyMessage,
  }) async {
    try {
      final resp = await _postWithRetry(
        Uri.parse('${_DsjConfig.baseUrl}search'),
        headers: const {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {..._DsjConfig.baseParams(), ...params},
      );
      final problem = _responseProblem(resp);
      if (problem != null) {
        await _logSync(
          CourtSyncSource.dsjPunjab,
          success: false,
          message: problem,
        );
        return CourtSyncResult(
          success: false,
          hearings: const [],
          errorMessage: problem,
        );
      }

      final json = jsonDecode(resp.body) as Map<String, dynamic>;
      if (json['status'] == false) {
        final msg = json['message']?.toString() ?? 'Search failed.';
        return CourtSyncResult(
          success: false,
          hearings: const [],
          errorMessage: msg,
        );
      }
      final data = json['data'] as Map<String, dynamic>?;
      final list = data?['case_list'] as List? ?? [];
      final parsed = list
          .map((e) => _parseDsjCase(e as Map<String, dynamic>))
          .toList();

      if (parsed.isEmpty) {
        return CourtSyncResult(
          success: true,
          hearings: const [],
          errorMessage: emptyMessage,
          syncedAt: DateTime.now(),
        );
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
    } on Exception catch (e) {
      final friendly = _friendlyNetworkError(e);
      await _logSync(
        CourtSyncSource.dsjPunjab,
        success: false,
        message: friendly,
      );
      return CourtSyncResult(
        success: false,
        hearings: const [],
        errorMessage: friendly,
      );
    }
  }

  /// Every case in a court (with next hearing dates) — the "sync my court" flow.
  Future<CourtSyncResult> dsjSearchByCourt(int districtId, int courtId) =>
      _dsjSearch({
        'district_id': '$districtId',
        'court_id': '$courtId',
      }, emptyMessage: 'No cases found for this court.');

  Future<CourtSyncResult> dsjSearchByCaseNo(
    int districtId,
    String caseNo, {
    String? year,
  }) => _dsjSearch({
    'district_id': '$districtId',
    'case_no': caseNo.trim(),
    if (year != null && year.isNotEmpty) 'year': year.trim(),
  }, emptyMessage: 'No case found with that number.');

  Future<CourtSyncResult> dsjSearchByFir(
    int districtId,
    String firNo, {
    String? firYear,
  }) => _dsjSearch({
    'district_id': '$districtId',
    'fir_no': firNo.trim(),
    if (firYear != null && firYear.isNotEmpty) 'fir_year': firYear.trim(),
  }, emptyMessage: 'No case found for that FIR.');

  Future<CourtSyncResult> dsjSearchByCategory(int districtId, int categoryId) =>
      _dsjSearch({
        'district_id': '$districtId',
        'category_id': '$categoryId',
      }, emptyMessage: 'No cases found in this category.');

  CourtHearingResult _parseDsjCase(Map<String, dynamic> r) {
    final fir = _str(r['firno']);
    final firYear = _str(r['firyear']);
    return CourtHearingResult(
      source: CourtSyncSource.dsjPunjab,
      caseTitle: _str(r['case_title_eng']) ?? 'Unknown Case',
      caseNumber: _str(r['case_number']),
      judgeName: _str(r['judge_name_eng']),
      nextHearingDate: _parseDateToIso(_str(r['case_next_hiring_date']) ?? ''),
      nextHearingPurpose: _str(r['case_stage']),
      lastOutcome: _str(r['case_status']),
      firNumber: fir != null ? (firYear != null ? '$fir/$firYear' : fir) : null,
      offence: _str(r['offence']) ?? _str(r['case_category_name_eng']),
      policeStation: _str(r['police_station_eng']),
    );
  }

  // ── DSJ cause list (no login; a court's list for a date) ──────────────────

  Future<CourtSyncResult> dsjCauseList({
    required int districtId,
    required int courtId,
    String? date,
  }) async {
    try {
      final resp = await _postWithRetry(
        Uri.parse('${_DsjConfig.baseUrl}cause_list'),
        headers: const {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          ..._DsjConfig.baseParams(),
          'district_id': '$districtId',
          'court_id': '$courtId',
          'date': date ?? _todayDdMmYyyy(),
        },
      );
      final problem = _responseProblem(resp);
      if (problem != null) {
        return CourtSyncResult(
          success: false,
          hearings: const [],
          errorMessage: problem,
        );
      }
      final json = jsonDecode(resp.body) as Map<String, dynamic>;
      final data = json['data'] as Map<String, dynamic>?;
      final header = data?['header'] as Map<String, dynamic>?;
      final courtName = _str(header?['court_name']);
      final judgeName = _str(header?['judge_name']);
      final groups = data?['cause_list'] as List? ?? [];

      final parsed = <CourtHearingResult>[];
      for (final g in groups) {
        final listing = (g as Map<String, dynamic>)['listing'] as List? ?? [];
        for (final row in listing) {
          final r = row as Map<String, dynamic>;
          parsed.add(
            CourtHearingResult(
              source: CourtSyncSource.dsjPunjab,
              caseTitle:
                  _str(r['case_title']) ??
                  _str(r['case_title_eng']) ??
                  'Unknown Case',
              caseNumber: _str(r['case_number']),
              courtName: courtName,
              judgeName: judgeName,
              nextHearingDate: _parseDateToIso(
                _str(r['next_date']) ?? _str(r['case_next_hiring_date']) ?? '',
              ),
              nextHearingPurpose:
                  _str(r['next_stage_name']) ?? _str(r['case_stage']),
              lastOutcome: _str(r['stage_name']) ?? _str(r['case_status']),
            ),
          );
        }
      }

      if (parsed.isEmpty) {
        return CourtSyncResult(
          success: true,
          hearings: const [],
          errorMessage: 'No hearings listed for this court on that date.',
          syncedAt: DateTime.now(),
        );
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
    } on Exception catch (e) {
      final friendly = _friendlyNetworkError(e);
      await _logSync(
        CourtSyncSource.dsjPunjab,
        success: false,
        message: friendly,
      );
      return CourtSyncResult(
        success: false,
        hearings: const [],
        errorMessage: friendly,
      );
    }
  }

  // ── LHC search (site AJAX endpoint; no login) ─────────────────────────────

  static Map<int, String> get lhcBenches => _LhcConfig.benches;

  /// LHC "Last Hearing Status" search. [bench] is 1–4 (see [lhcBenches]).
  /// Provide a party name and/or case number.
  Future<CourtSyncResult> lhcSearch({
    int bench = 1,
    String? partyName,
    String? caseNumber,
    String? hearingDate,
  }) async {
    if ((partyName == null || partyName.trim().isEmpty) &&
        (caseNumber == null || caseNumber.trim().isEmpty)) {
      return const CourtSyncResult(
        success: false,
        hearings: [],
        errorMessage: 'Enter a party name or case number to search LHC.',
      );
    }
    try {
      final uri = Uri.parse('${_LhcConfig.dataBaseUrl}${_LhcConfig.resultPath}')
          .replace(
            queryParameters: {
              'courtName': '',
              'bench': '$bench',
              'caseNumber': caseNumber?.trim() ?? '',
              'hearingDate': hearingDate ?? '',
              'partyName': partyName?.trim() ?? '',
            },
          );
      final resp = await _getWithRetry(
        uri,
        headers: {
          ..._browserHeaders(),
          'X-Requested-With': 'XMLHttpRequest',
          'Referer': '${_LhcConfig.dataBaseUrl}${_LhcConfig.formPath}',
        },
      );
      final problem = _responseProblem(resp);
      if (problem != null) {
        await _logSync(CourtSyncSource.lhc, success: false, message: problem);
        return CourtSyncResult(
          success: false,
          hearings: const [],
          errorMessage: problem,
        );
      }

      final parsed = _parseLhcResultTable(resp.body);
      if (parsed.isEmpty) {
        return const CourtSyncResult(
          success: true,
          hearings: [],
          errorMessage: 'No matching cases found on LHC.',
        );
      }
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

  /// Parses the LHC AJAX result: rows of
  /// `[Case # | Location | Title | Last Hearing Date | Short Result]`, with a
  /// judge name in an `<h3>` above each judge's table. Title cell reads
  /// `PETITIONER::RESPONDENT VS<date>`.
  List<CourtHearingResult> _parseLhcResultTable(String html) {
    final doc = html_parser.parse(html);
    final results = <CourtHearingResult>[];
    String? currentJudge;

    for (final el in doc.querySelectorAll('h3, tr')) {
      if (el.localName == 'h3') {
        final t = el.text.trim();
        if (t.isNotEmpty) currentJudge = t;
        continue;
      }
      final cells = el.querySelectorAll('td');
      if (cells.length < 5) continue;
      final texts = cells.map((c) => c.text.trim()).toList();
      final caseNo = texts[0];
      if (caseNo.isEmpty || caseNo.toLowerCase() == 'case #') continue;

      final titleCell = texts[2];
      final title = titleCell
          .replaceAll(RegExp(r'\s*VS\s*\d{4}-\d{2}-\d{2}\s*$'), '')
          .replaceAll('::', ' vs ')
          .trim();
      final lastDate = texts.length > 4 ? texts[4] : texts[3];

      results.add(
        CourtHearingResult(
          source: CourtSyncSource.lhc,
          caseTitle: title.isEmpty ? caseNo : title,
          caseNumber: caseNo,
          judgeName: currentJudge,
          courtName: texts[1].isEmpty ? null : texts[1],
          nextHearingDate: _parseDateToIso(lastDate),
          lastOutcome: texts.length > 4 && texts[3].isNotEmpty
              ? texts[3]
              : null,
        ),
      );
    }
    return results;
  }

  // ── Auto-sync on launch when stale ───────────────────────────────────────

  /// Re-runs the saved court/bench searches when the last sync is older than
  /// [staleness]. No-op when nothing is saved. Safe to call on every launch.
  Future<void> maybeAutoSync({
    Duration staleness = const Duration(hours: 12),
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (!(prefs.getBool(AppConstants.keyAutoSyncEnabled) ?? true)) return;

    final now = DateTime.now();

    final dId = prefs.getInt('${AppConstants.keyCourtSyncDsjDistrict}_id');
    final cId = prefs.getInt('${AppConstants.keyCourtSyncDsjDistrict}_court');
    if (dId != null && cId != null) {
      final last = await getLastSyncTime(CourtSyncSource.dsjPunjab);
      if (last == null || now.difference(last) >= staleness) {
        try {
          await dsjSearchByCourt(dId, cId);
        } catch (_) {}
      }
    }

    final lhcName = prefs.getString('lhc_saved_party');
    final lhcBench = prefs.getInt('lhc_saved_bench') ?? 1;
    if (lhcName != null && lhcName.isNotEmpty) {
      final last = await getLastSyncTime(CourtSyncSource.lhc);
      if (last == null || now.difference(last) >= staleness) {
        try {
          await lhcSearch(bench: lhcBench, partyName: lhcName);
        } catch (_) {}
      }
    }
  }

  /// Persist the court a lawyer syncs so auto-sync can repeat it.
  Future<void> saveDsjCourtPreference(int districtId, int courtId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      '${AppConstants.keyCourtSyncDsjDistrict}_id',
      districtId,
    );
    await prefs.setInt(
      '${AppConstants.keyCourtSyncDsjDistrict}_court',
      courtId,
    );
  }

  Future<(int, int)?> getDsjCourtPreference() async {
    final prefs = await SharedPreferences.getInstance();
    final d = prefs.getInt('${AppConstants.keyCourtSyncDsjDistrict}_id');
    final c = prefs.getInt('${AppConstants.keyCourtSyncDsjDistrict}_court');
    return (d != null && c != null) ? (d, c) : null;
  }

  Future<void> saveLhcPreference(int bench, String partyName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('lhc_saved_bench', bench);
    await prefs.setString('lhc_saved_party', partyName);
  }

  // ── Persistence & diff detection ─────────────────────────────────────────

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

  Future<List<CourtHearingResult>> getPersistedResults(
    CourtSyncSource source,
  ) async {
    final rows = await AppDatabase.instance
        .watchSyncedHearings(source: source.name)
        .first;
    return rows.map(resultFromRow).toList();
  }

  Future<CourtHearingResult> ensurePersisted(CourtHearingResult h) async {
    if (h.syncedId != null) return h;
    final (enriched, _, _) = await _persistResults(h.source, [h]);
    return enriched.first;
  }

  /// Upserts results into synced_hearings, detecting date changes and firing a
  /// "court moved your hearing" notification when the next date shifts.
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
    } catch (_) {}
  }

  // ── Network robustness ───────────────────────────────────────────────────

  static const _timeout = Duration(seconds: 25);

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

  // ── Helpers ───────────────────────────────────────────────────────────────

  Map<String, String> _browserHeaders() => {
    'User-Agent':
        'Mozilla/5.0 (Linux; Android 12) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
    'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
    'Accept-Language': 'en-US,en;q=0.5',
  };

  static int? _asInt(Object? v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '');
  }

  static String? _str(Object? v) {
    final s = v?.toString().trim();
    return (s == null || s.isEmpty || s == 'null') ? null : s;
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
      return '${m.group(3)}-$mo-$d';
    }

    const monthNames = {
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
      return '${m.group(3)}-$mo-$d';
    }
    return null;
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
