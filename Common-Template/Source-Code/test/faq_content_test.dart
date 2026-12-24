import 'package:flutter_test/flutter_test.dart';

import 'package:licensia/data/creative_commons_content.dart';
import 'package:licensia/data/faq_content.dart';
import 'package:licensia/data/glossary_content.dart';
import 'package:licensia/data/learning_content.dart';
import 'package:licensia/models/faq.dart';

void main() {
  test('FAQ library has unique bilingual questions in every category', () {
    expect(kFaqItems, hasLength(16));
    expect(
      kFaqItems.map((item) => item.id).toSet(),
      hasLength(kFaqItems.length),
    );
    expect(
      kFaqItems.map((item) => item.category).toSet(),
      FaqCategory.values.toSet(),
    );

    for (final item in kFaqItems) {
      expect(item.id.trim(), isNotEmpty);
      expect(item.question.en.trim(), isNotEmpty, reason: item.id);
      expect(item.question.ta.trim(), isNotEmpty, reason: item.id);
      expect(item.answer.en.trim(), isNotEmpty, reason: item.id);
      expect(item.answer.ta.trim(), isNotEmpty, reason: item.id);
      expect(item.answer.en.length, greaterThan(60), reason: item.id);
      expect(item.answer.ta.length, greaterThan(60), reason: item.id);
    }

    expect(findFaqById('faq-what-is-copyright'), isNotNull);
    expect(findFaqById('missing-faq'), isNull);
  });

  test('FAQ related resources link to real lessons, terms and licences', () {
    final licenceIds = kCcLicenses.map((licence) => licence.id).toSet();
    var linkedItems = 0;
    for (final item in kFaqItems) {
      if (item.resources.isNotEmpty) linkedItems++;
      for (final resource in item.resources) {
        switch (resource.type) {
          case FaqResourceType.lesson:
            expect(
              findLessonById(resource.id),
              isNotNull,
              reason: '${item.id} -> lesson ${resource.id}',
            );
          case FaqResourceType.legalTerm:
            expect(
              findGlossaryTermById(resource.id),
              isNotNull,
              reason: '${item.id} -> term ${resource.id}',
            );
          case FaqResourceType.license:
            expect(
              licenceIds,
              contains(resource.id),
              reason: '${item.id} -> licence ${resource.id}',
            );
        }
      }
    }
    expect(linkedItems, greaterThanOrEqualTo(13));
  });

  test('FAQ answers explain education and legal advice limits', () {
    final advice = findFaqById('faq-is-it-legal-advice');
    expect(advice, isNotNull);
    expect(advice!.answer.en, contains('No. LICENSIA'));
    expect(advice.answer.en, contains('general educational guidance'));
    expect(advice.answer.en, contains('qualified legal professional'));
    expect(advice.answer.ta, contains('பொதுக் கல்வி'));

    final paths = findFaqById('faq-learning-path-certificates');
    expect(paths, isNotNull);
    expect(paths!.answer.en, contains('eleven lessons'));
    expect(paths.answer.en, contains('not a government or professional'));
  });
}
