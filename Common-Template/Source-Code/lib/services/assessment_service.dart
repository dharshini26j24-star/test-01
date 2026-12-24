import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/assessment.dart';

/// Stores the latest legal awareness assessment result and quiz history.
class AssessmentService extends ChangeNotifier {
  AssessmentService([this._prefs]) {
    _load();
  }

  static const String storageKey = 'licensia.assessment.result';
  static const String historyKey = 'licensia.assessment.history';
  static const int maxHistory = 20;

  final SharedPreferences? _prefs;
  AssessmentResult? _result;
  List<AssessmentResult> _history = <AssessmentResult>[];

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
    notifyListeners();
    await _prefs?.remove(storageKey);
    await _prefs?.remove(historyKey);
  }

  void _load() {
    _result = _decodeResult(_prefs?.getString(storageKey));
    _history = _decodeHistory(_prefs?.getString(historyKey));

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
}
