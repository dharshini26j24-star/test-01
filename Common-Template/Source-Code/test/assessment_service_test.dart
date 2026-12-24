import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:licensia/models/assessment.dart';
import 'package:licensia/services/assessment_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('scores answers, derives level and recommends only missed topics',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final service = AssessmentService(prefs);

    final result = await service.submit({
      'q1': 1, // correct
      'q2': 0, // wrong (fair use)
      'q3': 2, // correct
      'q4': 1, // wrong (attribution)
      'q5': 1, // correct
    });

    expect(result.score, 3);
    expect(result.total, 5);
    expect(result.level, AssessmentLevel.intermediate);
    expect(
      result.incorrectTopics,
      {AssessmentTopic.fairUse, AssessmentTopic.attribution},
    );
    expect(
      result.recommendedTopics,
      [AssessmentTopic.fairUse, AssessmentTopic.attribution],
    );

    final restored = AssessmentService(prefs).result;
    expect(restored, isNotNull);
    expect(restored!.score, 3);
    expect(restored.incorrectTopics, result.incorrectTopics);
  });

  test('all-correct result is advanced and recommends a full review',
      () async {
    final service = AssessmentService();
    final result = await service.submit({
      'q1': 1,
      'q2': 1,
      'q3': 2,
      'q4': 0,
      'q5': 1,
    });

    expect(result.score, 5);
    expect(result.level, AssessmentLevel.advanced);
    expect(result.incorrectTopics, isEmpty);
    expect(result.recommendedTopics, AssessmentTopic.values);
  });

  test('score bands map to beginner, intermediate and advanced levels', () {
    AssessmentResult resultFor(int score) => AssessmentResult(
          score: score,
          total: 5,
          incorrectTopics: const {},
          completedAt: DateTime(2026),
        );

    for (final score in [0, 1, 2]) {
      expect(resultFor(score).level, AssessmentLevel.beginner, reason: '$score');
    }
    for (final score in [3, 4]) {
      expect(
        resultFor(score).level,
        AssessmentLevel.intermediate,
        reason: '$score',
      );
    }
    expect(resultFor(5).level, AssessmentLevel.advanced);
  });

  test('nextTopics prioritizes unfinished missed topics then the rest', () {
    final result = AssessmentResult(
      score: 3,
      total: 5,
      incorrectTopics: const {
        AssessmentTopic.fairUse,
        AssessmentTopic.attribution,
      },
      completedAt: DateTime(2026),
    );

    expect(result.nextTopics({}), [
      AssessmentTopic.fairUse,
      AssessmentTopic.attribution,
    ]);
    expect(result.nextTopics({AssessmentTopic.fairUse}), [
      AssessmentTopic.attribution,
    ]);
    expect(
      result.nextTopics({
        AssessmentTopic.fairUse,
        AssessmentTopic.attribution,
      }),
      [
        AssessmentTopic.copyrightBasics,
        AssessmentTopic.creativeCommons,
        AssessmentTopic.publicDomain,
      ],
    );
    expect(result.nextTopics(AssessmentTopic.values.toSet()), isEmpty);
  });

  test('keeps quiz history, best score and restores it across instances',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final service = AssessmentService(prefs);

    await service.submit({'q1': 0, 'q2': 0, 'q3': 0, 'q4': 1, 'q5': 0});
    await service.submit({'q1': 1, 'q2': 0, 'q3': 2, 'q4': 1, 'q5': 1});
    await service.submit({'q1': 1, 'q2': 1, 'q3': 2, 'q4': 0, 'q5': 1});

    expect(service.attemptCount, 3);
    expect(service.history.map((attempt) => attempt.score), [0, 3, 5]);
    expect(service.bestScore, 5);

    final restored = AssessmentService(prefs);
    expect(restored.attemptCount, 3);
    expect(restored.history.map((attempt) => attempt.score), [0, 3, 5]);
    expect(restored.result?.score, 5);
    expect(restored.bestScore, 5);
  });

  test('seeds history from a result saved before history existed', () async {
    SharedPreferences.setMockInitialValues({
      AssessmentService.storageKey: jsonEncode({
        'score': 4,
        'total': 5,
        'incorrectTopics': ['publicDomain'],
        'completedAt': DateTime(2026, 12, 24).toIso8601String(),
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    final service = AssessmentService(prefs);

    expect(service.result?.score, 4);
    expect(service.attemptCount, 1);
    expect(service.bestScore, 4);
    expect(service.history.single.incorrectTopics, {
      AssessmentTopic.publicDomain,
    });
  });

  test('reset clears the stored result and quiz history', () async {
    final prefs = await SharedPreferences.getInstance();
    final service = AssessmentService(prefs);
    await service.submit({'q1': 1});
    expect(AssessmentService(prefs).hasResult, isTrue);
    expect(AssessmentService(prefs).attemptCount, 1);

    await service.reset();
    expect(service.hasResult, isFalse);
    expect(service.attemptCount, 0);

    final restored = AssessmentService(prefs);
    expect(restored.hasResult, isFalse);
    expect(restored.attemptCount, 0);
  });
}
