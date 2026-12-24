import '../models/assessment.dart';
import '../models/learning.dart';
import 'learning_modules_part_one.dart';
import 'learning_modules_part_two.dart';

/// All six modules in curriculum order: 6 modules with 11 lessons.
const List<LearningModule> kLearningModules = [
  ...kLearningModulesPartOne,
  ...kLearningModulesPartTwo,
];

/// All eleven lessons in curriculum order.
final List<Lesson> kAllLessons = [
  for (final module in kLearningModules) ...module.lessons,
];

Lesson? findLessonById(String id) {
  for (final lesson in kAllLessons) {
    if (lesson.id == id) return lesson;
  }
  return null;
}

LearningModule moduleForId(LearningModuleId id) =>
    kLearningModules.firstWhere((module) => module.id == id);

LearningModule moduleForTopic(AssessmentTopic topic) =>
    kLearningModules.firstWhere((module) => module.topic == topic);

LearningModule? moduleForLesson(String lessonId) {
  for (final module in kLearningModules) {
    for (final lesson in module.lessons) {
      if (lesson.id == lessonId) return module;
    }
  }
  return null;
}
