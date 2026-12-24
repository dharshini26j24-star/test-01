import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:licensia/models/assessment.dart';
import 'package:licensia/services/progress_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('tracks completed topics and persists progress across instances',
      () async {
    final now = DateTime(2026, 12, 24, 9);
    final prefs = await SharedPreferences.getInstance();
    final service = ProgressService(prefs, () => now);

    expect(service.completedCount, 0);
    expect(service.totalTopics, AssessmentTopic.values.length);
    expect(service.activeToday, isFalse);
    expect(service.currentStreak, 0);

    await service.setTopicCompleted(AssessmentTopic.fairUse, true);

    expect(service.isTopicCompleted(AssessmentTopic.fairUse), isTrue);
    expect(service.completedCount, 1);
    expect(service.activeToday, isTrue);
    expect(service.currentStreak, 1);
    expect(service.longestStreak, 1);

    final restored = ProgressService(prefs, () => now);
    expect(restored.completedTopics, {AssessmentTopic.fairUse});
    expect(restored.completedCount, 1);
    expect(restored.activeToday, isTrue);
    expect(restored.currentStreak, 1);

    await restored.setTopicCompleted(AssessmentTopic.fairUse, false);
    expect(restored.completedCount, 0);
    expect(restored.activeToday, isTrue);
    expect(ProgressService(prefs, () => now).completedCount, 0);
  });

  test('computes current and longest streaks across consecutive days',
      () async {
    var now = DateTime(2026, 12, 20, 10);
    final prefs = await SharedPreferences.getInstance();
    final service = ProgressService(prefs, () => now);

    expect(service.currentStreak, 0);
    expect(service.longestStreak, 0);

    await service.recordActivity();
    expect(service.currentStreak, 1);
    expect(service.activeToday, isTrue);

    now = DateTime(2026, 12, 21, 18);
    await service.recordActivity();
    now = DateTime(2026, 12, 22, 8);
    await service.recordActivity();

    expect(service.currentStreak, 3);
    expect(service.longestStreak, 3);
    expect(service.activeToday, isTrue);

    // Yesterday's streak still counts until a full day is missed.
    now = DateTime(2026, 12, 23, 12);
    expect(service.activeToday, isFalse);
    expect(service.currentStreak, 3);

    // Skipping December 23 resets the current streak but keeps the record.
    now = DateTime(2026, 12, 24, 12);
    expect(service.currentStreak, 0);
    expect(service.longestStreak, 3);

    await service.recordActivity();
    expect(service.activeToday, isTrue);
    expect(service.currentStreak, 1);
    expect(service.longestStreak, 3);
  });

  test('reset clears completed topics, activity and stored data', () async {
    final now = DateTime(2026, 12, 24, 9);
    final prefs = await SharedPreferences.getInstance();
    final service = ProgressService(prefs, () => now);

    await service.setTopicCompleted(AssessmentTopic.attribution, true);
    await service.recordActivity();
    expect(service.completedCount, 1);
    expect(service.currentStreak, 1);

    await service.reset();

    expect(service.completedCount, 0);
    expect(service.currentStreak, 0);
    expect(service.activeToday, isFalse);

    final restored = ProgressService(prefs, () => now);
    expect(restored.completedCount, 0);
    expect(restored.currentStreak, 0);
  });
}
