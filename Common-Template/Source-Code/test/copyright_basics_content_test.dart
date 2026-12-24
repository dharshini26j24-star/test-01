import 'package:flutter_test/flutter_test.dart';

import 'package:licensia/data/copyright_basics_content.dart';

void main() {
  test('copyright basics has four rules and twelve bilingual definitions', () {
    expect(kCopyrightBasicsRules, hasLength(4));
    expect(kCopyrightTerms, hasLength(12));

    final tamil = RegExp(r'[\u0B80-\u0BFF]');
    for (final rule in kCopyrightBasicsRules) {
      expect(rule.en.trim().length, greaterThan(30));
      expect(rule.ta.trim().length, greaterThan(30));
      expect(tamil.hasMatch(rule.ta), isTrue, reason: rule.en);
    }

    final ids = <String>{};
    for (final term in kCopyrightTerms) {
      expect(ids.add(term.id), isTrue, reason: term.id);
      expect(term.term.en.trim(), isNotEmpty);
      expect(term.term.ta.trim(), isNotEmpty);
      expect(tamil.hasMatch(term.term.ta), isTrue, reason: term.id);
      expect(term.definition.en.trim().length, greaterThan(60));
      expect(term.definition.ta.trim().length, greaterThan(60));
      expect(tamil.hasMatch(term.definition.ta), isTrue, reason: term.id);
      expect(term.example.en.trim().length, greaterThan(60));
      expect(term.example.ta.trim().length, greaterThan(60));
      expect(tamil.hasMatch(term.example.ta), isTrue, reason: term.id);
      expect(term.definition.resolve('en'), term.definition.en);
      expect(term.example.resolve('ta'), term.example.ta);
    }

    expect(
      ids,
      containsAll([
        'copyright',
        'original-work',
        'fixation',
        'idea-expression',
        'exclusive-rights',
        'copyright-owner',
        'infringement',
        'fair-use',
        'public-domain',
        'creative-commons',
        'attribution',
        'copyright-term',
      ]),
    );
  });
}
