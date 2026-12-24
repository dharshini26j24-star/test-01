import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:licensia/data/certification_content.dart';
import 'package:licensia/models/certification.dart';
import 'package:licensia/services/assessment_service.dart';

Map<String, int> _answers(CertificationLevel level, {int wrongCount = 0}) {
  final assessment = certificationAssessmentFor(level);
  final result = <String, int>{};
  for (var i = 0; i < assessment.questions.length; i++) {
    final question = assessment.questions[i];
    result[question.id] = i < wrongCount
        ? (question.correctIndex + 1) % question.options.length
        : question.correctIndex;
  }
  return result;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('certification levels unlock in order after passing', () async {
    final prefs = await SharedPreferences.getInstance();
    final service = AssessmentService(prefs);

    expect(service.certifiedCount, 0);
    expect(
      service.isCertificationUnlocked(CertificationLevel.beginner),
      isTrue,
    );
    expect(
      service.isCertificationUnlocked(CertificationLevel.intermediate),
      isFalse,
    );
    expect(
      service.isCertificationUnlocked(CertificationLevel.finalCertification),
      isFalse,
    );

    final failedBeginner = await service.submitCertification(
      CertificationLevel.beginner,
      _answers(CertificationLevel.beginner, wrongCount: 2),
    );
    expect(failedBeginner.score, 3);
    expect(failedBeginner.total, 5);
    expect(failedBeginner.passed, isFalse);
    expect(service.certificationFor(CertificationLevel.beginner)?.score, 3);
    expect(
      service.isCertificationUnlocked(CertificationLevel.intermediate),
      isFalse,
    );

    final passedBeginner = await service.submitCertification(
      CertificationLevel.beginner,
      _answers(CertificationLevel.beginner),
    );
    expect(passedBeginner.score, 5);
    expect(passedBeginner.passed, isTrue);
    expect(service.certifiedCount, 1);
    expect(
      service.isCertificationUnlocked(CertificationLevel.intermediate),
      isTrue,
    );
    expect(
      service.isCertificationUnlocked(CertificationLevel.finalCertification),
      isFalse,
    );

    final passedIntermediate = await service.submitCertification(
      CertificationLevel.intermediate,
      _answers(CertificationLevel.intermediate),
    );
    expect(passedIntermediate.score, 6);
    expect(passedIntermediate.passed, isTrue);
    expect(service.certifiedCount, 2);
    expect(
      service.isCertificationUnlocked(CertificationLevel.finalCertification),
      isTrue,
    );

    final passedFinal = await service.submitCertification(
      CertificationLevel.finalCertification,
      _answers(CertificationLevel.finalCertification),
    );
    expect(passedFinal.score, 10);
    expect(passedFinal.total, 10);
    expect(passedFinal.passed, isTrue);
    expect(service.certifiedCount, 3);
  });

  test(
    'keeps the best certification score and persists across instances',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final service = AssessmentService(prefs);

      await service.submitCertification(
        CertificationLevel.beginner,
        _answers(CertificationLevel.beginner),
      );
      final lowerRetake = await service.submitCertification(
        CertificationLevel.beginner,
        _answers(CertificationLevel.beginner, wrongCount: 3),
      );
      expect(lowerRetake.passed, isFalse);
      expect(service.certificationFor(CertificationLevel.beginner)?.score, 5);
      expect(service.isCertified(CertificationLevel.beginner), isTrue);

      await service.submitCertification(
        CertificationLevel.intermediate,
        _answers(CertificationLevel.intermediate, wrongCount: 2),
      );
      expect(
        service.certificationFor(CertificationLevel.intermediate)?.score,
        4,
      );
      expect(
        service.isCertificationUnlocked(CertificationLevel.finalCertification),
        isFalse,
      );

      final restored = AssessmentService(prefs);
      expect(restored.certifiedCount, 1);
      expect(restored.certificationFor(CertificationLevel.beginner)?.score, 5);
      expect(
        restored.certificationFor(CertificationLevel.intermediate)?.score,
        4,
      );
      expect(
        restored.isCertificationUnlocked(CertificationLevel.intermediate),
        isTrue,
      );
      expect(
        restored.isCertificationUnlocked(CertificationLevel.finalCertification),
        isFalse,
      );
    },
  );

  test('reset and corrupt data clear certification progress', () async {
    SharedPreferences.setMockInitialValues({
      AssessmentService.certificationKey: 'not json',
    });
    final prefs = await SharedPreferences.getInstance();
    final service = AssessmentService(prefs);
    expect(service.certifiedCount, 0);
    expect(
      service.isCertificationUnlocked(CertificationLevel.beginner),
      isTrue,
    );

    await service.submitCertification(
      CertificationLevel.beginner,
      _answers(CertificationLevel.beginner),
    );
    expect(service.certifiedCount, 1);

    await service.reset();
    expect(service.certifiedCount, 0);
    expect(
      service.isCertificationUnlocked(CertificationLevel.intermediate),
      isFalse,
    );
    expect(AssessmentService(prefs).certifiedCount, 0);
  });
}
