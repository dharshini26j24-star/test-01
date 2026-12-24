import 'package:flutter_test/flutter_test.dart';

import 'package:licensia/data/copyright_basics_content.dart';
import 'package:licensia/data/glossary_content.dart';
import 'package:licensia/models/glossary.dart';

void main() {
  test('glossary keeps every copyright basics term and adds legal terms', () {
    expect(kGlossaryTerms, hasLength(30));
    expect(
      kGlossaryTerms.map((term) => term.id).toSet(),
      hasLength(kGlossaryTerms.length),
    );

    final ids = kGlossaryTerms.map((term) => term.id).toSet();
    expect(ids, containsAll(kCopyrightTerms.map((term) => term.id)));

    final basicsById = {for (final term in kCopyrightTerms) term.id: term};
    for (final term in kGlossaryTerms) {
      final basics = basicsById[term.id];
      if (basics != null) {
        expect(term.term.en, basics.term.en);
        expect(term.term.ta, basics.term.ta);
        expect(term.definition.en, basics.definition.en);
        expect(term.definition.ta, basics.definition.ta);
        expect(term.example.en, basics.example.en);
        expect(term.example.ta, basics.example.ta);
      }
    }
  });

  test('every glossary term is bilingual, categorised and cross-linked', () {
    final categories = <GlossaryCategory>{};
    for (final term in kGlossaryTerms) {
      expect(term.id.trim(), isNotEmpty);
      expect(term.term.en.trim(), isNotEmpty, reason: term.id);
      expect(term.term.ta.trim(), isNotEmpty, reason: term.id);
      expect(term.definition.en.trim(), isNotEmpty, reason: term.id);
      expect(term.definition.ta.trim(), isNotEmpty, reason: term.id);
      expect(term.example.en.trim(), isNotEmpty, reason: term.id);
      expect(term.example.ta.trim(), isNotEmpty, reason: term.id);
      expect(term.relatedIds, isNotEmpty, reason: term.id);
      expect(term.relatedIds, isNot(contains(term.id)), reason: term.id);
      for (final relatedId in term.relatedIds) {
        expect(
          findGlossaryTermById(relatedId),
          isNotNull,
          reason: '${term.id} -> $relatedId',
        );
      }
      categories.add(term.category);
    }
    expect(categories, GlossaryCategory.values.toSet());
    expect(findGlossaryTermById('missing-term'), isNull);
  });

  test('each glossary category has at least one term', () {
    for (final category in GlossaryCategory.values) {
      expect(
        kGlossaryTerms.where((term) => term.category == category),
        isNotEmpty,
        reason: category.name,
      );
    }
  });
}
