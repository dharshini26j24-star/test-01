/// Topics covered by the initial legal awareness assessment.
enum AssessmentTopic {
  copyrightBasics,
  fairUse,
  creativeCommons,
  attribution,
  publicDomain,
}

/// Overall awareness level derived from the assessment score.
enum AssessmentLevel { beginner, intermediate, advanced }

class AssessmentQuestion {
  const AssessmentQuestion({
    required this.id,
    required this.topic,
    required this.correctIndex,
  });

  final String id;
  final AssessmentTopic topic;
  final int correctIndex;
}

const List<AssessmentQuestion> kAssessmentQuestions = [
  AssessmentQuestion(
    id: 'q1',
    topic: AssessmentTopic.copyrightBasics,
    correctIndex: 1,
  ),
  AssessmentQuestion(
    id: 'q2',
    topic: AssessmentTopic.fairUse,
    correctIndex: 1,
  ),
  AssessmentQuestion(
    id: 'q3',
    topic: AssessmentTopic.creativeCommons,
    correctIndex: 2,
  ),
  AssessmentQuestion(
    id: 'q4',
    topic: AssessmentTopic.attribution,
    correctIndex: 0,
  ),
  AssessmentQuestion(
    id: 'q5',
    topic: AssessmentTopic.publicDomain,
    correctIndex: 1,
  ),
];

class AssessmentResult {
  const AssessmentResult({
    required this.score,
    required this.total,
    required this.incorrectTopics,
    required this.completedAt,
  });

  final int score;
  final int total;
  final Set<AssessmentTopic> incorrectTopics;
  final DateTime completedAt;

  double get ratio => total == 0 ? 0 : score / total;

  /// Minimum score ratio for the intermediate level (3 of 5 correct).
  static const double intermediateThreshold = 0.6;

  /// Minimum score ratio for the advanced level (all questions correct).
  static const double advancedThreshold = 1.0;

  /// Classifies the user from their score:
  /// 0–2 correct = beginner, 3–4 = intermediate, 5 = advanced.
  AssessmentLevel get level {
    if (ratio >= advancedThreshold) return AssessmentLevel.advanced;
    if (ratio >= intermediateThreshold) return AssessmentLevel.intermediate;
    return AssessmentLevel.beginner;
  }

  /// Topics to recommend next: missed topics first, otherwise a full review.
  List<AssessmentTopic> get recommendedTopics {
    if (incorrectTopics.isEmpty) return AssessmentTopic.values;
    return AssessmentTopic.values
        .where((topic) => incorrectTopics.contains(topic))
        .toList();
  }

  /// Unfinished missed topics first, then any other topics not yet reviewed.
  List<AssessmentTopic> nextTopics(Set<AssessmentTopic> completedTopics) {
    final fromRecommendations = recommendedTopics
        .where((topic) => !completedTopics.contains(topic))
        .toList();
    if (fromRecommendations.isNotEmpty) return fromRecommendations;
    return AssessmentTopic.values
        .where((topic) => !completedTopics.contains(topic))
        .toList();
  }

  Map<String, dynamic> toJson() => {
        'score': score,
        'total': total,
        'incorrectTopics':
            incorrectTopics.map((topic) => topic.name).toList(growable: false),
        'completedAt': completedAt.toIso8601String(),
      };

  static AssessmentResult? fromJson(Map<String, dynamic> json) {
    final score = json['score'];
    final total = json['total'];
    final topics = json['incorrectTopics'];
    final completedAt = json['completedAt'];
    if (score is! int ||
        total is! int ||
        topics is! List ||
        completedAt is! String) {
      return null;
    }
    final parsedDate = DateTime.tryParse(completedAt);
    if (parsedDate == null) return null;

    final incorrect = <AssessmentTopic>{};
    for (final name in topics) {
      for (final topic in AssessmentTopic.values) {
        if (topic.name == name) incorrect.add(topic);
      }
    }

    return AssessmentResult(
      score: score,
      total: total,
      incorrectTopics: incorrect,
      completedAt: parsedDate,
    );
  }
}
