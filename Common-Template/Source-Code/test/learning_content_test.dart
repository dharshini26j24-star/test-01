import 'package:flutter_test/flutter_test.dart';

import 'package:licensia/data/learning_content.dart';
import 'package:licensia/models/assessment.dart';
import 'package:licensia/models/learning.dart';

void main() {
  test('curriculum has six modules and eleven complete lessons', () {
    expect(kLearningModules, hasLength(6));
    expect(kAllLessons, hasLength(11));

    const expectedCounts = <LearningModuleId, int>{
      LearningModuleId.copyrightBasics: 2,
      LearningModuleId.fairUse: 2,
      LearningModuleId.creativeCommons: 2,
      LearningModuleId.attribution: 2,
      LearningModuleId.publicDomain: 2,
      LearningModuleId.sharingYourWork: 1,
    };

    final lessonIds = <String>{};
    for (final module in kLearningModules) {
      expect(module.lessons, hasLength(expectedCounts[module.id]));
      expect(module.title.en.trim(), isNotEmpty);
      expect(module.title.ta.trim(), isNotEmpty);
      expect(module.description.en.trim(), isNotEmpty);
      expect(module.description.ta.trim(), isNotEmpty);

      for (final lesson in module.lessons) {
        expect(lessonIds.add(lesson.id), isTrue, reason: lesson.id);
        expect(lesson.title.en.trim(), isNotEmpty);
        expect(lesson.title.ta.trim(), isNotEmpty);
        expect(lesson.summary.en.trim(), isNotEmpty);
        expect(lesson.summary.ta.trim(), isNotEmpty);
        expect(lesson.minutes, greaterThan(0));
        expect(lesson.sections.length, greaterThanOrEqualTo(3));

        for (final section in lesson.sections) {
          expect(section.heading.en.trim(), isNotEmpty);
          expect(section.heading.ta.trim(), isNotEmpty);
          expect(section.paragraphs.length, greaterThanOrEqualTo(2));
          for (final paragraph in section.paragraphs) {
            expect(paragraph.en.trim().length, greaterThan(80));
            expect(paragraph.ta.trim().length, greaterThan(80));
          }
        }

        expect(lesson.example, isNotNull);
        expect(lesson.example!.en.trim().length, greaterThan(80));
        expect(lesson.example!.ta.trim().length, greaterThan(80));
        expect(lesson.takeaways, hasLength(3));
        for (final takeaway in lesson.takeaways) {
          expect(takeaway.en.trim(), isNotEmpty);
          expect(takeaway.ta.trim(), isNotEmpty);
        }

        final moduleForLessonResult = moduleForLesson(lesson.id);
        expect(moduleForLessonResult?.id, module.id);
        expect(findLessonById(lesson.id)?.title.en, lesson.title.en);
      }
    }

    expect(lessonIds, hasLength(11));

    // The first five modules cover every assessment topic exactly once.
    final coveredTopics = kLearningModules
        .map((module) => module.topic)
        .whereType<AssessmentTopic>()
        .toList();
    expect(coveredTopics, AssessmentTopic.values);
    expect(moduleForId(LearningModuleId.sharingYourWork).topic, isNull);
    expect(
      moduleForTopic(AssessmentTopic.fairUse).id,
      LearningModuleId.fairUse,
    );
    expect(findLessonById('missing-lesson'), isNull);
    expect(moduleForLesson('missing-lesson'), isNull);
  });

  test('lesson ids and text are valid for both languages', () {
    for (final lesson in kAllLessons) {
      expect(lesson.summary.resolve('en'), lesson.summary.en);
      expect(lesson.summary.resolve('ta'), lesson.summary.ta);
      expect(lesson.title.resolve('en'), isNot(lesson.title.resolve('ta')));
      // Tamil strings should contain Tamil script, not accidental Latin-only
      // placeholder text.
      expect(
        RegExp(r'[\u0B80-\u0BFF]').hasMatch(lesson.title.ta),
        isTrue,
        reason: lesson.id,
      );
    }
  });
}
