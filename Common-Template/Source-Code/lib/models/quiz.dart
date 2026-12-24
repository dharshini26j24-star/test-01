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

/// One automatically scored practice quiz attempt.
class QuizAttempt {
  const QuizAttempt({
    required this.quizId,
    required this.moduleId,
    required this.score,
    required this.total,
    required this.incorrectQuestionIds,
    required this.completedAt,
  });

  final String quizId;
  final LearningModuleId moduleId;
  final int score;
  final int total;
  final List<String> incorrectQuestionIds;
  final DateTime completedAt;

  double get ratio => total == 0 ? 0 : score / total;

  bool get isPerfect => total > 0 && score == total;

  Map<String, dynamic> toJson() => {
    'quizId': quizId,
    'moduleId': moduleId.name,
    'score': score,
    'total': total,
    'incorrectQuestionIds': incorrectQuestionIds,
    'completedAt': completedAt.toIso8601String(),
  };

  static QuizAttempt? fromJson(Map<String, dynamic> json) {
    final quizId = json['quizId'];
    final moduleName = json['moduleId'];
    final score = json['score'];
    final total = json['total'];
    final incorrectIds = json['incorrectQuestionIds'];
    final completedAt = json['completedAt'];
    if (quizId is! String ||
        quizId.isEmpty ||
        moduleName is! String ||
        score is! int ||
        total is! int ||
        total <= 0 ||
        score < 0 ||
        score > total ||
        incorrectIds is! List ||
        completedAt is! String) {
      return null;
    }
    final parsedDate = DateTime.tryParse(completedAt);
    if (parsedDate == null) return null;

    LearningModuleId? moduleId;
    for (final value in LearningModuleId.values) {
      if (value.name == moduleName) moduleId = value;
    }
    if (moduleId == null) return null;

    final incorrect = <String>[];
    for (final id in incorrectIds) {
      if (id is String) incorrect.add(id);
    }

    return QuizAttempt(
      quizId: quizId,
      moduleId: moduleId,
      score: score,
      total: total,
      incorrectQuestionIds: List<String>.unmodifiable(incorrect),
      completedAt: parsedDate,
    );
  }
}
