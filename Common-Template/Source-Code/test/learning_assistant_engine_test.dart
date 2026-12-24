import 'package:flutter_test/flutter_test.dart';

import 'package:licensia/data/creative_commons_content.dart';
import 'package:licensia/data/faq_content.dart';
import 'package:licensia/data/glossary_content.dart';
import 'package:licensia/data/learning_content.dart';
import 'package:licensia/data/quiz_content.dart';
import 'package:licensia/models/assessment.dart';
import 'package:licensia/models/assistant.dart';
import 'package:licensia/models/learning.dart';
import 'package:licensia/models/quiz.dart';
import 'package:licensia/services/learning_assistant_engine.dart';

const _engine = LearningAssistantEngine();

void _expectValidActions(AssistantReply reply) {
  final licenceIds = kCcLicenses.map((licence) => licence.id).toSet();
  for (final action in reply.actions) {
    switch (action.type) {
      case AssistantActionType.lesson:
        expect(
          findLessonById(action.id),
          isNotNull,
          reason: '${reply.intent.name} -> lesson ${action.id}',
        );
      case AssistantActionType.quiz:
        expect(
          kQuizzes.any((quiz) => quiz.id == action.id),
          isTrue,
          reason: '${reply.intent.name} -> quiz ${action.id}',
        );
      case AssistantActionType.glossary:
        expect(
          findGlossaryTermById(action.id),
          isNotNull,
          reason: '${reply.intent.name} -> term ${action.id}',
        );
      case AssistantActionType.license:
        expect(licenceIds, contains(action.id));
      case AssistantActionType.faq:
        expect(
          findFaqById(action.id),
          isNotNull,
          reason: '${reply.intent.name} -> faq ${action.id}',
        );
      case AssistantActionType.assessment:
      case AssistantActionType.certification:
        expect(action.id, isEmpty);
    }
  }
}

AssessmentResult _assessment({
  int score = 5,
  Set<AssessmentTopic> incorrectTopics = const {},
}) {
  return AssessmentResult(
    score: score,
    total: 5,
    incorrectTopics: incorrectTopics,
    completedAt: DateTime(2026, 1, 1),
  );
}

