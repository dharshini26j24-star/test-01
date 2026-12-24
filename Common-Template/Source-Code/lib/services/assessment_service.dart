import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/assessment.dart';

/// Stores the latest initial legal awareness assessment result on the device.
class AssessmentService extends ChangeNotifier {
  AssessmentService([this._prefs]) {
    _result = _load();
  }

  static const String storageKey = 'licensia.assessment.result';

  final SharedPreferences? _prefs;
  AssessmentResult? _result;

  AssessmentResult? get result => _result;

  bool get hasResult => _result != null;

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
    notifyListeners();
    await _prefs?.setString(storageKey, jsonEncode(result.toJson()));
    return result;
  }

  Future<void> reset() async {
    _result = null;
    notifyListeners();
    await _prefs?.remove(storageKey);
  }

  AssessmentResult? _load() {
    final raw = _prefs?.getString(storageKey);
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
}
