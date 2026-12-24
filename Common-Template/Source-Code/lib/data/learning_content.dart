import '../models/assessment.dart';
import '../models/learning.dart';
import 'learning_modules_part_one.dart';
import 'learning_modules_part_two.dart';

/// Bundled modules in curriculum order: 6 modules with 11 lessons.
const List<LearningModule> kBundledLearningModules = [
  ...kLearningModulesPartOne,
  ...kLearningModulesPartTwo,
];

/// Active modules shown to learners. The admin panel can edit lessons and
/// [ContentService] keeps this list in sync with locally saved overrides.
final List<LearningModule> kLearningModules = List<LearningModule>.of(
  kBundledLearningModules,
);

/// All lessons in curriculum order, rebuilt whenever content changes.
final List<Lesson> kAllLessons = <Lesson>[
  for (final module in kLearningModules) ...module.lessons,
];

/// Replaces the active modules and rebuilds the flattened lesson list.
void syncLearningContent(List<LearningModule> modules) {
  kLearningModules
    ..clear()
    ..addAll(modules);
  kAllLessons
    ..clear()
    ..addAll([for (final module in kLearningModules) ...module.lessons]);
}

/// Restores the bundled learning content.
void resetLearningContent() => syncLearningContent(kBundledLearningModules);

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
