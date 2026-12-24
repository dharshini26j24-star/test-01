import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/learning_content.dart' as learning;
import '../data/quiz_content.dart' as quiz_data;
import '../models/learning.dart';
import '../models/quiz.dart';

/// Offline content repository for lessons, modules, quizzes and questions.
///
/// Bundled content is used by default. When an administrator edits, adds or
/// removes content, the full customized curriculum is stored locally and the
/// active lists used by learner screens are synced immediately.
class ContentService extends ChangeNotifier {
  ContentService([this._prefs, DateTime Function()? clock])
    : _clock = clock ?? DateTime.now {
    _load();
  }

  static const String storageKey = 'licensia.content';

  final SharedPreferences? _prefs;
  final DateTime Function() _clock;
  List<LearningModule> _modules = List<LearningModule>.of(
    learning.kBundledLearningModules,
  );
  List<Quiz> _quizzes = List<Quiz>.of(quiz_data.kBundledQuizzes);
  bool _customized = false;

  List<LearningModule> get modules =>
      List<LearningModule>.unmodifiable(_modules);

  List<Quiz> get quizzes => List<Quiz>.unmodifiable(_quizzes);

  bool get isCustomized => _customized;

  int get lessonCount => learning.kAllLessons.length;

  int get quizCount => _quizzes.length;

  int get questionCount =>
      _quizzes.fold<int>(0, (total, quiz) => total + quiz.questions.length);

  Lesson? lessonById(String id) => learning.findLessonById(id);

  LearningModule? moduleForLesson(String lessonId) =>
      learning.moduleForLesson(lessonId);

  Quiz? quizById(String id) {
    for (final quiz in _quizzes) {
      if (quiz.id == id) return quiz;
    }
    return null;
  }

  /// Generates a unique identifier for a new lesson.
  String newLessonId() {
    final existing = learning.kAllLessons.map((lesson) => lesson.id).toSet();
    return _newId('lesson', existing);
  }

  /// Generates a unique identifier for a new quiz.
  String newQuizId() {
    final existing = _quizzes.map((quiz) => quiz.id).toSet();
    return _newId('quiz', existing);
  }

  /// Generates a unique identifier for a new question.
  String newQuestionId(String quizId) {
    final existing = <String>{
      for (final quiz in _quizzes)
        for (final question in quiz.questions) question.id,
    };
    return _newId('$quizId-q', existing);
  }

  String _newId(String prefix, Set<String> existing) {
    var candidate = '$prefix-${_clock().microsecondsSinceEpoch}';
    var suffix = 1;
    while (existing.contains(candidate)) {
      suffix++;
      candidate = '$prefix-${_clock().microsecondsSinceEpoch}-$suffix';
    }
    return candidate;
  }

  /// Adds or replaces a lesson in [moduleId], moving it if its id already
  /// exists in another module.
  Future<bool> saveLesson(LearningModuleId moduleId, Lesson lesson) async {
    if (!_isValidLesson(lesson)) return false;
    if (!_modules.any((module) => module.id == moduleId)) return false;

    final updated = <LearningModule>[];
    for (final module in _modules) {
      final lessons = module.lessons
          .where((item) => item.id != lesson.id)
          .toList(growable: true);
      if (module.id == moduleId) lessons.add(lesson);
      updated.add(module.copyWith(lessons: List<Lesson>.unmodifiable(lessons)));
    }
    _modules = updated;
    await _commit();
    return true;
  }

  /// Deletes a lesson from whichever module contains it.
  Future<bool> deleteLesson(String lessonId) async {
    var removed = false;
    final updated = <LearningModule>[];
    for (final module in _modules) {
      final lessons = module.lessons
          .where((lesson) => lesson.id != lessonId)
          .toList(growable: false);
      if (lessons.length != module.lessons.length) removed = true;
      updated.add(module.copyWith(lessons: List<Lesson>.unmodifiable(lessons)));
    }
    if (!removed) return false;
    _modules = updated;
    await _commit();
    return true;
  }

  /// Adds or replaces a quiz by id.
  Future<bool> saveQuiz(Quiz quiz) async {
    if (quiz.id.trim().isEmpty) return false;
    if (quiz.title.en.trim().isEmpty && quiz.title.ta.trim().isEmpty) {
      return false;
    }
    if (quiz.description.en.trim().isEmpty &&
        quiz.description.ta.trim().isEmpty) {
      return false;
    }
    final cleaned = quiz.copyWith(
      questions: List<QuizQuestion>.unmodifiable(quiz.questions),
    );
    final index = _quizzes.indexWhere((item) => item.id == quiz.id);
    if (index < 0) {
      _quizzes = <Quiz>[..._quizzes, cleaned];
    } else {
      _quizzes = List<Quiz>.of(_quizzes)..[index] = cleaned;
    }
    await _commit();
    return true;
  }

