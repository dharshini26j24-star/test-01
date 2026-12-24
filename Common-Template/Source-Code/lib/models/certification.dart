import 'learning.dart';

/// The three levels of the certification path, in unlock order.
enum CertificationLevel { beginner, intermediate, finalCertification }

/// One multiple-choice question in a certification assessment.
class CertificationQuestion {
  const CertificationQuestion({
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

/// A certification assessment with its pass mark and question bank.
class CertificationAssessment {
  const CertificationAssessment({
    required this.level,
    required this.title,
    required this.tagline,
    required this.description,
    required this.passScore,
    required this.questions,
  });

  final CertificationLevel level;
  final LocalizedText title;
  final LocalizedText tagline;
  final LocalizedText description;
  final int passScore;
  final List<CertificationQuestion> questions;

  int get total => questions.length;

  bool isPassed(int score) => score >= passScore;
}

/// A stored best attempt for one certification level.
class CertificationAttempt {
  const CertificationAttempt({
    required this.level,
    required this.score,
    required this.total,
    required this.passed,
    required this.completedAt,
  });

  final CertificationLevel level;
  final int score;
  final int total;
  final bool passed;
  final DateTime completedAt;

  double get ratio => total == 0 ? 0 : score / total;

  Map<String, dynamic> toJson() => {
    'level': level.name,
    'score': score,
    'total': total,
    'passed': passed,
    'completedAt': completedAt.toIso8601String(),
  };

  static CertificationAttempt? fromJson(Map<String, dynamic> json) {
    final levelName = json['level'];
    final score = json['score'];
    final total = json['total'];
    final passed = json['passed'];
    final completedAt = json['completedAt'];
    if (levelName is! String ||
        score is! int ||
        total is! int ||
        passed is! bool ||
        completedAt is! String) {
      return null;
    }
    final parsedDate = DateTime.tryParse(completedAt);
    if (parsedDate == null) return null;

    CertificationLevel? level;
    for (final value in CertificationLevel.values) {
      if (value.name == levelName) level = value;
    }
    if (level == null) return null;

    return CertificationAttempt(
      level: level,
      score: score,
      total: total,
      passed: passed,
      completedAt: parsedDate,
    );
  }
}