void main() {
  test('recognises English and Tamil questions about each topic', () {
    expect(
      LearningAssistantEngine.detectIntent('Hello LICENSIA'),
      AssistantIntent.greeting,
    );
    expect(
      LearningAssistantEngine.detectIntent('vanakkam'),
      AssistantIntent.greeting,
    );
    expect(
      LearningAssistantEngine.detectIntent('thank you'),
      AssistantIntent.thanks,
    );
    expect(
      LearningAssistantEngine.detectIntent('What should I learn next?'),
      AssistantIntent.nextStep,
    );
    expect(
      LearningAssistantEngine.detectIntent('அடுத்து என்ன கற்க வேண்டும்?'),
      AssistantIntent.nextStep,
    );
    expect(
      LearningAssistantEngine.detectIntent('Show my progress'),
      AssistantIntent.progress,
    );
    expect(
      LearningAssistantEngine.detectIntent('Help me make a study plan'),
      AssistantIntent.studyPlan,
    );
    expect(
      LearningAssistantEngine.detectIntent('Explain fair use'),
      AssistantIntent.fairUse,
    );
    expect(
      LearningAssistantEngine.detectIntent('நியாயமான பயன்பாடு என்றால் என்ன?'),
      AssistantIntent.fairUse,
    );
    expect(
      LearningAssistantEngine.detectIntent('What is Creative Commons?'),
      AssistantIntent.creativeCommons,
    );
    expect(
      LearningAssistantEngine.detectIntent('Help me choose a license'),
      AssistantIntent.chooseLicense,
    );
    expect(
      LearningAssistantEngine.detectIntent('How do I give attribution?'),
      AssistantIntent.attribution,
    );
    expect(
      LearningAssistantEngine.detectIntent('What is public domain?'),
      AssistantIntent.publicDomain,
    );
    expect(
      LearningAssistantEngine.detectIntent('Copyright infringement takedown'),
      AssistantIntent.infringement,
    );
    expect(
      LearningAssistantEngine.detectIntent('What is copyright?'),
      AssistantIntent.copyrightBasics,
    );
    expect(
      LearningAssistantEngine.detectIntent('Is my account offline?'),
      AssistantIntent.accountPrivacy,
    );
    expect(
      LearningAssistantEngine.detectIntent('zzzz qqqq'),
      AssistantIntent.fallback,
    );
  });

  test('every topic reply has bilingual text and valid actions', () {
    final queries = <String>[
      '',
      'hello',
      'thanks',
      'what next',
      'my progress',
      'study plan',
      'fair use',
      'creative commons',
      'choose a license',
      'attribution',
      'public domain',
      'infringement',
      'copyright',
      'account privacy',
      'zzzz qqqq',
    ];
    for (final query in queries) {
      final reply = _engine.reply(query);
      expect(reply.message.en.trim(), isNotEmpty, reason: query);
      expect(reply.message.ta.trim(), isNotEmpty, reason: query);
      _expectValidActions(reply);
    }
  });

  test('suggested prompts in both languages resolve to real answers', () {
    final prompts = <String>[
      'What should I learn next?',
      'Explain fair use',
      'Help me choose a license',
      'How do I give credit?',
      'What is public domain?',
      'Make a study plan',
      'அடுத்து நான் என்ன கற்க வேண்டும்?',
      'நியாயமான பயன்பாட்டை விளக்குங்கள்',
      'உரிமத்தைத் தேர்வு செய்ய உதவுங்கள்',
      'எப்படி நன்றி கூறுவது?',
      'பொது உரிமை என்றால் என்ன?',
      'படிப்புத் திட்டம் தயார் செய்யுங்கள்',
    ];
    for (final prompt in prompts) {
      final reply = _engine.reply(prompt);
      expect(reply.intent, isNot(AssistantIntent.fallback), reason: prompt);
      expect(reply.actions, isNotEmpty, reason: prompt);
      _expectValidActions(reply);
    }
  });

  test('next-step guidance starts with the first lesson and assessment', () {
    final reply = _engine.reply('What should I learn next?');
    expect(reply.intent, AssistantIntent.nextStep);
    expect(reply.message.en, contains('0 of 11 lessons'));
    expect(reply.message.en, contains('What Copyright Protects'));
    expect(
      reply.actions.map((action) => action.type),
      containsAll([AssistantActionType.lesson, AssistantActionType.assessment]),
    );
    expect(
      reply.actions
          .firstWhere((action) => action.type == AssistantActionType.lesson)
          .id,
      kAllLessons.first.id,
    );
  });

  test('next-step guidance follows missed topics and weak quizzes', () {
    final reply = _engine.reply(
      'What next?',
      context: AssistantContext(
        assessment: _assessment(
          score: 3,
          incorrectTopics: {AssessmentTopic.fairUse},
        ),
        completedTopics: {AssessmentTopic.copyrightBasics},
        weakTopics: [
          QuizAttempt(
            quizId: 'fair-use',
            moduleId: LearningModuleId.fairUse,
            score: 2,
            total: 4,
            incorrectQuestionIds: const ['fu-q1', 'fu-q2'],
            completedAt: DateTime(2026, 1, 2),
          ),
        ],
      ),
    );
    expect(reply.intent, AssistantIntent.nextStep);
    expect(reply.message.en, contains('0 of 11 lessons'));
    expect(reply.message.en, contains('The Four Fair Use Factors'));
    expect(
      reply.message.en,
      contains('Your latest practice quiz for Fair Use and Fair Dealing'),
    );
    expect(reply.message.en, isNot(contains('awareness check')));
    final lessonIds = reply.actions
        .where((action) => action.type == AssistantActionType.lesson)
        .map((action) => action.id);
    expect(lessonIds, contains('fair-use-four-factors'));
    final quizIds = reply.actions
        .where((action) => action.type == AssistantActionType.quiz)
        .map((action) => action.id);
    expect(quizIds, contains('fair-use'));
  });

  test('completed learners are pointed to quizzes and certification', () {
    final allLessons = kAllLessons.map((lesson) => lesson.id).toSet();
    final done = _engine.reply(
      'What should I learn next?',
      context: AssistantContext(
        assessment: _assessment(),
        completedLessons: allLessons,
        completedTopics: AssessmentTopic.values.toSet(),
      ),
    );
    expect(done.message.en, contains('completed all 11 lessons'));
    expect(
      done.actions.map((action) => action.type),
      contains(AssistantActionType.certification),
    );
    expect(
      done.actions.map((action) => action.type),
      isNot(contains(AssistantActionType.lesson)),
    );

    final review = _engine.reply(
      'What next?',
      context: AssistantContext(
        assessment: _assessment(),
        completedLessons: allLessons,
        completedTopics: AssessmentTopic.values.toSet(),
        weakTopics: [
          QuizAttempt(
            quizId: 'attribution',
            moduleId: LearningModuleId.attribution,
            score: 2,
            total: 4,
            incorrectQuestionIds: const ['at-q1'],
            completedAt: DateTime(2026, 1, 2),
          ),
        ],
      ),
    );
    expect(review.message.en, contains('retaking a practice quiz'));
    expect(
      review.actions.map((action) => action.type),
      contains(AssistantActionType.quiz),
    );
    expect(
      review.actions
          .firstWhere((action) => action.type == AssistantActionType.quiz)
          .id,
      'attribution',
    );
  });

  test('progress and study plan use learner state in both languages', () {
    final context = AssistantContext(
      assessment: _assessment(
        score: 4,
        incorrectTopics: {AssessmentTopic.fairUse},
      ),
      completedLessons: const {
        'copyright-what-it-protects',
        'copyright-permission-and-exceptions',
      },
      completedTopics: const {AssessmentTopic.copyrightBasics},
    );

    final progress = _engine.reply('How am I doing?', context: context);
    expect(progress.intent, AssistantIntent.progress);
    expect(progress.message.en, contains('2 of 11 lessons'));
    expect(progress.message.en, contains('1 of 5 topics'));
    expect(progress.message.en, contains('4/5 (intermediate)'));
    expect(progress.message.ta, contains('முன்னேற்றம்'));
    expect(progress.message.ta, contains('இடைநிலை'));
    _expectValidActions(progress);

    final plan = _engine.reply('Make a study plan', context: context);
    expect(plan.intent, AssistantIntent.studyPlan);
    expect(plan.message.en, contains('2 of 11'));
    expect(plan.message.ta, contains('படிப்புத் திட்டம்'));
    expect(
      plan.actions.map((action) => action.type),
      containsAll([
        AssistantActionType.lesson,
        AssistantActionType.certification,
      ]),
    );
    _expectValidActions(plan);
  });
}
