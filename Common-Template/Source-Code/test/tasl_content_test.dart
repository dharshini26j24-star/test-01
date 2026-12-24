import 'package:flutter_test/flutter_test.dart';

import 'package:licensia/data/tasl_content.dart';
import 'package:licensia/models/learning.dart';

void main() {
  test('tasl guide has four elements, an example, templates and mistakes', () {
    expect(kTaslElements, hasLength(4));
    expect(kTaslElements.map((element) => element.letter).toList(), [
      'T',
      'A',
      'S',
      'L',
    ]);
    expect(kTaslTemplates, hasLength(3));
    expect(kTaslMistakes, hasLength(4));

    final tamil = RegExp(r'[\u0B80-\u0BFF]');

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

    for (final element in kTaslElements) {
      expectBilingual(element.name, element.letter);
      expectBilingual(element.question, element.letter);
      expectBilingual(element.description, element.letter);
      expectBilingual(
        element.example,
        element.letter,
        tamilScript: element.letter != 'L',
      );
      expectBilingual(element.tip, element.letter);
      expect(element.description.en.trim().length, greaterThan(50));
      expect(element.description.ta.trim().length, greaterThan(50));
    }

    final example = kTaslWorkedExample;
    expectBilingual(example.title, 'example title');
    expectBilingual(example.author, 'example author');
    expectBilingual(example.source, 'example source');
    expectBilingual(example.license, 'example licence', tamilScript: false);
    expectBilingual(example.creditLine, 'example credit line');
    expectBilingual(example.note, 'example note');
    expect(example.creditLine.en, contains(example.title.en));
    expect(example.creditLine.en, contains(example.author.en));
    expect(example.creditLine.en, contains(example.source.en));
    expect(example.creditLine.en, contains(example.license.en));
    expect(example.creditLine.en, contains('Changes:'));
    expect(example.creditLine.ta, contains(example.title.ta));
    expect(example.creditLine.ta, contains(example.author.ta));
    expect(example.creditLine.ta, contains('மாற்றங்கள்:'));

    final templateIds = <String>{};
    for (final template in kTaslTemplates) {
      expect(templateIds.add(template.id), isTrue, reason: template.id);
      expectBilingual(template.title, template.id);
      expectBilingual(template.template, template.id);
      expectBilingual(template.note, template.id);
      expect(template.template.en.trim().length, greaterThan(40));
      expect(template.template.ta.trim().length, greaterThan(40));
    }
    expect(templateIds, {'image', 'video', 'adapted'});

    for (final mistake in kTaslMistakes) {
      expectBilingual(mistake.wrong, 'mistake');
      expectBilingual(mistake.better, 'mistake fix');
      expect(mistake.wrong.en.trim().length, greaterThan(30));
      expect(mistake.better.en.trim().length, greaterThan(30));
    }
  });
}
