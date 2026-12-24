import 'package:flutter_test/flutter_test.dart';

import 'package:licensia/data/creative_commons_content.dart';
import 'package:licensia/data/glossary_content.dart';
import 'package:licensia/data/learning_content.dart';
import 'package:licensia/models/search.dart';
import 'package:licensia/services/search_service.dart';

void main() {
  final service = SearchService.builtIn;

  test('index covers every lesson, licence and legal term', () {
    final counts = <SearchCategory, int>{};
    final ids = <String>{};
    for (final entry in service.entries) {
      expect(ids.add(entry.id), isTrue, reason: entry.id);
      counts.update(entry.category, (value) => value + 1, ifAbsent: () => 1);
      expect(entry.title.en.trim(), isNotEmpty, reason: entry.id);
      expect(entry.title.ta.trim(), isNotEmpty, reason: entry.id);
      expect(entry.details.en.trim(), isNotEmpty, reason: entry.id);
      expect(entry.details.ta.trim(), isNotEmpty, reason: entry.id);
      if (entry.summary != null) {
        expect(entry.summary!.en.trim(), isNotEmpty, reason: entry.id);
        expect(entry.summary!.ta.trim(), isNotEmpty, reason: entry.id);
      }
    }

    expect(ids, hasLength(service.entries.length));
    expect(counts[SearchCategory.lesson], kAllLessons.length);
    expect(counts[SearchCategory.license], kCcLicenses.length);
    expect(counts[SearchCategory.legalTerm], kGlossaryTerms.length);
    expect(
      service.entries,
      hasLength(
        kAllLessons.length + kCcLicenses.length + kGlossaryTerms.length,
      ),
    );

    final lessonIds = {
      for (final entry in service.entries)
        if (entry.category == SearchCategory.lesson) entry.targetId,
    };
    expect(lessonIds, kAllLessons.map((lesson) => lesson.id).toSet());
    for (final id in lessonIds) {
      expect(findLessonById(id), isNotNull, reason: id);
      expect(moduleForLesson(id), isNotNull, reason: id);
    }

    final licenseIds = {
      for (final entry in service.entries)
        if (entry.category == SearchCategory.license) entry.targetId,
    };
    expect(licenseIds, kCcLicenses.map((license) => license.id).toSet());

    final termIds = {
      for (final entry in service.entries)
        if (entry.category == SearchCategory.legalTerm) entry.targetId,
    };
    expect(termIds, kGlossaryTerms.map((term) => term.id).toSet());
  });

  test('ranks fair use lessons and glossary term at the top', () {
    final results = service.search('fair use', languageCode: 'en');
    final ids = results.map((result) => result.entry.id).toSet();
    expect(
      ids,
      containsAll([
        'lesson:fair-use-four-factors',
        'lesson:fair-use-in-practice',
        'term:fair-use',
      ]),
    );
    expect(results.take(3).map((result) => result.entry.id).toSet(), {
      'lesson:fair-use-four-factors',
      'lesson:fair-use-in-practice',
      'term:fair-use',
    });
    for (final result in results.take(3)) {
      expect(result.excerpt.trim(), isNotEmpty);
    }
  });

  test('finds an exact licence code ahead of mentions in other content', () {
    final results = service.search('CC BY-SA', languageCode: 'en');
    expect(results.first.entry.id, 'license:cc-by-sa');
    expect(results.first.entry.badge, 'CC BY-SA');
    expect(results.first.excerpt, contains('same'));

    // Case, spacing and hyphen variations normalize to the same code.
    final messy = service.search('  cc-by-sa  ', languageCode: 'en');
    expect(messy.first.entry.id, 'license:cc-by-sa');
  });

  test('category filters and multi-word matching narrow the results', () {
    final lessons = service.search(
      'fair use',
      languageCode: 'en',
      category: SearchCategory.lesson,
    );
    expect(lessons, isNotEmpty);
    expect(
      lessons.every((result) => result.entry.category == SearchCategory.lesson),
      isTrue,
    );
    expect(
      lessons.map((result) => result.entry.id),
      containsAll([
        'lesson:fair-use-four-factors',
        'lesson:fair-use-in-practice',
      ]),
    );
    expect(
      lessons.map((result) => result.entry.id),
      isNot(contains('term:fair-use')),
    );

    final terms = service.search(
      'fair use',
      languageCode: 'en',
      category: SearchCategory.legalTerm,
    );
    expect(terms.map((result) => result.entry.id), ['term:fair-use']);

    final nonCommercial = service.search(
      'NonCommercial',
      languageCode: 'en',
      category: SearchCategory.license,
    );
    expect(nonCommercial.map((result) => result.entry.id).toSet(), {
      'license:cc-by-nc',
      'license:cc-by-nc-sa',
      'license:cc-by-nc-nd',
    });
    for (final result in nonCommercial) {
      final license = kCcLicenses.firstWhere(
        (item) => item.id == result.entry.targetId,
      );
      expect(license.allowsCommercial, isFalse);
    }

    // Every word must match, so an unrelated extra word removes the entry.
    expect(service.search('fair banana', languageCode: 'en'), isEmpty);
  });

  test('searches Tamil content and still finds English queries', () {
    final fairTerm = kGlossaryTerms.firstWhere((term) => term.id == 'fair-use');
    final tamilResults = service.search(fairTerm.term.ta, languageCode: 'ta');
    expect(
      tamilResults.map((result) => result.entry.id),
      contains('term:fair-use'),
    );

    final license = kCcLicenses.firstWhere((item) => item.id == 'cc-by-nd');
    expect(
      service.search(license.fullName.ta, languageCode: 'ta').first.entry.id,
      'license:cc-by-nd',
    );

    final lesson = kAllLessons.firstWhere(
      (item) => item.id == 'copyright-what-it-protects',
    );
    expect(
      service
          .search(lesson.title.ta, languageCode: 'ta')
          .map((result) => result.entry.id),
      contains('lesson:copyright-what-it-protects'),
    );

    // An English query works while the interface is in Tamil.
    final crossLanguage = service.search('fair use', languageCode: 'ta');
    expect(
      crossLanguage.map((result) => result.entry.id),
      containsAll([
        'lesson:fair-use-four-factors',
        'lesson:fair-use-in-practice',
        'term:fair-use',
      ]),
    );
    final tamilExcerpt = crossLanguage
        .firstWhere((result) => result.entry.id == 'term:fair-use')
        .excerpt;
    expect(RegExp(r'[\u0B80-\u0BFF]').hasMatch(tamilExcerpt), isTrue);
  });

  test('blank queries return nothing and body matches produce excerpts', () {
    expect(service.search('', languageCode: 'en'), isEmpty);
    expect(service.search('   ', languageCode: 'en'), isEmpty);

    final exampleResults = service.search('Anika', languageCode: 'en');
    final copyright = exampleResults.firstWhere(
      (result) => result.entry.id == 'term:copyright',
    );
    expect(copyright.excerpt.toLowerCase(), contains('anika'));
    final definition = kGlossaryTerms
        .firstWhere((term) => term.id == 'copyright')
        .definition
        .en;
    expect(copyright.excerpt, isNot(definition));

    // When the title matches, the short summary is used as the excerpt.
    final fixation = service
        .search('Fixation', languageCode: 'en')
        .firstWhere((result) => result.entry.id == 'term:fixation');
    expect(fixation.excerpt, contains('fixed'));
  });

  test('finds glossary-only terms, aliases and Tamil queries', () {
    final royalty = service.search('royalty', languageCode: 'en');
    expect(royalty.first.entry.id, 'term:royalty');
    expect(royalty.first.entry.category, SearchCategory.legalTerm);

    final orphanTerm = kGlossaryTerms.firstWhere(
      (term) => term.id == 'orphan-work',
    );
    final tamil = service.search(orphanTerm.term.ta, languageCode: 'ta');
    expect(
      tamil.map((result) => result.entry.id),
      contains('term:orphan-work'),
    );

    for (final alias in ['fair dealing', 'droit moral', 'takedown']) {
      final results = service.search(
        alias,
        languageCode: 'en',
        category: SearchCategory.legalTerm,
      );
      expect(results, isNotEmpty, reason: alias);
      expect(
        results.every(
          (result) => result.entry.category == SearchCategory.legalTerm,
        ),
        isTrue,
      );
    }
  });
}
