import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/certification_content.dart';
import '../models/assessment.dart';
import '../models/certification.dart';

/// Stores the latest legal awareness assessment result, quiz history and
/// best certification assessment attempts.
class AssessmentService extends ChangeNotifier {
  AssessmentService([this._prefs]) {
    _load();
  }

  static const String storageKey = 'licensia.assessment.result';
  static const String historyKey = 'licensia.assessment.history';
  static const String certificationKey = 'licensia.certification.results';
  static const int maxHistory = 20;

  final SharedPreferences? _prefs;
  AssessmentResult? _result;
  List<AssessmentResult> _history = <AssessmentResult>[];
  final Map<CertificationLevel, CertificationAttempt> _certifications =
      <CertificationLevel, CertificationAttempt>{};

  AssessmentResult? get result => _result;

  bool get hasResult => _result != null;

  /// Quiz attempts in chronological order (oldest first).
  List<AssessmentResult> get history =>
      List<AssessmentResult>.unmodifiable(_history);

  int get attemptCount => _history.length;

  int get bestScore {
    var best = 0;
    for (final attempt in _history) {
      if (attempt.score > best) best = attempt.score;
    }
    return best;
  }

  /// Best stored attempt for a certification level, if it has been taken.
  CertificationAttempt? certificationFor(CertificationLevel level) =>
      _certifications[level];

  bool isCertified(CertificationLevel level) =>
      _certifications[level]?.passed ?? false;

  int get certifiedCount =>
      CertificationLevel.values.where((level) => isCertified(level)).length;

  /// Beginner is open to everyone; each later level needs the previous pass.
  bool isCertificationUnlocked(CertificationLevel level) {
    switch (level) {
      case CertificationLevel.beginner:
        return true;
      case CertificationLevel.intermediate:
        return isCertified(CertificationLevel.beginner);
      case CertificationLevel.finalCertification:
        return isCertified(CertificationLevel.beginner) &&
            isCertified(CertificationLevel.intermediate);
    }
  }

  /// Scores a certification attempt and stores it when it beats the previous
  /// best score for that level.
  Future<CertificationAttempt> submitCertification(
    CertificationLevel level,
    Map<String, int> selectedIndices,
  ) async {
    final assessment = certificationAssessmentFor(level);
    var score = 0;
    for (final question in assessment.questions) {
      if (selectedIndices[question.id] == question.correctIndex) score++;
    }

    final attempt = CertificationAttempt(
      level: level,
      score: score,
      total: assessment.total,
      passed: assessment.isPassed(score),
      completedAt: DateTime.now(),
    );

    final previous = _certifications[level];
    if (previous == null || attempt.score >= previous.score) {
      _certifications[level] = attempt;
    }
    notifyListeners();
    await _saveCertifications();
    return attempt;
  }

  Future<AssessmentResult> submit(Map<String, int> selectedIndices) async {
    var score = 0;
    final incorrect = <AssessmentTopic>{};

    for (final question in kAssessmentQuestions) {
      if (selectedIndices[question.id] == question.correctIndex) {
        score++;
      } else {
        incorrect.add(question.topic);
      }
    }

    final result = AssessmentResult(
      score: score,
      total: kAssessmentQuestions.length,
      incorrectTopics: incorrect,
      completedAt: DateTime.now(),
    );

    _result = result;
    _history = <AssessmentResult>[..._history, result];
    if (_history.length > maxHistory) {
      _history = _history.sublist(_history.length - maxHistory);
    }
    notifyListeners();
    await _prefs?.setString(storageKey, jsonEncode(result.toJson()));
    await _prefs?.setString(
      historyKey,
      jsonEncode(
        _history.map((attempt) => attempt.toJson()).toList(growable: false),
      ),
    );
    return result;
  }

  Future<void> reset() async {
    _result = null;
    _history = <AssessmentResult>[];
    _certifications.clear();
    notifyListeners();
    await _prefs?.remove(storageKey);
    await _prefs?.remove(historyKey);
    await _prefs?.remove(certificationKey);
  }

  Future<void> _saveCertifications() async {
    await _prefs?.setString(
      certificationKey,
      jsonEncode(
        _certifications.values
            .map((attempt) => attempt.toJson())
            .toList(growable: false),
      ),
    );
  }

  void _load() {
    _result = _decodeResult(_prefs?.getString(storageKey));
    _history = _decodeHistory(_prefs?.getString(historyKey));
    _certifications.addAll(
      _decodeCertifications(_prefs?.getString(certificationKey)),
    );

    // Older installs only stored the latest result, so seed history from it.
    if (_history.isEmpty && _result != null) {
      _history = <AssessmentResult>[_result!];
    } else if (_result == null && _history.isNotEmpty) {
      _result = _history.last;
    }
  }

  static AssessmentResult? _decodeResult(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AssessmentResult.fromJson(decoded);
      }
    } catch (_) {
      // Corrupt data is treated as "not taken yet".
    }
    return null;
  }

  static List<AssessmentResult> _decodeHistory(String? raw) {
    if (raw == null || raw.isEmpty) return <AssessmentResult>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final attempts = <AssessmentResult>[];
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            final attempt = AssessmentResult.fromJson(item);
            if (attempt != null) attempts.add(attempt);
          }
        }
        if (attempts.length > maxHistory) {
          return attempts.sublist(attempts.length - maxHistory);
        }
        return attempts;
      }
    } catch (_) {
      // Corrupt history is ignored rather than blocking the assessment.
    }
    return <AssessmentResult>[];
  }

  static Map<CertificationLevel, CertificationAttempt> _decodeCertifications(
    String? raw,
  ) {
    final attempts = <CertificationLevel, CertificationAttempt>{};
    if (raw == null || raw.isEmpty) return attempts;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        for (final item in decoded) {
          if (item is! Map<String, dynamic>) continue;
          final attempt = CertificationAttempt.fromJson(item);
          if (attempt == null) continue;
          final existing = attempts[attempt.level];
          if (existing == null || attempt.score >= existing.score) {
            attempts[attempt.level] = attempt;
          }
        }
      }
    } catch (_) {
      // Corrupt certification data is ignored rather than blocking the app.
    }
    return attempts;
  }
}
