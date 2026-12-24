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

  Map<String, dynamic> toJson() => {
    'id': id,
    'prompt': prompt.toJson(),
    'options': options.map((option) => option.toJson()).toList(),
    'correctIndex': correctIndex,
    'explanation': explanation.toJson(),
  };

  static QuizQuestion? fromJson(Object? value) {
    if (value is! Map) return null;
    final id = value['id'];
    final prompt = LocalizedText.fromJson(value['prompt']);
    final rawOptions = value['options'];
    final correctIndex = value['correctIndex'];
    final explanation = LocalizedText.fromJson(value['explanation']);
    if (id is! String || id.trim().isEmpty) return null;
    if (prompt == null || explanation == null) return null;
    if (rawOptions is! List) return null;
    final options = <LocalizedText>[];
    for (final item in rawOptions) {
      final option = LocalizedText.fromJson(item);
      if (option != null) options.add(option);
    }
    if (options.length < 2) return null;
    if (correctIndex is! int ||
        correctIndex < 0 ||
        correctIndex >= options.length) {
      return null;
    }
    return QuizQuestion(
      id: id.trim(),
      prompt: prompt,
      options: List<LocalizedText>.unmodifiable(options),
      correctIndex: correctIndex,
      explanation: explanation,
    );
  }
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

  Quiz copyWith({List<QuizQuestion>? questions}) => Quiz(
    id: id,
    moduleId: moduleId,
    title: title,
    description: description,
    questions: questions ?? this.questions,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'moduleId': moduleId.name,
    'title': title.toJson(),
    'description': description.toJson(),
    'questions': questions.map((question) => question.toJson()).toList(),
  };

  static Quiz? fromJson(Object? value) {
    if (value is! Map) return null;
    final id = value['id'];
    final moduleName = value['moduleId'];
    final title = LocalizedText.fromJson(value['title']);
    final description = LocalizedText.fromJson(value['description']);
    final rawQuestions = value['questions'];
    if (id is! String || id.trim().isEmpty) return null;
    if (title == null || description == null || rawQuestions is! List) {
      return null;
    }
    LearningModuleId? moduleId;
    for (final candidate in LearningModuleId.values) {
      if (candidate.name == moduleName) moduleId = candidate;
    }
    if (moduleId == null) return null;
    final questions = <QuizQuestion>[];
    final seenIds = <String>{};
    for (final item in rawQuestions) {
      final question = QuizQuestion.fromJson(item);
      if (question != null && seenIds.add(question.id)) questions.add(question);
    }
    return Quiz(
      id: id.trim(),
      moduleId: moduleId,
      title: title,
      description: description,
      questions: List<QuizQuestion>.unmodifiable(questions),
    );
  }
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
