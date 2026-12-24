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

/// A professional completion certificate issued for a passed certification.
class CompletionCertificate {
  const CompletionCertificate({
    required this.verificationCode,
    required this.level,
    required this.holderName,
    required this.score,
    required this.total,
    required this.issuedAt,
  });

  final String verificationCode;
  final CertificationLevel level;
  final String holderName;
  final int score;
  final int total;
  final DateTime issuedAt;

  double get ratio => total == 0 ? 0 : score / total;

  /// Compares [input] with this certificate's code, ignoring case and
  /// separators so learners can type codes without exact formatting.
  bool matchesCode(String input) =>
      normalizeCode(input) == normalizeCode(verificationCode);

  static String normalizeCode(String value) =>
      value.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

  CompletionCertificate copyWith({String? holderName, int? score, int? total}) {
    return CompletionCertificate(
      verificationCode: verificationCode,
      level: level,
      holderName: holderName ?? this.holderName,
      score: score ?? this.score,
      total: total ?? this.total,
      issuedAt: issuedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'verificationCode': verificationCode,
    'level': level.name,
    'holderName': holderName,
    'score': score,
    'total': total,
    'issuedAt': issuedAt.toIso8601String(),
  };

  static CompletionCertificate? fromJson(Map<String, dynamic> json) {
    final code = json['verificationCode'];
    final levelName = json['level'];
    final holderName = json['holderName'];
    final score = json['score'];
    final total = json['total'];
    final issuedAt = json['issuedAt'];
    if (code is! String ||
        code.trim().isEmpty ||
        levelName is! String ||
        holderName is! String ||
        holderName.trim().isEmpty ||
        score is! int ||
        total is! int ||
        total <= 0 ||
        score < 0 ||
        score > total ||
        issuedAt is! String) {
      return null;
    }
    final parsedDate = DateTime.tryParse(issuedAt);
    if (parsedDate == null) return null;

    CertificationLevel? level;
    for (final value in CertificationLevel.values) {
      if (value.name == levelName) level = value;
    }
    if (level == null) return null;

    return CompletionCertificate(
      verificationCode: code,
      level: level,
      holderName: holderName.trim(),
      score: score,
      total: total,
      issuedAt: parsedDate,
    );
  }
}

/// Builds a certificate holder name from an account email, or [fallback] when
/// no account is signed in.
String certificateHolderName(String? email, String fallback) {
  final value = email?.trim() ?? '';
  if (value.isEmpty) return fallback;
  final localPart = value.split('@').first;
  final words = localPart
      .split(RegExp(r'[._\-+\s]+'))
      .where((word) => word.isNotEmpty)
      .map((word) => word[0].toUpperCase() + word.substring(1))
      .toList(growable: false);
  return words.isEmpty ? fallback : words.join(' ');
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
