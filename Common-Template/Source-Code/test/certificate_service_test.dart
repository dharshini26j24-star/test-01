import 'dart:convert';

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

  test(
    'passing a certification issues a unique professional certificate',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final service = AssessmentService(prefs);

      final failed = await service.submitCertification(
        CertificationLevel.beginner,
        _answers(CertificationLevel.beginner, wrongCount: 2),
      );
      expect(failed.passed, isFalse);
      expect(service.certificates, isEmpty);
      expect(service.certificateFor(CertificationLevel.beginner), isNull);

      await service.submitCertification(
        CertificationLevel.beginner,
        _answers(CertificationLevel.beginner),
        holderName: '  Asha Rao  ',
      );
      final beginner = service.certificateFor(CertificationLevel.beginner)!;
      expect(beginner.level, CertificationLevel.beginner);
      expect(beginner.holderName, 'Asha Rao');
      expect(beginner.score, 5);
      expect(beginner.total, 5);
      expect(beginner.ratio, 1);
      expect(beginner.issuedAt, isA<DateTime>());
      expect(
        RegExp(r'^LIC(-[A-HJ-NP-Z2-9]{4}){3}$')
            .hasMatch(beginner.verificationCode),
        isTrue,
        reason: 'Unexpected code: ${beginner.verificationCode}',
      );

      await service.submitCertification(
        CertificationLevel.intermediate,
        _answers(CertificationLevel.intermediate),
        holderName: 'Asha Rao',
      );
      await service.submitCertification(
        CertificationLevel.finalCertification,
        _answers(CertificationLevel.finalCertification),
        holderName: 'Asha Rao',
      );

      final certificates = service.certificates;
      expect(certificates, hasLength(3));
      final codes = certificates
          .map((certificate) => certificate.verificationCode)
          .toSet();
      expect(codes, hasLength(3));
      expect(service.certificateForCode(beginner.verificationCode), beginner);

      // Verification ignores case, spaces and separators.
      final messyCode = beginner.verificationCode.toLowerCase().replaceAll(
        '-',
        ' ',
      );
      expect(service.certificateForCode(messyCode), beginner);
      expect(service.certificateForCode('  '), isNull);
      expect(service.certificateForCode('LIC-AAAA-BBBB-CCCC'), isNull);
    },
  );

  test('certificate codes stay stable across retakes and persistence', () async {
    final prefs = await SharedPreferences.getInstance();
    final service = AssessmentService(prefs);

    await service.submitCertification(
      CertificationLevel.beginner,
      _answers(CertificationLevel.beginner, wrongCount: 1),
      holderName: 'Maya',
    );
    final first = service.certificateFor(CertificationLevel.beginner)!;
    expect(first.score, 4);
    final issuedAt = first.issuedAt;

    // A better retake updates the score but keeps the same code and issue date.
    await service.submitCertification(
      CertificationLevel.beginner,
      _answers(CertificationLevel.beginner),
      holderName: 'Different Name',
    );
    final improved = service.certificateFor(CertificationLevel.beginner)!;
    expect(improved.score, 5);
    expect(improved.verificationCode, first.verificationCode);
    expect(improved.holderName, 'Maya');
    expect(improved.issuedAt, issuedAt);

    // A lower failed retake never downgrades the issued certificate.
    await service.submitCertification(
      CertificationLevel.beginner,
      _answers(CertificationLevel.beginner, wrongCount: 3),
    );
    final unchanged = service.certificateFor(CertificationLevel.beginner)!;
    expect(unchanged.score, 5);
    expect(unchanged.verificationCode, first.verificationCode);

    final restored = AssessmentService(prefs);
    final stored = restored.certificateFor(CertificationLevel.beginner)!;
    expect(stored.verificationCode, first.verificationCode);
    expect(stored.holderName, 'Maya');
    expect(stored.score, 5);
    expect(
      restored.certificateForCode(first.verificationCode)?.level,
      CertificationLevel.beginner,
    );
  });

  test(
    'certificate holder name can be personalised and reset clears it',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final service = AssessmentService(prefs);
      await service.submitCertification(
        CertificationLevel.intermediate,
        _answers(CertificationLevel.intermediate),
        holderName: '',
      );
      final issued = service.certificateFor(CertificationLevel.intermediate)!;
      expect(issued.holderName, AssessmentService.defaultCertificateHolder);

      final renamed = await service.updateCertificateHolderName(
        CertificationLevel.intermediate,
        '  Nila Kumar  ',
      );
      expect(renamed?.holderName, 'Nila Kumar');
      expect(renamed?.verificationCode, issued.verificationCode);

      expect(
        await service.updateCertificateHolderName(
          CertificationLevel.intermediate,
          '   ',
        ),
        isNull,
      );
      expect(
        await service.updateCertificateHolderName(
          CertificationLevel.intermediate,
          'x' * 61,
        ),
        isNull,
      );
      expect(
        await service.updateCertificateHolderName(
          CertificationLevel.beginner,
          'No Certificate',
        ),
        isNull,
      );

      final restored = AssessmentService(prefs);
      expect(
        restored.certificateFor(CertificationLevel.intermediate)?.holderName,
        'Nila Kumar',
      );

      await restored.reset();
      expect(restored.certificates, isEmpty);
      expect(AssessmentService(prefs).certificates, isEmpty);
    },
  );

  test(
    'old passed certifications migrate and corrupt certificate data is safe',
    () async {
      SharedPreferences.setMockInitialValues({
        AssessmentService.certificationKey: jsonEncode([
          {
            'level': 'beginner',
            'score': 5,
            'total': 5,
            'passed': true,
            'completedAt': DateTime(2026, 12, 20).toIso8601String(),
          },
        ]),
        AssessmentService.certificatesKey: 'not json',
      });
      final prefs = await SharedPreferences.getInstance();
      final service = AssessmentService(prefs);

      final migrated = service.certificateFor(CertificationLevel.beginner);
      expect(migrated, isNotNull);
      expect(migrated!.score, 5);
      expect(migrated.total, 5);
      expect(migrated.holderName, AssessmentService.defaultCertificateHolder);
      expect(migrated.issuedAt, DateTime(2026, 12, 20));
      expect(
        RegExp(r'^LIC(-[A-HJ-NP-Z2-9]{4}){3}$')
            .hasMatch(migrated.verificationCode),
        isTrue,
      );

      // The migrated certificate is persisted with the same code.
      final restored = AssessmentService(prefs);
      expect(
        restored.certificateFor(CertificationLevel.beginner)?.verificationCode,
        migrated.verificationCode,
      );
    },
  );

  test('certificate JSON validation and holder name helper', () {
    final valid = {
      'verificationCode': 'LIC-ABCD-EFGH-JKLM',
      'level': 'beginner',
      'holderName': 'Asha Rao',
      'score': 5,
      'total': 5,
      'issuedAt': DateTime(2026, 12, 24).toIso8601String(),
    };
    final parsed = CompletionCertificate.fromJson(valid);
    expect(parsed?.holderName, 'Asha Rao');
    expect(parsed?.toJson()['verificationCode'], 'LIC-ABCD-EFGH-JKLM');
    expect(CompletionCertificate.fromJson(const {}), isNull);
    expect(
      CompletionCertificate.fromJson({...valid, 'verificationCode': '  '}),
      isNull,
    );
    expect(
      CompletionCertificate.fromJson({...valid, 'level': 'expert'}),
      isNull,
    );
    expect(CompletionCertificate.fromJson({...valid, 'score': 6}), isNull);
    expect(CompletionCertificate.fromJson({...valid, 'total': 0}), isNull);
    expect(
      CompletionCertificate.fromJson({...valid, 'issuedAt': 'bad'}),
      isNull,
    );

    expect(certificateHolderName('asha.rao@example.com', 'Guest'), 'Asha Rao');
    expect(
      certificateHolderName('dev_01+test@example.com', 'Guest'),
      'Dev 01 Test',
    );
    expect(certificateHolderName(null, 'Guest'), 'Guest');
    expect(certificateHolderName('  ', 'Guest'), 'Guest');
  });
}
