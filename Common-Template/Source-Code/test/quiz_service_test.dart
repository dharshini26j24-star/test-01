import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:licensia/data/quiz_content.dart';
import 'package:licensia/models/learning.dart';
import 'package:licensia/models/quiz.dart';
import 'package:licensia/services/assessment_service.dart';

List<int?> _answers(Quiz quiz, {Set<int> wrongIndexes = const {}}) {
  return [
    for (var i = 0; i < quiz.questions.length; i++)
      if (wrongIndexes.contains(i))
        (quiz.questions[i].correctIndex + 1) % quiz.questions[i].options.length
      else
        quiz.questions[i].correctIndex,
  ];
}

Quiz _quizFor(LearningModuleId moduleId) =>
    kQuizzes.firstWhere((quiz) => quiz.moduleId == moduleId);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'automatically scores practice quizzes and keeps latest and best',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final service = AssessmentService(prefs);
      final quiz = _quizFor(LearningModuleId.copyrightBasics);

      expect(service.hasQuizAttempt(quiz.id), isFalse);
      expect(service.latestQuizAttempt(quiz.id), isNull);
      expect(service.bestQuizScore(quiz.id), 0);
      expect(service.weakTopics, isEmpty);

      final attempt = await service.submitQuiz(
        quiz,
        _answers(quiz, wrongIndexes: {1}),
      );
      expect(attempt.quizId, quiz.id);
      expect(attempt.moduleId, LearningModuleId.copyrightBasics);
      expect(attempt.score, 3);
      expect(attempt.total, 4);
      expect(attempt.ratio, 0.75);
      expect(attempt.isPerfect, isFalse);
      expect(attempt.incorrectQuestionIds, [quiz.questions[1].id]);
      expect(service.hasQuizAttempt(quiz.id), isTrue);
      expect(service.latestQuizAttempt(quiz.id)?.score, 3);
      expect(service.bestQuizScore(quiz.id), 3);
      expect(
        service.weakTopics.single.moduleId,
        LearningModuleId.copyrightBasics,
      );

      final perfect = await service.submitQuiz(quiz, _answers(quiz));
      expect(perfect.score, 4);
      expect(perfect.isPerfect, isTrue);
      expect(perfect.incorrectQuestionIds, isEmpty);
      expect(service.latestQuizAttempt(quiz.id)?.score, 4);
      expect(service.bestQuizScore(quiz.id), 4);
      expect(service.weakTopics, isEmpty);

      // A later lower retake updates the latest weak-topic signal but not best.
      final lower = await service.submitQuiz(
        quiz,
        _answers(quiz, wrongIndexes: {0, 2}),
      );
      expect(lower.score, 2);
      expect(service.latestQuizAttempt(quiz.id)?.score, 2);
      expect(service.bestQuizScore(quiz.id), 4);
      expect(service.weakTopics.single.score, 2);
    },
  );

  test(
    'weak topics are ordered by accuracy and clear after perfect retakes',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final service = AssessmentService(prefs);
      final copyright = _quizFor(LearningModuleId.copyrightBasics);
      final fairUse = _quizFor(LearningModuleId.fairUse);

      await service.submitQuiz(
        copyright,
        _answers(copyright, wrongIndexes: {0, 1}),
      );
      await service.submitQuiz(
        fairUse,
        _answers(fairUse, wrongIndexes: {0, 1, 2}),
      );

      var weak = service.weakTopics;
      expect(weak.map((attempt) => attempt.moduleId).toList(), [
        LearningModuleId.fairUse,
        LearningModuleId.copyrightBasics,
      ]);
      expect(weak.map((attempt) => attempt.score).toList(), [1, 2]);

      // Restoring persisted data keeps the same weak-topic ordering.
      final restored = AssessmentService(prefs);
      expect(restored.quizHistory, hasLength(2));
      expect(restored.weakTopics.map((attempt) => attempt.moduleId).toList(), [
        LearningModuleId.fairUse,
        LearningModuleId.copyrightBasics,
      ]);

      await restored.submitQuiz(fairUse, _answers(fairUse));
      weak = restored.weakTopics;
      expect(weak.map((attempt) => attempt.moduleId).toList(), [
        LearningModuleId.copyrightBasics,
      ]);
      expect(restored.bestQuizScore(fairUse.id), 4);

      await restored.submitQuiz(copyright, _answers(copyright));
      expect(restored.weakTopics, isEmpty);
    },
  );

  test('reset and corrupt quiz history are handled safely', () async {
    SharedPreferences.setMockInitialValues({
      AssessmentService.quizHistoryKey: 'not json',
    });
    final prefs = await SharedPreferences.getInstance();
    final service = AssessmentService(prefs);
    expect(service.quizHistory, isEmpty);
    expect(service.weakTopics, isEmpty);

    final quiz = _quizFor(LearningModuleId.publicDomain);
    await service.submitQuiz(quiz, _answers(quiz, wrongIndexes: {0}));
    expect(service.weakTopics, hasLength(1));

    await service.reset();
    expect(service.quizHistory, isEmpty);
    expect(service.weakTopics, isEmpty);
    expect(AssessmentService(prefs).quizHistory, isEmpty);
  });

  test('quiz attempt JSON ignores malformed entries', () {
    expect(QuizAttempt.fromJson(const {}), isNull);
    expect(
      QuizAttempt.fromJson({
        'quizId': 'copyright-basics',
        'moduleId': 'unknown',
        'score': 4,
        'total': 4,
        'incorrectQuestionIds': <String>[],
        'completedAt': DateTime(2026, 12, 24).toIso8601String(),
      }),
      isNull,
    );
    expect(
      QuizAttempt.fromJson({
        'quizId': 'copyright-basics',
        'moduleId': 'copyrightBasics',
        'score': 5,
        'total': 4,
        'incorrectQuestionIds': <String>[],
        'completedAt': DateTime(2026, 12, 24).toIso8601String(),
      }),
      isNull,
    );
  });
}
