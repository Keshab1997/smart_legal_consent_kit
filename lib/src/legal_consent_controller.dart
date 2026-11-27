import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'legal_strings.dart';

class AiFlagReport {
  final DateTime createdAt;
  final AiReportReason reason;
  final String responseSnippet;
  final String? promptSnippet;
  final String? note;

  const AiFlagReport({
    required this.createdAt,
    required this.reason,
    required this.responseSnippet,
    this.promptSnippet,
    this.note,
  });

  Map<String, dynamic> toJson() => <String, dynamic>{
        'createdAt': createdAt.toUtc().toIso8601String(),
        'reason': reason.name,
        'responseSnippet': _clip(responseSnippet, 280),
        if (promptSnippet != null && promptSnippet!.trim().isNotEmpty)
          'promptSnippet': _clip(promptSnippet!, 180),
        if (note != null && note!.trim().isNotEmpty)
          'note': _clip(note!.trim(), 240),
      };

  factory AiFlagReport.fromJson(Map<String, dynamic> json) {
    final reasonName = json['reason'] as String? ?? AiReportReason.other.name;
    final parsedReason = AiReportReason.values.firstWhere(
      (r) => r.name == reasonName,
      orElse: () => AiReportReason.other,
    );
    return AiFlagReport(
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      reason: parsedReason,
      responseSnippet: json['responseSnippet'] as String? ?? '',
      promptSnippet: json['promptSnippet'] as String?,
      note: json['note'] as String?,
    );
  }

  static String _clip(String input, int maxChars) {
    if (input.length <= maxChars) return input;
    return '${input.substring(0, maxChars - 1)}…';
  }
}

class LegalConsentController extends ChangeNotifier {
  static const String _kAcceptedVersionKey = 'legal_consent.accepted_version';
  static const String _kAcceptedAtKey = 'legal_consent.accepted_at';
  static const String _kFlagReportsKey = 'legal_consent.ai_flag_reports';

  final SharedPreferences _prefs;
  final String requiredPolicyVersion;
  final int maxStoredReports;
  final Future<void> Function(AiFlagReport report)? onReportSubmitted;
  final DateTime Function() _now;

  String? _acceptedVersion;
  DateTime? _acceptedAt;
  final List<AiFlagReport> _reports = <AiFlagReport>[];
  int _wipeCount = 0;

  LegalConsentController._({
    required SharedPreferences prefs,
    required this.requiredPolicyVersion,
    required this.maxStoredReports,
    required this.onReportSubmitted,
    required DateTime Function() now,
  })  : _prefs = prefs,
        _now = now {
    _reloadFromPrefs();
  }

  static Future<LegalConsentController> create({
    SharedPreferences? prefs,
    String requiredPolicyVersion = '1.0',
    int maxStoredReports = 30,
    Future<void> Function(AiFlagReport report)? onReportSubmitted,
    DateTime Function()? now,
  }) async {
    final resolvedPrefs = prefs ?? await SharedPreferences.getInstance();
    return LegalConsentController._(
      prefs: resolvedPrefs,
      requiredPolicyVersion: requiredPolicyVersion,
      maxStoredReports: maxStoredReports < 1 ? 1 : maxStoredReports,
      onReportSubmitted: onReportSubmitted,
      now: now ?? DateTime.now,
    );
  }

  bool get hasAcceptedCurrentPolicy =>
      _acceptedVersion == requiredPolicyVersion;

  String? get acceptedVersion => _acceptedVersion;
  DateTime? get acceptedAt => _acceptedAt;
  List<AiFlagReport> get flaggedReports => List.unmodifiable(_reports);
  int get wipeCount => _wipeCount;

  void _reloadFromPrefs() {
    _acceptedVersion = _prefs.getString(_kAcceptedVersionKey);
    final rawAcceptedAt = _prefs.getString(_kAcceptedAtKey);
    _acceptedAt =
        rawAcceptedAt == null ? null : DateTime.tryParse(rawAcceptedAt);
    _reports.clear();
    final rawList = _prefs.getStringList(_kFlagReportsKey) ?? const <String>[];
    for (final item in rawList) {
      try {
        final map = jsonDecode(item) as Map<String, dynamic>;
        _reports.add(AiFlagReport.fromJson(map));
      } catch (_) {
        // Ignore corrupted entries safely.
      }
    }
  }

  Future<void> acceptCurrentPolicy() async {
    final timestamp = _now().toUtc();
    _acceptedVersion = requiredPolicyVersion;
    _acceptedAt = timestamp;
    await _prefs.setString(_kAcceptedVersionKey, requiredPolicyVersion);
    await _prefs.setString(_kAcceptedAtKey, timestamp.toIso8601String());
    notifyListeners();
  }

  Future<AiFlagReport> submitAiFlagReport({
    required AiReportReason reason,
    required String responseSnippet,
    String? promptSnippet,
    String? note,
  }) async {
    final report = AiFlagReport(
      createdAt: _now().toUtc(),
      reason: reason,
      responseSnippet: responseSnippet,
      promptSnippet: promptSnippet,
      note: note,
    );
    _reports.insert(0, report);
    if (_reports.length > maxStoredReports) {
      _reports.removeRange(maxStoredReports, _reports.length);
    }
    await _prefs.setStringList(
      _kFlagReportsKey,
      _reports.map((r) => jsonEncode(r.toJson())).toList(growable: false),
    );
    if (onReportSubmitted != null) {
      await onReportSubmitted!(report);
    }
    notifyListeners();
    return report;
  }

  /// Play Store Data Safety compliant local wipe: clears `SharedPreferences`
  /// (except [preserveKeys]) and awaits [extraWipe] for any SQLite/Hive/files.
  Future<void> wipeAllLocalData({
    Set<String> preserveKeys = const <String>{},
    Future<void> Function()? extraWipe,
  }) async {
    final preserved = <String, Object?>{};
    for (final key in preserveKeys) {
      if (_prefs.containsKey(key)) {
        preserved[key] = _prefs.get(key);
      }
    }
    await _prefs.clear();
    for (final entry in preserved.entries) {
      final val = entry.value;
      if (val is bool) {
        await _prefs.setBool(entry.key, val);
      } else if (val is int) {
        await _prefs.setInt(entry.key, val);
      } else if (val is double) {
        await _prefs.setDouble(entry.key, val);
      } else if (val is String) {
        await _prefs.setString(entry.key, val);
      } else if (val is List<String>) {
        await _prefs.setStringList(entry.key, val);
      }
    }
    if (extraWipe != null) {
      await extraWipe();
    }
    _reloadFromPrefs();
    _wipeCount += 1;
    notifyListeners();
  }
}
