import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:licensia/data/learning_content.dart';
import 'package:licensia/models/assessment.dart';
import 'package:licensia/services/progress_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'tracks completed topics and persists progress across instances',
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
    },
  );

  test(
    'computes current and longest streaks across consecutive days',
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
    },
  );

  test(
    'lesson completion persists and completes its topic at module end',
    () async {
      final now = DateTime(2026, 12, 24, 9);
      final prefs = await SharedPreferences.getInstance();
      final service = ProgressService(prefs, () => now);
      final module = moduleForTopic(AssessmentTopic.publicDomain);

      expect(service.totalLessons, kAllLessons.length);
      expect(service.totalLessons, 11);
      expect(service.completedLessonCount, 0);
      expect(service.isModuleComplete(module), isFalse);

      final first = module.lessons.first;
      final second = module.lessons.last;
      await service.setLessonCompleted(first.id, true);

      expect(service.isLessonCompleted(first.id), isTrue);
      expect(service.completedLessonCount, 1);
      expect(service.completedLessonsFor(module), 1);
      expect(service.isModuleComplete(module), isFalse);
      expect(service.isTopicCompleted(AssessmentTopic.publicDomain), isFalse);
      expect(service.activeToday, isTrue);
      expect(service.currentStreak, 1);

      await service.setLessonCompleted(second.id, true);

      expect(service.completedLessonsFor(module), 2);
      expect(service.isModuleComplete(module), isTrue);
      expect(service.isTopicCompleted(AssessmentTopic.publicDomain), isTrue);
      expect(service.completedCount, 1);

      final restored = ProgressService(prefs, () => now);
      expect(restored.completedLessonCount, 2);
      expect(restored.isLessonCompleted(first.id), isTrue);
      expect(restored.isLessonCompleted(second.id), isTrue);
      expect(restored.isModuleComplete(module), isTrue);
      expect(restored.isTopicCompleted(AssessmentTopic.publicDomain), isTrue);

      // Undoing a lesson removes lesson progress. The topic stays reviewed and
      // can still be toggled separately from the module card.
      await restored.setLessonCompleted(second.id, false);
      expect(restored.isModuleComplete(module), isFalse);
      expect(restored.completedLessonCount, 1);
      expect(restored.isTopicCompleted(AssessmentTopic.publicDomain), isTrue);
    },
  );

  test(
    'ignores corrupt lesson data and reset clears completed lessons',
    () async {
      SharedPreferences.setMockInitialValues({
        ProgressService.storageKey: jsonEncode({
          'completedTopics': ['fairUse'],
          'completedLessons': ['not-a-lesson', 'cc-license-building-blocks'],
          'activeDates': ['2026-12-24', 'not-a-date'],
        }),
      });
      final now = DateTime(2026, 12, 24, 9);
      final prefs = await SharedPreferences.getInstance();
      final service = ProgressService(prefs, () => now);

      expect(service.completedLessons, {'cc-license-building-blocks'});
      expect(service.completedLessonCount, 1);
      expect(service.isTopicCompleted(AssessmentTopic.fairUse), isTrue);

      await service.setLessonCompleted('missing-lesson', true);
      expect(service.completedLessonCount, 1);

      await service.reset();
      expect(service.completedLessonCount, 0);
      expect(ProgressService(prefs, () => now).completedLessonCount, 0);
    },
  );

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