  /// Deletes a quiz and all of its questions.
  Future<bool> deleteQuiz(String quizId) async {
    final updated = _quizzes.where((quiz) => quiz.id != quizId).toList();
    if (updated.length == _quizzes.length) return false;
    _quizzes = updated;
    await _commit();
    return true;
  }

  /// Adds or replaces a question inside [quizId].
  Future<bool> saveQuestion(String quizId, QuizQuestion question) async {
    if (!_isValidQuestion(question)) return false;
    final index = _quizzes.indexWhere((quiz) => quiz.id == quizId);
    if (index < 0) return false;
    final quiz = _quizzes[index];
    final questions = List<QuizQuestion>.of(quiz.questions);
    final existingIndex = questions.indexWhere((q) => q.id == question.id);
    if (existingIndex < 0) {
      questions.add(question);
    } else {
      questions[existingIndex] = question;
    }
    final updated = List<Quiz>.of(_quizzes)
      ..[index] = quiz.copyWith(
        questions: List<QuizQuestion>.unmodifiable(questions),
      );
    _quizzes = updated;
    await _commit();
    return true;
  }

  /// Removes one question from [quizId].
  Future<bool> deleteQuestion(String quizId, String questionId) async {
    final index = _quizzes.indexWhere((quiz) => quiz.id == quizId);
    if (index < 0) return false;
    final quiz = _quizzes[index];
    final questions = quiz.questions
        .where((question) => question.id != questionId)
        .toList();
    if (questions.length == quiz.questions.length) return false;
    final updated = List<Quiz>.of(_quizzes)
      ..[index] = quiz.copyWith(
        questions: List<QuizQuestion>.unmodifiable(questions),
      );
    _quizzes = updated;
    await _commit();
    return true;
  }

  /// Restores the bundled content and forgets local overrides.
  Future<void> resetToDefaults() async {
    _modules = List<LearningModule>.of(learning.kBundledLearningModules);
    _quizzes = List<Quiz>.of(quiz_data.kBundledQuizzes);
    _customized = false;
    _syncActiveContent();
    notifyListeners();
    await _prefs?.remove(storageKey);
  }

  bool _isValidLesson(Lesson lesson) => lesson.id.trim().isNotEmpty;

  bool _isValidQuestion(QuizQuestion question) {
    if (question.id.trim().isEmpty) return false;
    if (question.prompt.en.trim().isEmpty &&
        question.prompt.ta.trim().isEmpty) {
      return false;
    }
    if (question.explanation.en.trim().isEmpty &&
        question.explanation.ta.trim().isEmpty) {
      return false;
    }
    if (question.options.length < 2) return false;
    if (question.correctIndex < 0 ||
        question.correctIndex >= question.options.length) {
      return false;
    }
    return question.options.every(
      (option) => option.en.trim().isNotEmpty || option.ta.trim().isNotEmpty,
    );
  }

  Future<void> _commit() async {
    _customized = true;
    _syncActiveContent();
    notifyListeners();
    await _save();
  }

  void _syncActiveContent() {
    learning.syncLearningContent(_modules);
    quiz_data.syncQuizContent(_quizzes);
  }

  Future<void> _save() async {
    await _prefs?.setString(
      storageKey,
      jsonEncode({
        'modules': _modules.map((module) => module.toJson()).toList(),
        'quizzes': _quizzes.map((quiz) => quiz.toJson()).toList(),
      }),
    );
  }

  void _load() {
    // Always start from bundled content so switching between tests or
    // resetting local data is deterministic.
    _modules = List<LearningModule>.of(learning.kBundledLearningModules);
    _quizzes = List<Quiz>.of(quiz_data.kBundledQuizzes);
    _customized = false;
    final raw = _prefs?.getString(storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final rawModules = decoded['modules'];
          final rawQuizzes = decoded['quizzes'];
          if (rawModules is List && rawQuizzes is List) {
            final parsedModules = <LearningModule>[];
            for (final item in rawModules) {
              final module = LearningModule.fromJson(item);
              if (module != null) parsedModules.add(module);
            }
            final parsedQuizzes = <Quiz>[];
            for (final item in rawQuizzes) {
              final quiz = Quiz.fromJson(item);
              if (quiz != null) parsedQuizzes.add(quiz);
            }
            if (parsedModules.length ==
                    learning.kBundledLearningModules.length &&
                LearningModuleId.values.every(
                  (id) => parsedModules.any((module) => module.id == id),
                )) {
              _modules = parsedModules;
              _quizzes = parsedQuizzes;
              _customized = true;
            }
          }
        }
      } catch (_) {
        // Corrupt content data falls back to the bundled curriculum.
      }
    }
    _syncActiveContent();
  }
}
