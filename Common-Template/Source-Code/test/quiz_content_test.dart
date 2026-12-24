import 'package:flutter_test/flutter_test.dart';

import 'package:licensia/data/quiz_content.dart';
import 'package:licensia/models/learning.dart';

void main() {
  test('quizzes cover every module with valid bilingual questions', () {
    expect(kQuizzes, hasLength(6));
    expect(
      kQuizzes.map((quiz) => quiz.moduleId).toSet(),
      LearningModuleId.values.toSet(),
    );

    final tamil = RegExp(r'[\u0B80-\u0BFF]');
    final quizIds = <String>{};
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

    for (final quiz in kQuizzes) {
      expect(quizIds.add(quiz.id), isTrue, reason: quiz.id);
      expectBilingual(quiz.title, quiz.id);
      expectBilingual(quiz.description, quiz.id);
      expect(quiz.questions, hasLength(4), reason: quiz.id);

      for (final question in quiz.questions) {
        expect(questionIds.add(question.id), isTrue, reason: question.id);
        expectBilingual(question.prompt, question.id);
        expectBilingual(question.explanation, question.id);
        expect(question.options, hasLength(4), reason: question.id);
        expect(
          question.correctIndex,
          inInclusiveRange(0, 3),
          reason: question.id,
        );
        for (var i = 0; i < question.options.length; i++) {
          expectBilingual(
            question.options[i],
            '${question.id} option $i',
            tamilScript: question.options[i].ta != question.options[i].en,
          );
        }
      }
    }
  });
}
