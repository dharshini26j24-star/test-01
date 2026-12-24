import 'package:flutter_test/flutter_test.dart';

import 'package:licensia/data/certification_content.dart';
import 'package:licensia/models/certification.dart';
import 'package:licensia/models/learning.dart';

void main() {
  test('certification path has three ordered bilingual assessments', () {
    expect(kCertificationAssessments, hasLength(3));
    expect(
      kCertificationAssessments.map((assessment) => assessment.level).toList(),
      [
        CertificationLevel.beginner,
        CertificationLevel.intermediate,
        CertificationLevel.finalCertification,
      ],
    );
    expect(
      kCertificationAssessments.map((assessment) => assessment.total).toList(),
      [5, 6, 10],
    );
    expect(
      kCertificationAssessments
          .map((assessment) => assessment.passScore)
          .toList(),
      [4, 5, 8],
    );

    final tamil = RegExp(r'[\u0B80-\u0BFF]');
    final questionIds = <String>{};

    void expectBilingual(
      LocalizedText text,
      String label, {
      bool tamilScript = true,
    }) {
      expect(text.en.trim(), isNotEmpty, reason: label);
      expect(text.ta.trim(), isNotEmpty, reason: label);
      if (tamilScript) {
        expect(tamil.hasMatch(text.ta), isTrue, reason: label);
      }
      expect(text.resolve('en'), text.en);
      expect(text.resolve('ta'), text.ta);
    }

    for (final assessment in kCertificationAssessments) {
      final label = assessment.level.name;
      expectBilingual(assessment.title, label);
      expectBilingual(assessment.tagline, label);
      expectBilingual(assessment.description, label);
      expect(assessment.passScore, greaterThan(0));
      expect(assessment.passScore, lessThanOrEqualTo(assessment.total));
      expect(assessment.isPassed(assessment.passScore), isTrue);
      expect(assessment.isPassed(assessment.passScore - 1), isFalse);
      expect(certificationAssessmentFor(assessment.level), same(assessment));

      for (final question in assessment.questions) {
        expect(questionIds.add(question.id), isTrue, reason: question.id);
        expect(
          question.id,
          startsWith(
            label == 'beginner'
                ? 'beg-'
                : label == 'intermediate'
                ? 'int-'
                : 'fin-',
          ),
        );
        expectBilingual(question.prompt, question.id);
        expectBilingual(question.explanation, question.id);
        expect(question.options, hasLength(4), reason: question.id);
        expect(
          question.correctIndex,
          inInclusiveRange(0, question.options.length - 1),
          reason: question.id,
        );
        for (var i = 0; i < question.options.length; i++) {
          expectBilingual(
            question.options[i],
            '${question.id} option $i',
            tamilScript: question.options[i].ta != question.options[i].en,
          );
        }
        expect(
          question.options.map((option) => option.en).toSet(),
          hasLength(4),
          reason: '${question.id} options should be distinct',
        );
      }
    }
  });
}
