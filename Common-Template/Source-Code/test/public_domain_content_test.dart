import 'package:flutter_test/flutter_test.dart';

import 'package:licensia/data/public_domain_content.dart';
import 'package:licensia/models/public_domain.dart';

void main() {
  test('cc0 and public domain guide has detailed bilingual sections', () {
    expect(kCc0Sections, hasLength(4));
    expect(kPublicDomainSections, hasLength(4));
    expect(kCc0VsPublicDomain, hasLength(6));

    final tamil = RegExp(r'[\u0B80-\u0BFF]');
    final ids = <String>{};

    void checkSection(GuideSection section, String prefix) {
      expect(ids.add(section.id), isTrue, reason: section.id);
      expect(section.id, startsWith(prefix));
      expect(section.title.en.trim(), isNotEmpty);
      expect(section.title.ta.trim(), isNotEmpty);
      expect(tamil.hasMatch(section.title.ta), isTrue, reason: section.id);
      expect(section.summary.en.trim().length, greaterThan(40));
      expect(section.summary.ta.trim().length, greaterThan(40));
      expect(tamil.hasMatch(section.summary.ta), isTrue, reason: section.id);
      expect(section.paragraphs.length, greaterThanOrEqualTo(2));
      for (final paragraph in section.paragraphs) {
        expect(paragraph.en.trim().length, greaterThan(100));
        expect(paragraph.ta.trim().length, greaterThan(100));
        expect(tamil.hasMatch(paragraph.ta), isTrue, reason: section.id);
        expect(paragraph.resolve('en'), paragraph.en);
        expect(paragraph.resolve('ta'), paragraph.ta);
      }
      expect(section.example.en.trim().length, greaterThan(80));
      expect(section.example.ta.trim().length, greaterThan(80));
      expect(tamil.hasMatch(section.example.ta), isTrue, reason: section.id);
      expect(section.tips, hasLength(3));
      for (final tip in section.tips) {
        expect(tip.en.trim(), isNotEmpty);
        expect(tip.ta.trim(), isNotEmpty);
        expect(tamil.hasMatch(tip.ta), isTrue, reason: section.id);
      }
    }

    for (final section in kCc0Sections) {
      checkSection(section, '');
    }
    for (final section in kPublicDomainSections) {
      checkSection(section, '');
    }

    expect(kCc0Sections.map((section) => section.id).toList(), [
      'what-is-cc0',
      'using-cc0-works',
      'applying-cc0',
      'cc0-limits',
    ]);
    expect(kPublicDomainSections.map((section) => section.id).toList(), [
      'public-domain-meaning',
      'entering-public-domain',
      'checking-public-domain',
      'using-public-domain',
    ]);

    for (final row in kCc0VsPublicDomain) {
      for (final text in [row.aspect, row.cc0, row.publicDomain]) {
        expect(text.en.trim(), isNotEmpty);
        expect(text.ta.trim(), isNotEmpty);
        expect(tamil.hasMatch(text.ta), isTrue, reason: row.aspect.en);
      }
    }
  });
}
