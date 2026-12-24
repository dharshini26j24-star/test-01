import 'package:flutter_test/flutter_test.dart';

import 'package:licensia/data/creative_commons_content.dart';

void main() {
  test('creative commons guide covers four conditions and six licences', () {
    expect(kCcConditions, hasLength(4));
    expect(kCcConditions.map((condition) => condition.code).toList(), [
      'BY',
      'NC',
      'ND',
      'SA',
    ]);
    expect(kCcLicenses, hasLength(6));

    final tamil = RegExp(r'[\u0B80-\u0BFF]');
    for (final condition in kCcConditions) {
      expect(condition.name.en.trim(), isNotEmpty);
      expect(condition.name.ta.trim(), isNotEmpty);
      expect(tamil.hasMatch(condition.name.ta), isTrue, reason: condition.code);
      expect(condition.description.en.trim().length, greaterThan(20));
      expect(condition.description.ta.trim().length, greaterThan(20));
      expect(tamil.hasMatch(condition.description.ta), isTrue);
    }

    final ids = <String>{};
    for (final license in kCcLicenses) {
      expect(ids.add(license.id), isTrue, reason: license.id);
      expect(license.requiresAttribution, isTrue);
      expect(license.code, startsWith('CC BY'));
      for (final field in [
        license.fullName,
        license.summary,
        license.bestFor,
        license.example,
        license.remember,
      ]) {
        expect(field.en.trim(), isNotEmpty, reason: license.id);
        expect(field.ta.trim(), isNotEmpty, reason: license.id);
        expect(tamil.hasMatch(field.ta), isTrue, reason: license.id);
      }
      expect(license.summary.en.trim().length, greaterThan(60));
      expect(license.summary.ta.trim().length, greaterThan(60));
      expect(license.example.en.trim().length, greaterThan(60));
      expect(license.example.ta.trim().length, greaterThan(60));
      expect(license.remember.en.trim().length, greaterThan(40));
      expect(license.remember.ta.trim().length, greaterThan(40));
      expect(license.conditionCodes.first, 'BY');
    }

    expect(ids, [
      'cc-by',
      'cc-by-sa',
      'cc-by-nd',
      'cc-by-nc',
      'cc-by-nc-sa',
      'cc-by-nc-nd',
    ]);

    final byId = {for (final license in kCcLicenses) license.id: license};
    expect(byId['cc-by']!.allowsCommercial, isTrue);
    expect(byId['cc-by']!.allowsAdaptations, isTrue);
    expect(byId['cc-by']!.requiresShareAlike, isFalse);
    expect(byId['cc-by-sa']!.requiresShareAlike, isTrue);
    expect(byId['cc-by-nd']!.allowsAdaptations, isFalse);
    expect(byId['cc-by-nc']!.allowsCommercial, isFalse);
    expect(byId['cc-by-nc-sa']!.allowsCommercial, isFalse);
    expect(byId['cc-by-nc-sa']!.requiresShareAlike, isTrue);
    expect(byId['cc-by-nc-nd']!.allowsCommercial, isFalse);
    expect(byId['cc-by-nc-nd']!.allowsAdaptations, isFalse);
  });
}
