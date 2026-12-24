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
    expect(result.level, AssessmentLevel.developing);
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

  test('all-correct result is confident and recommends a full review',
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
    expect(result.level, AssessmentLevel.confident);
    expect(result.incorrectTopics, isEmpty);
    expect(result.recommendedTopics, AssessmentTopic.values);
  });

  test('reset clears the stored result', () async {
    final prefs = await SharedPreferences.getInstance();
    final service = AssessmentService(prefs);
    await service.submit({'q1': 1});
    expect(AssessmentService(prefs).hasResult, isTrue);

    await service.reset();
    expect(service.hasResult, isFalse);
    expect(AssessmentService(prefs).hasResult, isFalse);
  });
}
