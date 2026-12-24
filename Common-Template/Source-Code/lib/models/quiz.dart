import 'learning.dart';

/// One multiple-choice question in a practice quiz.
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final LocalizedText prompt;
  final List<LocalizedText> options;
  final int correctIndex;
  final LocalizedText explanation;
}

/// A short practice quiz linked to one learning module.
class Quiz {
  const Quiz({
    required this.id,
    required this.moduleId,
    required this.title,
    required this.description,
    required this.questions,
  });

  final String id;
  final LearningModuleId moduleId;
  final LocalizedText title;
  final LocalizedText description;
  final List<QuizQuestion> questions;
}
