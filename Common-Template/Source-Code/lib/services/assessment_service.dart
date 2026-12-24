import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/certification_content.dart';
import '../models/assessment.dart';
import '../models/certification.dart';
import '../models/learning.dart';
import '../models/quiz.dart';

/// Stores the latest legal awareness assessment result, quiz history and
/// best certification assessment attempts.
class AssessmentService extends ChangeNotifier {
  AssessmentService([this._prefs]) {
    _load();
  }

  static const String storageKey = 'licensia.assessment.result';
  static const String historyKey = 'licensia.assessment.history';
  static const String certificationKey = 'licensia.certification.results';
  static const String quizHistoryKey = 'licensia.quiz.history';
  static const int maxHistory = 20;
  static const int maxQuizHistory = 60;

  final SharedPreferences? _prefs;
  AssessmentResult? _result;
  List<AssessmentResult> _history = <AssessmentResult>[];
  List<QuizAttempt> _quizHistory = <QuizAttempt>[];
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

  /// Practice quiz attempts in chronological order (oldest first).
  List<QuizAttempt> get quizHistory =>
      List<QuizAttempt>.unmodifiable(_quizHistory);

  /// The most recent attempt for a practice quiz, if it has been taken.
  QuizAttempt? latestQuizAttempt(String quizId) {
    for (var i = _quizHistory.length - 1; i >= 0; i--) {
      if (_quizHistory[i].quizId == quizId) return _quizHistory[i];
    }
    return null;
  }

  /// Highest score earned on a practice quiz, or zero if not attempted yet.
  int bestQuizScore(String quizId) {
    var best = 0;
    for (final attempt in _quizHistory) {
      if (attempt.quizId == quizId && attempt.score > best) {
        best = attempt.score;
      }
    }
    return best;
  }

  bool hasQuizAttempt(String quizId) => latestQuizAttempt(quizId) != null;

  /// Latest quiz attempts that still have incorrect answers, weakest first.
  ///
  /// Each module has one practice quiz. A perfect retake replaces the older
  /// imperfect result and removes the topic from this list. Ties are ordered
  /// by most missed answers and then most recent attempt.
  List<QuizAttempt> get weakTopics {
    final latestByModule = <LearningModuleId, QuizAttempt>{};
    for (final attempt in _quizHistory) {
      latestByModule[attempt.moduleId] = attempt;
    }
    final weak =
        latestByModule.values.where((attempt) => !attempt.isPerfect).toList()
          ..sort((a, b) {
            final byRatio = a.ratio.compareTo(b.ratio);
            if (byRatio != 0) return byRatio;
            final byMissed = (b.total - b.score).compareTo(a.total - a.score);
            if (byMissed != 0) return byMissed;
            return b.completedAt.compareTo(a.completedAt);
          });
    return List<QuizAttempt>.unmodifiable(weak);
  }

  /// Scores a practice quiz automatically from the chosen option indices and
  /// stores the attempt for personalized weak-topic recommendations.
  Future<QuizAttempt> submitQuiz(Quiz quiz, List<int?> selectedIndices) async {
    var score = 0;
    final incorrect = <String>[];
    for (var i = 0; i < quiz.questions.length; i++) {
      final question = quiz.questions[i];
      final selected = i < selectedIndices.length ? selectedIndices[i] : null;
      if (selected == question.correctIndex) {
        score++;
      } else {
        incorrect.add(question.id);
      }
    }

    final attempt = QuizAttempt(
      quizId: quiz.id,
      moduleId: quiz.moduleId,
      score: score,
      total: quiz.questions.length,
      incorrectQuestionIds: List<String>.unmodifiable(incorrect),
      completedAt: DateTime.now(),
    );

    _quizHistory = <QuizAttempt>[..._quizHistory, attempt];
    if (_quizHistory.length > maxQuizHistory) {
      _quizHistory = _quizHistory.sublist(_quizHistory.length - maxQuizHistory);
    }
    notifyListeners();
    await _prefs?.setString(
      quizHistoryKey,
      jsonEncode(
        _quizHistory.map((item) => item.toJson()).toList(growable: false),
      ),
    );
    return attempt;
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
    _quizHistory = <QuizAttempt>[];
    _certifications.clear();
    notifyListeners();
    await _prefs?.remove(storageKey);
    await _prefs?.remove(historyKey);
    await _prefs?.remove(quizHistoryKey);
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
    _quizHistory = _decodeQuizHistory(_prefs?.getString(quizHistoryKey));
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

  static List<QuizAttempt> _decodeQuizHistory(String? raw) {
    if (raw == null || raw.isEmpty) return <QuizAttempt>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final attempts = <QuizAttempt>[];
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            final attempt = QuizAttempt.fromJson(item);
            if (attempt != null) attempts.add(attempt);
          }
        }
        if (attempts.length > maxQuizHistory) {
          return attempts.sublist(attempts.length - maxQuizHistory);
        }
        return attempts;
      }
    } catch (_) {
      // Corrupt practice quiz history is ignored rather than blocking quizzes.
    }
    return <QuizAttempt>[];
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
