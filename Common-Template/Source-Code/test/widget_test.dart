import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:licensia/data/certification_content.dart';
import 'package:licensia/data/quiz_content.dart';
import 'package:licensia/main.dart';
import 'package:licensia/models/certification.dart';
import 'package:licensia/models/quiz.dart';
import 'package:licensia/services/assessment_service.dart';
import 'package:licensia/services/auth_service.dart';
import 'package:licensia/services/locale_controller.dart';
import 'package:licensia/services/progress_service.dart';

Future<LicensiaApp> _buildApp({
  AssessmentService? assessmentService,
  ProgressService? progressService,
}) async {
  final prefs = await SharedPreferences.getInstance();
  return LicensiaApp(
    authService: AuthService(prefs, iterations: 500),
    assessmentService: assessmentService,
    progressService: progressService,
  );
}

String _dateKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

Map<String, dynamic> _attempt({
  required int score,
  required List<String> incorrectTopics,
  required DateTime completedAt,
}) => {
  'score': score,
  'total': 5,
  'incorrectTopics': incorrectTopics,
  'completedAt': completedAt.toIso8601String(),
};

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _completeQuiz(
  WidgetTester tester,
  Quiz quiz,
  String languageCode, {
  Set<int> wrongIndexes = const {},
}) async {
  for (var i = 0; i < quiz.questions.length; i++) {
    final question = quiz.questions[i];
    final optionIndex = wrongIndexes.contains(i)
        ? (question.correctIndex + 1) % question.options.length
        : question.correctIndex;
    await _tapVisible(
      tester,
      find.text(question.options[optionIndex].resolve(languageCode)),
    );
    final isLast = i == quiz.questions.length - 1;
    final label = isLast
        ? (languageCode == 'ta' ? 'முடிவுகளைப் பார்' : 'See results')
        : (languageCode == 'ta' ? 'அடுத்த வினா' : 'Next question');
    await _tapVisible(tester, find.text(label));
  }
}

Future<void> _completeCertification(
  WidgetTester tester,
  CertificationAssessment assessment,
  String languageCode, {
  int wrongCount = 0,
}) async {
  for (var i = 0; i < assessment.questions.length; i++) {
    final question = assessment.questions[i];
    final optionIndex = i < wrongCount
        ? (question.correctIndex + 1) % question.options.length
        : question.correctIndex;
    await _tapVisible(
      tester,
      find.text(question.options[optionIndex].resolve(languageCode)),
    );
    final isLast = i == assessment.questions.length - 1;
    final label = isLast
        ? (languageCode == 'ta'
              ? 'மதிப்பீட்டைச் சமர்ப்பி'
              : 'Submit assessment')
        : (languageCode == 'ta' ? 'அடுத்தது' : 'Next');
    await _tapVisible(tester, find.text(label));
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('welcome screen shows branding, features and navigation', (
    tester,
  ) async {
    await tester.pumpWidget(await _buildApp());

    expect(find.text('LICENSIA'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('Learn more'), findsOneWidget);
    expect(find.text('Understand copyright'), findsOneWidget);
    expect(find.text('Choose the right license'), findsOneWidget);
    expect(find.text('Reuse safely'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Welcome to LICENSIA'), findsOneWidget);

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('Legal awareness check'), findsOneWidget);
    expect(find.text('Start assessment'), findsOneWidget);
  });

  testWidgets('welcome screen lays out on a narrow phone width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(await _buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Get started'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('account tab opens the sign-in screen when signed out', (
    tester,
  ) async {
    await tester.pumpWidget(await _buildApp());

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.text('Your account'), findsOneWidget);

    await tester.tap(find.text('Sign in or create account'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
  });

  testWidgets('switches between English and Tamil across screens', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final locale = LocaleController(prefs);
    final auth = AuthService(prefs, iterations: 500);

    await tester.pumpWidget(
      LicensiaApp(authService: auth, localeController: locale),
    );
    expect(find.text('Get started'), findsOneWidget);

    await locale.setLocale(const Locale('ta'));
    await tester.pumpAndSettle();

    expect(find.text('தொடங்குங்கள்'), findsOneWidget);
    await tester.tap(find.text('தொடங்குங்கள்'));
    await tester.pumpAndSettle();

    expect(find.text('முகப்பு'), findsOneWidget);
    expect(find.text('முன்னேற்றம்'), findsOneWidget);
    expect(find.text('கற்றல் தொடர்'), findsOneWidget);
    await tester.tap(find.text('கணக்கு'));
    await tester.pumpAndSettle();

    expect(find.text('உங்கள் கணக்கு'), findsOneWidget);
    expect(
      find.text('உள்நுழையவும் அல்லது கணக்கை உருவாக்கவும்'),
      findsOneWidget,
    );
  });

  testWidgets('search finds lessons, licenses and legal terms', (tester) async {
    await tester.pumpWidget(await _buildApp());

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();

    expect(find.text('Search LICENSIA'), findsOneWidget);
    expect(find.text('Find what you need'), findsOneWidget);
    expect(
      find.text('11 lessons · 6 licenses · 30 legal terms'),
      findsOneWidget,
    );
    expect(find.widgetWithText(ActionChip, 'Fair use'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byType(TextField), 'fair use');
    await tester.pumpAndSettle();
    expect(find.text('4 results'), findsOneWidget);
    expect(find.text('Fair Use in Practice'), findsOneWidget);
    expect(find.text('The Four Fair Use Factors'), findsOneWidget);
    expect(find.text('Fair use / fair dealing'), findsOneWidget);
    expect(find.text('Lesson'), findsNWidgets(3));
    expect(find.text('Legal term'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapVisible(tester, find.widgetWithText(ChoiceChip, 'Legal terms'));
    expect(find.text('1 result'), findsOneWidget);
    expect(find.text('Fair use / fair dealing'), findsOneWidget);
    expect(find.text('Fair Use in Practice'), findsNothing);

    await _tapVisible(tester, find.text('Fair use / fair dealing'));
    expect(find.text('Search match'), findsOneWidget);
    expect(find.text('Legal glossary'), findsOneWidget);
    final fairUseTitle = find.byKey(const ValueKey('glossary-title-fair-use'));
    expect(fairUseTitle, findsOneWidget);
    expect(fairUseTitle.hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(fairUseTitle).dy, lessThan(400));
    expect(find.text('Simple definition'), findsNWidgets(30));
    expect(find.text('Real-world example'), findsNWidgets(30));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Search LICENSIA'), findsOneWidget);
    expect(find.text('1 result'), findsOneWidget);
    expect(find.text('Fair use / fair dealing'), findsOneWidget);

    await _tapVisible(tester, find.widgetWithText(ChoiceChip, 'All'));
    expect(find.text('4 results'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Find what you need'), findsOneWidget);

    await _tapVisible(tester, find.widgetWithText(ActionChip, 'CC BY-SA'));
    expect(
      find.text('Creative Commons Attribution-ShareAlike'),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byType(Card), matching: find.text('CC BY-SA')),
      findsOneWidget,
    );

    await _tapVisible(
      tester,
      find.text('Creative Commons Attribution-ShareAlike'),
    );
    expect(find.text('Search match'), findsOneWidget);
    expect(
      find.text('Creative Commons Attribution-ShareAlike'),
      findsOneWidget,
    );
    expect(
      tester
          .getTopLeft(find.text('Creative Commons Attribution-ShareAlike'))
          .dy,
      lessThan(400),
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'TASL');
    await tester.pumpAndSettle();
    expect(find.text('The TASL Attribution Formula'), findsOneWidget);
    await _tapVisible(tester, find.text('The TASL Attribution Formula'));
    expect(find.text('The TASL Attribution Formula'), findsOneWidget);
    expect(find.text('Giving Credit'), findsOneWidget);
    expect(
      find.textContaining('Use Title, Author, Source and License'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'zzzzzz');
    await tester.pumpAndSettle();
    expect(find.text('0 results'), findsOneWidget);
    expect(find.text('No matches found'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapVisible(
      tester,
      find.widgetWithText(OutlinedButton, 'Clear search'),
    );
    expect(find.text('Find what you need'), findsOneWidget);
  });

  testWidgets('search fits a narrow phone in Tamil', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final prefs = await SharedPreferences.getInstance();
    final locale = LocaleController(prefs);
    await locale.setLocale(const Locale('ta'));
    await tester.pumpWidget(
      LicensiaApp(
        authService: AuthService(prefs, iterations: 500),
        localeController: locale,
        assessmentService: AssessmentService(prefs),
        progressService: ProgressService(prefs),
      ),
    );

    final getStarted = find.text('தொடங்குங்கள்');
    await tester.ensureVisible(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(find.text('கற்க'));
    await tester.pumpAndSettle();

    expect(find.text('LICENSIA-வில் தேடுங்கள்'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapVisible(tester, find.text('LICENSIA-வில் தேடுங்கள்'));
    expect(find.text('உங்களுக்குத் தேவையானதைக் கண்டறியுங்கள்'), findsOneWidget);
    expect(
      find.text('11 பாடங்கள் · 6 உரிமங்கள் · 30 சட்டச் சொற்கள்'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(ActionChip, 'நியாயமான பயன்பாடு'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byType(TextField), 'நியாயமான பயன்பாடு');
    await tester.pumpAndSettle();
    expect(find.text('4 முடிவுகள்'), findsOneWidget);
    expect(find.text('நடைமுறையில் நியாயமான பயன்பாடு'), findsOneWidget);
    expect(find.text('நியாயமான பயன்பாடு / நியாயமான கையாளுகை'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'பாடங்கள்'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'உரிமங்கள்'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'சட்டச் சொற்கள்'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapVisible(
      tester,
      find.widgetWithText(ChoiceChip, 'சட்டச் சொற்கள்'),
    );
    expect(find.text('1 முடிவு'), findsOneWidget);
    expect(find.text('நியாயமான பயன்பாடு / நியாயமான கையாளுகை'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapVisible(
      tester,
      find.text('நியாயமான பயன்பாடு / நியாயமான கையாளுகை'),
    );
    expect(find.text('தேடல் பொருத்தம்'), findsOneWidget);
    final fairUseTamilTitle = find.byKey(
      const ValueKey('glossary-title-fair-use'),
    );
    expect(fairUseTamilTitle, findsOneWidget);
    expect(fairUseTamilTitle.hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(fairUseTamilTitle).dy, lessThan(400));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('1 முடிவு'), findsOneWidget);
    expect(find.text('நியாயமான பயன்பாடு / நியாயமான கையாளுகை'), findsOneWidget);
  });

  testWidgets('legal glossary filters terms and follows related links', (
    tester,
  ) async {
    await tester.pumpWidget(await _buildApp());

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    expect(find.text('Legal glossary'), findsOneWidget);
    await _tapVisible(tester, find.text('Open glossary'));

    expect(find.text('Legal glossary'), findsOneWidget);
    expect(
      find.text('Copyright and legal terms, explained simply'),
      findsOneWidget,
    );
    expect(find.text('30 terms'), findsNWidgets(2));
    expect(find.widgetWithText(ChoiceChip, 'All terms'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Fundamentals'), findsOneWidget);
    expect(
      find.widgetWithText(ChoiceChip, 'Rights & ownership'),
      findsOneWidget,
    );
    expect(find.widgetWithText(ChoiceChip, 'Using & sharing'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Licensing'), findsOneWidget);
    expect(find.text('Simple definition'), findsNWidgets(30));
    expect(find.text('Real-world example'), findsNWidgets(30));
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byType(TextField), 'royalty');
    await tester.pumpAndSettle();
    expect(find.text('1 term'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('glossary-title-royalty')),
      findsOneWidget,
    );
    expect(
      find.textContaining('A payment made to a copyright owner'),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('glossary-title-copyright')),
      findsNothing,
    );

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('30 terms'), findsNWidgets(2));

    await tester.enterText(find.byType(TextField), 'zzzzzz');
    await tester.pumpAndSettle();
    expect(find.text('0 terms'), findsOneWidget);
    expect(find.text('No glossary terms found'), findsOneWidget);
    await _tapVisible(
      tester,
      find.widgetWithText(OutlinedButton, 'Clear filters'),
    );
    await tester.pumpAndSettle();
    expect(find.text('30 terms'), findsNWidgets(2));

    await _tapVisible(tester, find.widgetWithText(ChoiceChip, 'Licensing'));
    await tester.pumpAndSettle();
    expect(find.text('9 terms'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('glossary-title-royalty')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('glossary-title-copyright')),
      findsNothing,
    );

    await _tapVisible(
      tester,
      find.byKey(const ValueKey('glossary-related-royalty-copyright-owner')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Search match'), findsOneWidget);
    final ownerTitle = find.byKey(
      const ValueKey('glossary-title-copyright-owner'),
    );
    expect(ownerTitle, findsOneWidget);
    expect(ownerTitle.hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(ownerTitle).dy, lessThan(400));
    expect(find.text('30 terms'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('search opens a glossary-only term with highlight', (
    tester,
  ) async {
    await tester.pumpWidget(await _buildApp());

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'droit moral');
    await tester.pumpAndSettle();
    expect(find.text('1 result'), findsOneWidget);
    expect(find.text('Legal term'), findsOneWidget);
    await _tapVisible(tester, find.text('Moral rights'));

    expect(find.text('Legal glossary'), findsOneWidget);
    expect(find.text('Search match'), findsOneWidget);
    final title = find.byKey(const ValueKey('glossary-title-moral-rights'));
    expect(title, findsOneWidget);
    expect(title.hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(title).dy, lessThan(400));
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Search LICENSIA'), findsOneWidget);
    expect(find.text('1 result'), findsOneWidget);
  });

  testWidgets('legal glossary fits a narrow phone in Tamil', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final prefs = await SharedPreferences.getInstance();
    final locale = LocaleController(prefs);
    await locale.setLocale(const Locale('ta'));
    await tester.pumpWidget(
      LicensiaApp(
        authService: AuthService(prefs, iterations: 500),
        localeController: locale,
        assessmentService: AssessmentService(prefs),
        progressService: ProgressService(prefs),
      ),
    );

    final getStarted = find.text('தொடங்குங்கள்');
    await tester.ensureVisible(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(find.text('கற்க'));
    await tester.pumpAndSettle();

    expect(find.text('சட்டச் சொல் அகராதி'), findsOneWidget);
    await _tapVisible(tester, find.text('அகராதியைத் திற'));

    expect(
      find.text(
        'பதிப்புரிமை மற்றும் சட்டச் சொற்கள், எளிமையாக விளக்கப்பட்டுள்ளன',
      ),
      findsOneWidget,
    );
    expect(find.text('30 சொற்கள்'), findsNWidgets(2));
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byType(TextField), 'ராயல்டி');
    await tester.pumpAndSettle();
    expect(find.text('1 சொல்'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('glossary-title-royalty')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('தேடலை அழி'));
    await tester.pumpAndSettle();
    expect(find.text('30 சொற்கள்'), findsNWidgets(2));

    await _tapVisible(tester, find.widgetWithText(ChoiceChip, 'உரிமமிடல்'));
    await tester.pumpAndSettle();
    expect(find.text('9 சொற்கள்'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey('glossary-related-royalty-copyright-owner')),
    );
    await tester.pumpAndSettle();
    expect(find.text('தேடல் பொருத்தம்'), findsOneWidget);
    final ownerTitle = find.byKey(
      const ValueKey('glossary-title-copyright-owner'),
    );
    expect(ownerTitle, findsOneWidget);
    expect(ownerTitle.hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(ownerTitle).dy, lessThan(400));
    expect(tester.takeException(), isNull);
  });

  testWidgets('initial assessment builds a personalized learning path', (
    tester,
  ) async {
    await tester.pumpWidget(await _buildApp());

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    expect(find.text('Legal awareness check'), findsOneWidget);
    await tester.tap(find.text('Start assessment'));
    await tester.pumpAndSettle();

    Future<void> answer(String option) async {
      final finder = find.text(option);
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await answer('Only after you register it with a copyright office');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    await answer('Copyright infringement');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    await answer('CC0');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    await answer('Text, Audio, Software, Link');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    await answer('It has no views online');
    await tester.tap(find.text('See my results'));
    await tester.pumpAndSettle();

    expect(find.text('0 / 5'), findsOneWidget);
    expect(find.text('Beginner'), findsOneWidget);
    expect(find.text('Your personalized learning path'), findsOneWidget);
    expect(find.text('Copyright Basics'), findsOneWidget);
    expect(find.text('Public Domain'), findsOneWidget);
    expect(find.text('Learning modules'), findsOneWidget);
    expect(find.text('6 modules · 11 lessons'), findsOneWidget);
  });

  testWidgets('learn tab shows Intermediate for a score of 4', (tester) async {
    SharedPreferences.setMockInitialValues({
      AssessmentService.storageKey: jsonEncode({
        'score': 4,
        'total': 5,
        'incorrectTopics': ['publicDomain'],
        'completedAt': DateTime(2026).toIso8601String(),
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      await _buildApp(assessmentService: AssessmentService(prefs)),
    );

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    expect(find.text('4 / 5'), findsOneWidget);
    expect(find.text('Intermediate'), findsOneWidget);
    expect(find.text('Public Domain'), findsOneWidget);
    expect(find.text('Recommended'), findsOneWidget);
  });

  testWidgets('learn tab shows Advanced for a perfect score', (tester) async {
    SharedPreferences.setMockInitialValues({
      AssessmentService.storageKey: jsonEncode({
        'score': 5,
        'total': 5,
        'incorrectTopics': <String>[],
        'completedAt': DateTime(2026).toIso8601String(),
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      await _buildApp(assessmentService: AssessmentService(prefs)),
    );

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    expect(find.text('5 / 5'), findsOneWidget);
    expect(find.text('Advanced'), findsOneWidget);
    expect(
      find.textContaining('Review these topics to keep your knowledge fresh'),
      findsOneWidget,
    );
  });

  testWidgets('fresh dashboard shows stats, streak, score and check CTA', (
    tester,
  ) async {
    await tester.pumpWidget(await _buildApp());

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to LICENSIA'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Learning streak'), findsOneWidget);
    expect(find.text('Latest quiz score'), findsOneWidget);
    expect(find.text('0 / 5'), findsOneWidget);
    expect(find.text('0 days'), findsOneWidget);
    expect(find.text('Not taken yet'), findsOneWidget);
    expect(find.text('Take your legal awareness check'), findsOneWidget);
    expect(find.text('Start check'), findsOneWidget);

    await tester.ensureVisible(find.text('Start check'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start check'));
    await tester.pumpAndSettle();

    expect(find.text('Legal awareness check'), findsOneWidget);
    expect(find.text('Start assessment'), findsOneWidget);
  });

  testWidgets(
    'dashboard shows personalized progress, streak and quiz history',
    (tester) async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = DateTime(now.year, now.month, now.day - 1);
      final firstAttempt = _attempt(
        score: 0,
        incorrectTopics: [
          'copyrightBasics',
          'fairUse',
          'creativeCommons',
          'attribution',
          'publicDomain',
        ],
        completedAt: DateTime(2026, 12, 22),
      );
      final latestAttempt = _attempt(
        score: 3,
        incorrectTopics: ['fairUse', 'publicDomain'],
        completedAt: DateTime(2026, 12, 23),
      );

      SharedPreferences.setMockInitialValues({
        AssessmentService.storageKey: jsonEncode(latestAttempt),
        AssessmentService.historyKey: jsonEncode([firstAttempt, latestAttempt]),
        ProgressService.storageKey: jsonEncode({
          'completedTopics': ['fairUse'],
          'activeDates': [_dateKey(yesterday), _dateKey(today)],
        }),
      });
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        await _buildApp(
          assessmentService: AssessmentService(prefs),
          progressService: ProgressService(prefs),
        ),
      );

      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();

      expect(find.text('Your dashboard'), findsOneWidget);
      expect(find.text('1 / 5'), findsOneWidget);
      expect(find.text('2 days'), findsOneWidget);
      expect(find.text('Longest: 2 days'), findsOneWidget);
      expect(find.text('Intermediate'), findsWidgets);
      expect(find.text('3 / 5'), findsWidgets);
      expect(find.text('Best: 3 / 5'), findsOneWidget);
      expect(find.text('2 attempts'), findsOneWidget);
      expect(find.text('Recommended next'), findsOneWidget);
      expect(find.text('Public domain'), findsOneWidget);
      expect(find.text('Fair use'), findsNothing);
      expect(find.text('Quiz history'), findsOneWidget);
      expect(find.text('Attempt 2'), findsOneWidget);
      expect(find.text('Attempt 1'), findsOneWidget);
    },
  );

  testWidgets('marking a topic reviewed updates dashboard progress', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      AssessmentService.storageKey: jsonEncode(
        _attempt(
          score: 4,
          incorrectTopics: ['publicDomain'],
          completedAt: DateTime(2026, 12, 24),
        ),
      ),
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      await _buildApp(
        assessmentService: AssessmentService(prefs),
        progressService: ProgressService(prefs),
      ),
    );

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Your dashboard'), findsOneWidget);
    expect(find.text('0 / 5'), findsOneWidget);
    expect(find.text('Public domain'), findsOneWidget);

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    // The recommended Public Domain module is listed first; the other four
    // assessment modules keep their review toggle too.
    final markButtons = find.byTooltip('Mark as reviewed');
    expect(markButtons, findsNWidgets(5));
    await tester.ensureVisible(markButtons.first);
    await tester.pumpAndSettle();
    await tester.tap(markButtons.first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Reviewed'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Your dashboard'), findsOneWidget);
    expect(find.text('1 / 5'), findsOneWidget);
    expect(find.text('Public domain'), findsNothing);
    expect(find.text('Copyright basics'), findsOneWidget);
  });

  testWidgets('completing every lesson in a module updates topic progress', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      AssessmentService.storageKey: jsonEncode(
        _attempt(
          score: 4,
          incorrectTopics: ['publicDomain'],
          completedAt: DateTime(2026, 12, 24),
        ),
      ),
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      await _buildApp(
        assessmentService: AssessmentService(prefs),
        progressService: ProgressService(prefs),
      ),
    );

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    expect(find.text('Learning modules'), findsOneWidget);
    expect(find.text('6 modules · 11 lessons'), findsOneWidget);
    expect(find.text('Recommended'), findsOneWidget);

    final firstLesson = find.text('How Works Enter the Public Domain');
    await tester.ensureVisible(firstLesson);
    await tester.pumpAndSettle();
    await tester.tap(firstLesson);
    await tester.pumpAndSettle();

    expect(find.text('Lesson 9 of 11'), findsOneWidget);
    expect(find.text('How Works Enter the Public Domain'), findsOneWidget);
    final completeButton = find.text('Mark lesson complete');
    await tester.ensureVisible(completeButton);
    await tester.pumpAndSettle();
    await tester.tap(completeButton);
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(OutlinedButton, 'Lesson completed'),
      findsOneWidget,
    );

    final nextLesson = find.text('Next lesson');
    await tester.ensureVisible(nextLesson);
    await tester.pumpAndSettle();
    await tester.tap(nextLesson);
    await tester.pumpAndSettle();

    expect(find.text('Lesson 10 of 11'), findsOneWidget);
    expect(find.text('Finding and Using Public Domain Works'), findsOneWidget);
    final secondComplete = find.text('Mark lesson complete');
    await tester.ensureVisible(secondComplete);
    await tester.pumpAndSettle();
    await tester.tap(secondComplete);
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Public Domain'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Public Domain'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('2 of 2 lessons complete'), findsOneWidget);
    expect(find.text('Module complete'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Your dashboard'), findsOneWidget);
    expect(find.text('1 / 5'), findsOneWidget);
    expect(find.text('2 of 11 lessons completed'), findsOneWidget);
    expect(find.text('Public domain'), findsNothing);
    expect(find.text('Copyright basics'), findsOneWidget);
  });

  testWidgets('copyright basics guide shows definitions and real examples', (
    tester,
  ) async {
    await tester.pumpWidget(await _buildApp());

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    expect(find.text('Copyright basics made simple'), findsOneWidget);
    final openGuide = find.text('Open quick guide');
    await tester.ensureVisible(openGuide);
    await tester.pumpAndSettle();
    await tester.tap(openGuide);
    await tester.pumpAndSettle();

    expect(find.text('Copyright basics, simply explained'), findsOneWidget);
    expect(find.text('Four simple rules'), findsOneWidget);
    expect(find.text('Simple definitions'), findsOneWidget);
    expect(find.text('12 terms'), findsOneWidget);
    expect(find.text('SIMPLE DEFINITION'), findsNWidgets(12));
    expect(find.text('Real-world example'), findsNWidgets(12));
    expect(find.text('Copyright'), findsOneWidget);
    expect(
      find.textContaining('When Anika writes and records an original song'),
      findsOneWidget,
    );

    final creativeCommons = find.text('Creative Commons licence');
    await tester.ensureVisible(creativeCommons);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('A teacher shares a worksheet under CC BY-NC-SA'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    final startLesson = find.text('Start lesson 1');
    await tester.ensureVisible(startLesson);
    await tester.pumpAndSettle();
    await tester.tap(startLesson);
    await tester.pumpAndSettle();

    expect(find.text('Lesson 1 of 11'), findsOneWidget);
    expect(find.text('What Copyright Protects'), findsOneWidget);
  });

  testWidgets('copyright basics guide fits a narrow phone in Tamil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      AssessmentService.storageKey: jsonEncode(
        _attempt(
          score: 4,
          incorrectTopics: ['publicDomain'],
          completedAt: DateTime(2026, 12, 24),
        ),
      ),
    });
    final prefs = await SharedPreferences.getInstance();
    final locale = LocaleController(prefs);
    await locale.setLocale(const Locale('ta'));
    await tester.pumpWidget(
      LicensiaApp(
        authService: AuthService(prefs, iterations: 500),
        localeController: locale,
        assessmentService: AssessmentService(prefs),
        progressService: ProgressService(prefs),
      ),
    );

    final getStarted = find.text('தொடங்குங்கள்');
    await tester.ensureVisible(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(find.text('கற்க'));
    await tester.pumpAndSettle();

    expect(find.text('பதிப்புரிமை அடிப்படைகள் எளிமையாக'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final openGuide = find.text('விரைவு வழிகாட்டியைத் திற');
    await tester.ensureVisible(openGuide);
    await tester.pumpAndSettle();
    await tester.tap(openGuide);
    await tester.pumpAndSettle();

    expect(
      find.text('பதிப்புரிமை அடிப்படைகள், எளிமையாக விளக்கப்பட்டவை'),
      findsOneWidget,
    );
    expect(find.text('எளிய விளக்கங்கள்'), findsOneWidget);
    expect(find.text('12 சொற்கள்'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final list = find.byType(ListView).first;
    await tester.drag(list, const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.drag(list, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('creative commons guide compares six licences with examples', (
    tester,
  ) async {
    await tester.pumpWidget(await _buildApp());

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    expect(find.text('Compare all six CC licences'), findsOneWidget);
    final openGuide = find.text('Compare licences');
    await tester.ensureVisible(openGuide);
    await tester.pumpAndSettle();
    await tester.tap(openGuide);
    await tester.pumpAndSettle();

    expect(
      find.text('Six Creative Commons licences, compared'),
      findsOneWidget,
    );
    expect(find.text('The four building blocks'), findsOneWidget);
    expect(find.text('Attribution'), findsOneWidget);
    expect(find.text('NonCommercial'), findsOneWidget);
    expect(find.text('NoDerivatives'), findsOneWidget);
    expect(find.text('ShareAlike'), findsWidgets);

    final comparison = find.text('Compare all six at a glance');
    await tester.ensureVisible(comparison);
    await tester.pumpAndSettle();
    expect(find.text('Licence'), findsOneWidget);
    expect(find.text('Commercial use'), findsOneWidget);
    expect(find.text('Adaptations'), findsOneWidget);
    expect(find.text('Credit'), findsWidgets);

    final mostRestrictive = find.text(
      'Creative Commons Attribution-NonCommercial-NoDerivatives',
    );
    await tester.ensureVisible(mostRestrictive);
    await tester.pumpAndSettle();
    expect(find.text('The six licences in detail'), findsOneWidget);
    expect(find.text('Practical example'), findsNWidgets(6));
    expect(
      find.textContaining('A poet shares a poem under CC BY-NC-ND'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    final cc0 = find.text('CC0 is not one of the six licences');
    await tester.ensureVisible(cc0);
    await tester.pumpAndSettle();
    expect(find.text('Best for'), findsNWidgets(6));
    expect(find.text('Remember'), findsNWidgets(6));
    expect(tester.takeException(), isNull);

    final openModule = find.text('Open Creative Commons module');
    await tester.ensureVisible(openModule);
    await tester.pumpAndSettle();
    await tester.tap(openModule);
    await tester.pumpAndSettle();

    expect(find.text('Lesson 5 of 11'), findsOneWidget);
    expect(find.text('The CC License Building Blocks'), findsOneWidget);
  });

  testWidgets('creative commons guide fits a narrow phone in Tamil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      AssessmentService.storageKey: jsonEncode(
        _attempt(
          score: 4,
          incorrectTopics: ['publicDomain'],
          completedAt: DateTime(2026, 12, 24),
        ),
      ),
    });
    final prefs = await SharedPreferences.getInstance();
    final locale = LocaleController(prefs);
    await locale.setLocale(const Locale('ta'));
    await tester.pumpWidget(
      LicensiaApp(
        authService: AuthService(prefs, iterations: 500),
        localeController: locale,
        assessmentService: AssessmentService(prefs),
        progressService: ProgressService(prefs),
      ),
    );

    final getStarted = find.text('தொடங்குங்கள்');
    await tester.ensureVisible(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(find.text('கற்க'));
    await tester.pumpAndSettle();

    expect(find.text('ஆறு CC உரிமங்களையும் ஒப்பிடுங்கள்'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final openGuide = find.text('உரிமங்களை ஒப்பிடு');
    await tester.ensureVisible(openGuide);
    await tester.pumpAndSettle();
    await tester.tap(openGuide);
    await tester.pumpAndSettle();

    expect(
      find.text('ஆறு கிரியேட்டிவ் காமன்ஸ் உரிமங்கள், ஒப்பிட்டுப் பாருங்கள்'),
      findsOneWidget,
    );
    expect(find.text('நான்கு அடிப்படைக் கூறுகள்'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final list = find.byType(ListView).first;
    for (var i = 0; i < 4; i++) {
      await tester.drag(list, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    expect(find.text('ஆறு உரிமங்களின் விரிவான விளக்கம்'), findsOneWidget);

    final details = find.text('ஆறு உரிமங்களின் விரிவான விளக்கம்');
    await tester.ensureVisible(details);
    await tester.pumpAndSettle();
    for (var i = 0; i < 4; i++) {
      await tester.drag(list, const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('cc0 and public domain guide shows sections and comparisons', (
    tester,
  ) async {
    await tester.pumpWidget(await _buildApp());

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    expect(find.text('CC0 and public domain guide'), findsOneWidget);
    final openGuide = find.text('Read the guide');
    await tester.ensureVisible(openGuide);
    await tester.pumpAndSettle();
    await tester.tap(openGuide);
    await tester.pumpAndSettle();

    expect(find.text('CC0 and public domain, in detail'), findsOneWidget);
    expect(find.text('CC0 in detail'), findsOneWidget);
    expect(find.text('Public domain in detail'), findsOneWidget);
    expect(find.text('4 sections'), findsNWidgets(2));
    expect(find.text('What CC0 is'), findsOneWidget);
    expect(
      find.text('Checking if a work is in the public domain'),
      findsOneWidget,
    );
    expect(find.text('Key points'), findsNWidgets(8));
    expect(find.text('Example'), findsNWidgets(8));
    expect(
      find.textContaining('A photographer uploads a high-resolution photo'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    final compare = find.text('CC0 vs public domain at a glance');
    await tester.ensureVisible(compare);
    await tester.pumpAndSettle();
    expect(find.text('Aspect'), findsOneWidget);
    expect(
      find.text('Both are free to use, but for different reasons.'),
      findsOneWidget,
    );
    expect(find.text('What it is'), findsOneWidget);
    expect(
      find.textContaining(
        'A voluntary legal dedication that removes copyright.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    final pdModule = find.text('Open Public Domain module');
    await tester.ensureVisible(pdModule);
    await tester.pumpAndSettle();
    expect(find.text('Open Sharing Your Work module'), findsOneWidget);
    await tester.tap(pdModule);
    await tester.pumpAndSettle();
    expect(find.text('Lesson 9 of 11'), findsOneWidget);
    expect(find.text('How Works Enter the Public Domain'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    final sharing = find.text('Open Sharing Your Work module');
    await tester.ensureVisible(sharing);
    await tester.pumpAndSettle();
    await tester.tap(sharing);
    await tester.pumpAndSettle();
    expect(find.text('Lesson 11 of 11'), findsOneWidget);
    expect(
      find.text('Sharing Your Own Work with Open Licences'),
      findsOneWidget,
    );
  });

  testWidgets('cc0 and public domain guide fits a narrow phone in Tamil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      AssessmentService.storageKey: jsonEncode(
        _attempt(
          score: 4,
          incorrectTopics: ['publicDomain'],
          completedAt: DateTime(2026, 12, 24),
        ),
      ),
    });
    final prefs = await SharedPreferences.getInstance();
    final locale = LocaleController(prefs);
    await locale.setLocale(const Locale('ta'));
    await tester.pumpWidget(
      LicensiaApp(
        authService: AuthService(prefs, iterations: 500),
        localeController: locale,
        assessmentService: AssessmentService(prefs),
        progressService: ProgressService(prefs),
      ),
    );

    final getStarted = find.text('தொடங்குங்கள்');
    await tester.ensureVisible(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(find.text('கற்க'));
    await tester.pumpAndSettle();

    expect(find.text('CC0 மற்றும் பொது உரிமை வழிகாட்டி'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final openGuide = find.text('வழிகாட்டியைப் படியுங்கள்');
    await tester.ensureVisible(openGuide);
    await tester.pumpAndSettle();
    await tester.tap(openGuide);
    await tester.pumpAndSettle();

    expect(find.text('CC0 மற்றும் பொது உரிமை, விரிவாக'), findsOneWidget);
    expect(find.text('CC0 விரிவாக'), findsOneWidget);
    expect(find.text('4 பகுதிகள்'), findsNWidgets(2));
    expect(tester.takeException(), isNull);

    final compare = find.text('CC0 vs பொது உரிமை — ஒரே பார்வையில்');
    await tester.ensureVisible(compare);
    await tester.pumpAndSettle();
    expect(find.text('இது என்ன'), findsOneWidget);
    expect(find.text('வணிகப் பயன்பாடும் மாற்றியமைப்பும்'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final openPd = find.text('பொது உரிமைத் தொகுதியைத் திற');
    await tester.ensureVisible(openPd);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(openPd);
    await tester.pumpAndSettle();
    expect(find.text('பாடம் 9 / 11'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tasl attribution guide shows the formula and worked example', (
    tester,
  ) async {
    await tester.pumpWidget(await _buildApp());

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    expect(find.text('TASL attribution guide'), findsOneWidget);
    final openGuide = find.text('Open TASL guide');
    await tester.ensureVisible(openGuide);
    await tester.pumpAndSettle();
    await tester.tap(openGuide);
    await tester.pumpAndSettle();

    expect(find.text('Give credit with TASL'), findsOneWidget);
    expect(find.text('What TASL stands for'), findsOneWidget);
    expect(find.text('What is the work called?'), findsOneWidget);
    expect(find.text('Who created the work?'), findsOneWidget);
    expect(find.text('Where did you find the work?'), findsOneWidget);
    expect(find.text('What may others do with it?'), findsOneWidget);
    expect(find.text('Example'), findsNWidgets(4));
    expect(
      find.textContaining('Put titles in quotation marks'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    expect(find.text('Worked example'), findsOneWidget);
    expect(
      find.text('See how one photo is credited, piece by piece.'),
      findsOneWidget,
    );
    expect(find.text('BREAKING IT DOWN'), findsOneWidget);
    expect(find.text('COMPLETE CREDIT LINE'), findsOneWidget);
    expect(
      find.textContaining('Changes: cropped and colour-adjusted'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    final adaptedTemplate = find.text('Adapted or remixed work');
    await tester.ensureVisible(adaptedTemplate);
    await tester.pumpAndSettle();
    expect(find.text('Templates you can copy'), findsOneWidget);
    expect(
      find.textContaining('Adapted from “Title” by Author'),
      findsOneWidget,
    );

    final mistakes = find.text('Common mistakes to avoid');
    await tester.ensureVisible(mistakes);
    await tester.pumpAndSettle();
    expect(find.textContaining('“Photo: Internet”'), findsOneWidget);
    expect(find.text('AVOID'), findsNWidgets(4));
    expect(find.text('BETTER'), findsNWidgets(4));
    expect(tester.takeException(), isNull);

    final openModule = find.text('Open Giving Credit module');
    await tester.ensureVisible(openModule);
    await tester.pumpAndSettle();
    await tester.tap(openModule);
    await tester.pumpAndSettle();
    expect(find.text('Lesson 7 of 11'), findsOneWidget);
    expect(find.text('The TASL Attribution Formula'), findsOneWidget);
  });

  testWidgets('tasl attribution guide fits a narrow phone in Tamil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      AssessmentService.storageKey: jsonEncode(
        _attempt(
          score: 4,
          incorrectTopics: ['attribution'],
          completedAt: DateTime(2026, 12, 24),
        ),
      ),
    });
    final prefs = await SharedPreferences.getInstance();
    final locale = LocaleController(prefs);
    await locale.setLocale(const Locale('ta'));
    await tester.pumpWidget(
      LicensiaApp(
        authService: AuthService(prefs, iterations: 500),
        localeController: locale,
        assessmentService: AssessmentService(prefs),
        progressService: ProgressService(prefs),
      ),
    );

    final getStarted = find.text('தொடங்குங்கள்');
    await tester.ensureVisible(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(find.text('கற்க'));
    await tester.pumpAndSettle();

    expect(find.text('TASL நன்றி வழிகாட்டி'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final openGuide = find.text('TASL வழிகாட்டியைத் திற');
    await tester.ensureVisible(openGuide);
    await tester.pumpAndSettle();
    await tester.tap(openGuide);
    await tester.pumpAndSettle();

    expect(find.text('TASL-உடன் நன்றி கூறுங்கள்'), findsOneWidget);
    expect(find.text('TASL-இன் பொருள்'), findsOneWidget);
    expect(find.text('படைப்பின் பெயர் என்ன?'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final worked = find.text('விளக்க எடுத்துக்காட்டு');
    await tester.ensureVisible(worked);
    await tester.pumpAndSettle();
    expect(find.text('முழுமையான நன்றி வரி'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final openModule = find.text('நன்றி கூறுதல் தொகுதியைத் திற');
    await tester.ensureVisible(openModule);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(openModule);
    await tester.pumpAndSettle();
    expect(find.text('பாடம் 7 / 11'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('practice quiz gives instant feedback and tracks the score', (
    tester,
  ) async {
    await tester.pumpWidget(await _buildApp());

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    expect(find.text('Practice quizzes'), findsOneWidget);
    final startQuiz = find.text('Start a quiz');
    await tester.ensureVisible(startQuiz);
    await tester.pumpAndSettle();
    await tester.tap(startQuiz);
    await tester.pumpAndSettle();

    expect(find.text('Test what you have learned'), findsOneWidget);
    expect(find.text('4 questions'), findsNWidgets(6));

    await tester.tap(find.text('Start quiz').first);
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 4'), findsOneWidget);
    expect(
      find.text('When does copyright usually start for an original work?'),
      findsOneWidget,
    );

    // Correct answer on question 1.
    await tester.tap(
      find.text('Automatically when it is fixed in a tangible form'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
    expect(
      find.textContaining('Copyright arises automatically once original'),
      findsOneWidget,
    );

    final next = find.text('Next question');
    await tester.ensureVisible(next);
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();

    // Wrong answer on question 2.
    await tester.tap(find.text('The idea for a new app'));
    await tester.pumpAndSettle();
    expect(find.text('Not quite'), findsOneWidget);
    expect(
      find.text('Correct answer: C. The exact wording of a poem'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Copyright protects the way an idea is expressed'),
      findsOneWidget,
    );

    await tester.ensureVisible(next);
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();

    // Correct answers on questions 3 and 4.
    await tester.tap(
      find.text(
        'It is copyright infringement because public performance needs '
        'permission',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);

    await tester.ensureVisible(next);
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();

    await tester.tap(
      find.text(
        'In many countries it lasts the creator’s lifetime plus 70 years, '
        'but rules vary',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);

    final seeResults = find.text('See results');
    await tester.ensureVisible(seeResults);
    await tester.pumpAndSettle();
    await tester.tap(seeResults);
    await tester.pumpAndSettle();

    expect(find.text('Quiz complete'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('3 / 4 correct'), findsOneWidget);
    expect(
      find.text('Good work — review the explanations to improve.'),
      findsOneWidget,
    );
    expect(find.text('Review your answers'), findsOneWidget);
    expect(find.text('CORRECT ANSWER'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final tryAgain = find.text('Try again');
    await tester.ensureVisible(tryAgain);
    await tester.pumpAndSettle();
    await tester.tap(tryAgain);
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 4'), findsOneWidget);
  });

  testWidgets('practice quiz fits a narrow phone in Tamil', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final locale = LocaleController(prefs);
    await locale.setLocale(const Locale('ta'));
    await tester.pumpWidget(
      LicensiaApp(
        authService: AuthService(prefs, iterations: 500),
        localeController: locale,
        assessmentService: AssessmentService(prefs),
        progressService: ProgressService(prefs),
      ),
    );

    final getStarted = find.text('தொடங்குங்கள்');
    await tester.ensureVisible(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(find.text('கற்க'));
    await tester.pumpAndSettle();

    expect(find.text('பயிற்சி வினாடி வினாக்கள்'), findsOneWidget);
    final startQuiz = find.text('வினாடி வினாவைத் தொடங்குங்கள்');
    await tester.ensureVisible(startQuiz);
    await tester.pumpAndSettle();
    await tester.tap(startQuiz);
    await tester.pumpAndSettle();

    expect(find.text('கற்றதைச் சோதியுங்கள்'), findsOneWidget);
    final start = find.text('வினாடியைத் தொடங்கு').first;
    await tester.ensureVisible(start);
    await tester.pumpAndSettle();
    await tester.tap(start);
    await tester.pumpAndSettle();

    expect(find.text('வினா 1 / 4'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('உறுதியான வடிவில் சேமிக்கப்பட்டவுடன் தானாகவே'));
    await tester.pumpAndSettle();
    expect(find.text('சரி!'), findsOneWidget);
    expect(
      find.textContaining('அசல் வெளிப்பாடு உறுதியான வடிவில்'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    final next = find.text('அடுத்த வினா');
    await tester.ensureVisible(next);
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('வினா 2 / 4'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('practice quiz saves score and recommends weak topics', (
    tester,
  ) async {
    await tester.pumpWidget(await _buildApp());

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Start a quiz'));
    expect(find.text('Not attempted yet'), findsNWidgets(6));
    expect(find.text('Your weak topics'), findsNothing);

    await _tapVisible(tester, find.text('Start quiz').first);
    final quiz = kQuizzes.first;
    await _completeQuiz(tester, quiz, 'en', wrongIndexes: {1});

    expect(find.text('Quiz complete'), findsOneWidget);
    expect(find.text('3 / 4 correct'), findsOneWidget);
    expect(find.text('Topic to review'), findsOneWidget);
    expect(
      find.text(
        'You missed 1 of 4 answers. Review the lesson, then try the quiz '
        'again.',
      ),
      findsOneWidget,
    );
    expect(find.text('Review lesson'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapVisible(tester, find.text('Review lesson'));
    expect(find.text('Lesson 1 of 11'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Back to quizzes'));
    expect(find.text('Your weak topics'), findsOneWidget);
    expect(
      find.text(
        'These topics had missed answers in your latest quizzes. Retake a '
        'quiz to strengthen them.',
      ),
      findsOneWidget,
    );
    expect(find.text('3 / 4 correct · 75%'), findsOneWidget);
    expect(find.text('Retake quiz'), findsOneWidget);
    expect(find.text('Best: 3 / 4'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Needs review'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Your weak topics'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Your weak topics'), findsOneWidget);
    expect(
      find.text('Based on your latest quiz scores. Review these topics first.'),
      findsOneWidget,
    );
    expect(find.text('3 / 4 correct · 75%'), findsOneWidget);
    expect(find.text('Retake quiz'), findsOneWidget);
    expect(find.text('Review lessons'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('weak-topic recommendations fit a narrow phone in Tamil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final locale = LocaleController(prefs);
    await locale.setLocale(const Locale('ta'));
    await tester.pumpWidget(
      LicensiaApp(
        authService: AuthService(prefs, iterations: 500),
        localeController: locale,
        assessmentService: AssessmentService(prefs),
        progressService: ProgressService(prefs),
      ),
    );

    final getStarted = find.text('தொடங்குங்கள்');
    await tester.ensureVisible(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(find.text('கற்க'));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('வினாடி வினாவைத் தொடங்குங்கள்'));
    final start = find.text('வினாடியைத் தொடங்கு').first;
    await tester.ensureVisible(start);
    await tester.pumpAndSettle();
    await tester.tap(start);
    await tester.pumpAndSettle();

    await _completeQuiz(tester, kQuizzes.first, 'ta', wrongIndexes: {1});

    expect(find.text('மீள்பார்வை செய்ய வேண்டிய தலைப்பு'), findsOneWidget);
    expect(
      find.text(
        '4-இல் 1 விடைகளைத் தவறவிட்டீர்கள். பாடத்தைப் பார்த்து, பின்னர் '
        'வினாடியை மீண்டும் முயலுங்கள்.',
      ),
      findsOneWidget,
    );
    expect(find.text('பாடத்தை மீள்பார்வை செய்'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapVisible(tester, find.text('வினாடிகளுக்குத் திரும்பு'));
    expect(find.text('உங்கள் பலவீனமான தலைப்புகள்'), findsOneWidget);
    expect(find.text('வினாடியை மீண்டும் எடு'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'completion certificate can be viewed, personalised and verified',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final clipboardCalls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            clipboardCalls.add(call);
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );
      final prefs = await SharedPreferences.getInstance();
      final assessment = AssessmentService(prefs);
      await tester.pumpWidget(await _buildApp(assessmentService: assessment));

      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      await _tapVisible(tester, find.text('Open certification path'));
      await _tapVisible(tester, find.text('Start assessment'));

      final beginner = certificationAssessmentFor(CertificationLevel.beginner);
      await _completeCertification(tester, beginner, 'en');
      final certificate = assessment.certificateFor(
        CertificationLevel.beginner,
      )!;
      final code = certificate.verificationCode;
      expect(code, startsWith('LIC-'));
      expect(find.text('Verification code: $code'), findsOneWidget);
      expect(find.text('View certificate'), findsOneWidget);

      await _tapVisible(tester, find.text('View certificate'));
      expect(find.text('Certificate of Completion'), findsNWidgets(2));
      expect(find.text('LICENSIA Learner'), findsOneWidget);
      expect(find.text(code), findsOneWidget);
      expect(find.text('BEGINNER CERTIFICATION'), findsNothing);
      expect(find.text('Beginner certification'), findsOneWidget);
      expect(find.text('Assessment score: 5 / 5 (100%)'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await _tapVisible(tester, find.text('Copy code'));
      expect(find.text('Verification code copied'), findsOneWidget);
      expect(
        clipboardCalls.any(
          (call) =>
              call.method == 'Clipboard.setData' &&
              (call.arguments as Map)['text'] == code,
        ),
        isTrue,
      );

      await _tapVisible(tester, find.text('Edit name'));
      await tester.enterText(find.byType(TextFormField), 'Asha Rao');
      await tester.tap(find.text('Save name'));
      await tester.pumpAndSettle();
      expect(find.text('Asha Rao'), findsOneWidget);
      expect(find.text('Certificate name updated'), findsOneWidget);
      expect(
        assessment.certificateFor(CertificationLevel.beginner)?.holderName,
        'Asha Rao',
      );
      expect(find.text(code), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Verification code: $code'), findsOneWidget);
      await _tapVisible(tester, find.text('Back to certification path'));
      expect(find.text('Verification code: $code'), findsOneWidget);
      expect(find.text('View certificate'), findsOneWidget);
      expect(find.text('Retake'), findsOneWidget);

      await _tapVisible(tester, find.text('Verify a code'));
      expect(find.text('Verify a certificate'), findsNWidgets(2));
      final messyCode = code.toLowerCase().replaceAll('-', ' ');
      await tester.enterText(find.byType(TextField), messyCode);
      await tester.pump();
      await _tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Verify certificate'),
      );
      expect(find.text('Certificate verified'), findsOneWidget);
      expect(find.text('Asha Rao'), findsOneWidget);
      expect(find.text('Beginner certification'), findsOneWidget);
      expect(find.text(code), findsOneWidget);

      await _tapVisible(tester, find.text('View certificate'));
      expect(find.text('Certificate of Completion'), findsNWidgets(2));
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'LIC-AAAA-BBBB-CCCC');
      await tester.pump();
      await _tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Verify certificate'),
      );
      expect(find.text('Certificate not found'), findsOneWidget);
      expect(find.text('Certificate verified'), findsNothing);
      expect(find.text('Asha Rao'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('completion certificate fits a narrow phone in Tamil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final locale = LocaleController(prefs);
    await locale.setLocale(const Locale('ta'));
    final assessment = AssessmentService(prefs);
    await tester.pumpWidget(
      LicensiaApp(
        authService: AuthService(prefs, iterations: 500),
        localeController: locale,
        assessmentService: assessment,
        progressService: ProgressService(prefs),
      ),
    );

    final getStarted = find.text('தொடங்குங்கள்');
    await tester.ensureVisible(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(find.text('கற்க'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('சான்றிதழ் பாதையைத் திற'));
    await _tapVisible(tester, find.text('மதிப்பீட்டைத் தொடங்கு'));

    final beginner = certificationAssessmentFor(CertificationLevel.beginner);
    await _completeCertification(tester, beginner, 'ta');
    final code = assessment
        .certificateFor(CertificationLevel.beginner)!
        .verificationCode;
    expect(find.text('சான்றிதழ் கிடைத்தது'), findsOneWidget);
    expect(find.text('சரிபார்ப்புக் குறியீடு: $code'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapVisible(tester, find.text('சான்றிதழைப் பார்'));
    expect(find.text('நிறைவுச் சான்றிதழ்'), findsWidgets);
    expect(find.text('LICENSIA கற்பவர்'), findsOneWidget);
    expect(find.text(code), findsOneWidget);
    expect(find.text('சரிபார்ப்புக் குறியீடு'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapVisible(tester, find.text('பெயரை மாற்று'));
    await tester.enterText(find.byType(TextFormField), 'அமுதா');
    await tester.tap(find.text('பெயரைச் சேமி'));
    await tester.pumpAndSettle();
    expect(find.text('அமுதா'), findsOneWidget);
    expect(find.text(code), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('சான்றிதழ் பாதைக்குத் திரும்பு'));
    expect(find.text('சரிபார்ப்புக் குறியீடு: $code'), findsOneWidget);

    await _tapVisible(tester, find.text('குறியீட்டைச் சரிபார்'));
    await tester.enterText(find.byType(TextField), code);
    await tester.pump();
    await _tapVisible(
      tester,
      find.widgetWithText(FilledButton, 'சான்றிதழைச் சரிபார்'),
    );
    expect(find.text('சான்றிதழ் சரிபார்க்கப்பட்டது'), findsOneWidget);
    expect(find.text('அமுதா'), findsOneWidget);
    expect(find.text(code), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('certification path unlocks three levels and awards badges', (
    tester,
  ) async {
    await tester.pumpWidget(await _buildApp());

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Certifications'), findsOneWidget);
    expect(find.text('0 of 3 certifications earned'), findsOneWidget);
    await _tapVisible(tester, find.text('Open certification path'));

    expect(find.text('Earn your LICENSIA certifications'), findsOneWidget);
    expect(find.text('Beginner certification'), findsOneWidget);
    expect(find.text('Intermediate certification'), findsOneWidget);
    expect(find.text('Final certification'), findsOneWidget);
    expect(
      find.textContaining('Pass the Intermediate to unlock'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Pass the Final certification to unlock'),
      findsOneWidget,
    );
    expect(find.text('Start assessment'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapVisible(tester, find.text('Start assessment'));
    expect(find.text('Question 1 of 5'), findsOneWidget);
    expect(find.text('Pass mark: 4 / 5'), findsOneWidget);
    expect(
      find.text(
        'A photographer takes an original photo and posts it online. When '
        'does copyright protect the photo?',
      ),
      findsOneWidget,
    );

    final beginner = certificationAssessmentFor(CertificationLevel.beginner);
    await _completeCertification(tester, beginner, 'en', wrongCount: 2);

    expect(find.text('Not passed yet'), findsOneWidget);
    expect(find.text('60%'), findsOneWidget);
    expect(find.text('3 / 5 correct'), findsOneWidget);
    expect(
      find.text(
        'You need 4 of 5 correct to pass. Review the explanations and try '
        'again.',
      ),
      findsOneWidget,
    );
    expect(find.text('CORRECT ANSWER'), findsNWidgets(2));
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Certificate earned'), findsNothing);
    expect(tester.takeException(), isNull);

    await _tapVisible(tester, find.text('Try again'));
    expect(find.text('Question 1 of 5'), findsOneWidget);
    await _completeCertification(tester, beginner, 'en');

    expect(find.text('Assessment passed!'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('5 / 5 correct'), findsOneWidget);
    expect(find.text('Certificate earned'), findsOneWidget);
    expect(
      find.textContaining(
        'Well done — certification earned: Beginner certification.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await _tapVisible(
      tester,
      find.text('Continue: Intermediate certification'),
    );
    expect(find.text('Question 1 of 6'), findsOneWidget);

    final intermediate = certificationAssessmentFor(
      CertificationLevel.intermediate,
    );
    await _completeCertification(tester, intermediate, 'en');
    expect(find.text('6 / 6 correct'), findsOneWidget);

    await _tapVisible(tester, find.text('Continue: Final certification'));
    expect(find.text('Question 1 of 10'), findsOneWidget);

    final finalAssessment = certificationAssessmentFor(
      CertificationLevel.finalCertification,
    );
    await _completeCertification(tester, finalAssessment, 'en');
    expect(find.text('10 / 10 correct'), findsOneWidget);
    expect(
      find.text('Final certification earned — you completed the full path!'),
      findsOneWidget,
    );
    expect(find.textContaining('Continue:'), findsNothing);
    expect(tester.takeException(), isNull);

    await _tapVisible(tester, find.text('Back to certification path'));
    expect(find.text('3 of 3 certifications earned'), findsOneWidget);
    expect(find.text('Certified'), findsNWidgets(3));
    expect(find.text('Retake'), findsNWidgets(3));
    expect(find.text('Locked'), findsNothing);
    expect(find.textContaining('unlock this assessment'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('certification path fits a narrow phone in Tamil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final locale = LocaleController(prefs);
    await locale.setLocale(const Locale('ta'));
    await tester.pumpWidget(
      LicensiaApp(
        authService: AuthService(prefs, iterations: 500),
        localeController: locale,
        assessmentService: AssessmentService(prefs),
        progressService: ProgressService(prefs),
      ),
    );

    final getStarted = find.text('தொடங்குங்கள்');
    await tester.ensureVisible(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(find.text('கற்க'));
    await tester.pumpAndSettle();

    expect(find.text('சான்றிதழ் மதிப்பீடுகள்'), findsOneWidget);
    await _tapVisible(tester, find.text('சான்றிதழ் பாதையைத் திற'));

    expect(
      find.text('உங்கள் LICENSIA சான்றிதழ்களைப் பெறுங்கள்'),
      findsOneWidget,
    );
    expect(find.text('3 சான்றிதழ்களில் 0 பெற்றுவிட்டீர்கள்'), findsOneWidget);
    expect(find.text('தொடக்கநிலைச் சான்றிதழ்'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapVisible(tester, find.text('மதிப்பீட்டைத் தொடங்கு'));
    expect(find.text('வினா 1 / 5'), findsOneWidget);
    expect(find.text('தேர்ச்சி மதிப்பெண்: 4 / 5'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final beginner = certificationAssessmentFor(CertificationLevel.beginner);
    await _completeCertification(tester, beginner, 'ta');

    expect(find.text('மதிப்பீட்டில் தேர்ச்சி!'), findsOneWidget);
    expect(find.text('5-இல் 5 சரி'), findsOneWidget);
    expect(find.text('சான்றிதழ் கிடைத்தது'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapVisible(tester, find.text('சான்றிதழ் பாதைக்குத் திரும்பு'));
    expect(find.text('3 சான்றிதழ்களில் 1 பெற்றுவிட்டீர்கள்'), findsOneWidget);
    expect(find.text('சான்றளிக்கப்பட்டது'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('lesson reader fits a narrow phone with Tamil content', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      AssessmentService.storageKey: jsonEncode(
        _attempt(
          score: 4,
          incorrectTopics: ['publicDomain'],
          completedAt: DateTime(2026, 12, 24),
        ),
      ),
    });
    final prefs = await SharedPreferences.getInstance();
    final locale = LocaleController(prefs);
    await locale.setLocale(const Locale('ta'));
    await tester.pumpWidget(
      LicensiaApp(
        authService: AuthService(prefs, iterations: 500),
        localeController: locale,
        assessmentService: AssessmentService(prefs),
        progressService: ProgressService(prefs),
      ),
    );

    final getStarted = find.text('தொடங்குங்கள்');
    await tester.ensureVisible(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(find.text('கற்க'));
    await tester.pumpAndSettle();

    expect(find.text('கற்றல் தொகுதிகள்'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final firstLesson = find.text('படைப்புகள் பொது உரிமைக்கு வரும் வழிகள்');
    await tester.ensureVisible(firstLesson);
    await tester.pumpAndSettle();
    await tester.tap(firstLesson);
    await tester.pumpAndSettle();

    expect(find.text('பாடம் 9 / 11'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final list = find.byType(ListView).first;
    await tester.drag(list, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.drag(list, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard fits a narrow phone with Tamil labels', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      AssessmentService.storageKey: jsonEncode(
        _attempt(
          score: 4,
          incorrectTopics: ['publicDomain'],
          completedAt: DateTime(2026, 12, 24),
        ),
      ),
      ProgressService.storageKey: jsonEncode({
        'completedTopics': ['fairUse'],
        'activeDates': [_dateKey(DateTime.now())],
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    final locale = LocaleController(prefs);
    await locale.setLocale(const Locale('ta'));
    await tester.pumpWidget(
      LicensiaApp(
        authService: AuthService(prefs, iterations: 500),
        localeController: locale,
        assessmentService: AssessmentService(prefs),
        progressService: ProgressService(prefs),
      ),
    );

    final getStarted = find.text('தொடங்குங்கள்');
    await tester.ensureVisible(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(getStarted);
    await tester.pumpAndSettle();
    expect(find.text('உங்கள் டாஷ்போர்டு'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final list = find.byType(ListView).first;
    await tester.drag(list, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('FAQs open from Learn, search, filter and link to resources', (
    tester,
  ) async {
    await tester.pumpWidget(await _buildApp());

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();

    expect(find.text('FAQs'), findsOneWidget);
    await _tapVisible(tester, find.text('Browse FAQs'));

    expect(find.text('Frequently asked questions'), findsOneWidget);
    expect(find.text('Answers to common questions'), findsOneWidget);
    expect(find.text('16 questions'), findsNWidgets(2));
    expect(find.text('General education · not legal advice'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(6));

    await _tapVisible(tester, find.text('What is copyright?'));
    expect(
      find.textContaining('Copyright is a legal right that protects original'),
      findsOneWidget,
    );

    await _tapVisible(
      tester,
      find.byKey(
        const ValueKey(
          'faq-resource-faq-what-is-copyright-lesson-'
          'copyright-what-it-protects',
        ),
      ),
    );
    expect(find.text('What Copyright Protects'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Frequently asked questions'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'TASL');
    await tester.pumpAndSettle();
    expect(find.text('1 question'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('faq-item-faq-how-to-attribute')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('faq-item-faq-what-is-copyright')),
      findsNothing,
    );

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('16 questions'), findsNWidgets(2));

    await tester.enterText(find.byType(TextField), 'zzzzzz');
    await tester.pumpAndSettle();
    expect(find.text('0 questions'), findsOneWidget);
    expect(find.text('No answers found'), findsOneWidget);
    await _tapVisible(
      tester,
      find.widgetWithText(OutlinedButton, 'Clear filters'),
    );
    await tester.pumpAndSettle();
    expect(find.text('16 questions'), findsNWidgets(2));

    await _tapVisible(tester, find.widgetWithText(ChoiceChip, 'Licensing'));
    await tester.pumpAndSettle();
    expect(find.text('3 questions'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('faq-item-faq-what-is-creative-commons')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('faq-item-faq-fair-use')), findsNothing);

    await _tapVisible(
      tester,
      find.text('What is the difference between CC0 and the public domain?'),
    );
    expect(
      find.textContaining('The public domain means a work is no longer'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('learning assistant answers questions and opens next steps', (
    tester,
  ) async {
    await tester.pumpWidget(await _buildApp());

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Learning assistant'));
    await tester.pumpAndSettle();

    expect(find.text('Learning assistant'), findsOneWidget);
    expect(find.text('Your study guide'), findsOneWidget);
    expect(find.text('Try asking'), findsOneWidget);
    expect(
      find.textContaining('I am the LICENSIA learning assistant'),
      findsOneWidget,
    );
    expect(find.byType(ActionChip), findsNWidgets(6));

    await _tapVisible(
      tester,
      find.byKey(const ValueKey('assistant-suggestion-1')),
    );
    expect(find.text('Explain fair use'), findsNWidgets(2));
    expect(
      find.textContaining('Fair use (called fair dealing in some countries)'),
      findsOneWidget,
    );
    expect(find.text('Next steps'), findsOneWidget);

    await _tapVisible(
      tester,
      find.byKey(
        const ValueKey('assistant-action-2-lesson-fair-use-four-factors'),
      ),
    );
    expect(find.text('The Four Fair Use Factors'), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Your study guide'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'What next?');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(find.textContaining('A good next step is'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('assistant-action-4-assessment-')),
      findsOneWidget,
    );
    expect(
      find.byKey(
        const ValueKey('assistant-action-4-lesson-copyright-what-it-protects'),
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'zzzz qqqq');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('I can help with copyright basics'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('New conversation'));
    await tester.pumpAndSettle();
    expect(find.text('zzzz qqqq'), findsNothing);
    expect(
      find.textContaining('I can help with copyright basics'),
      findsNothing,
    );
    expect(
      find.textContaining('I am the LICENSIA learning assistant'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('FAQs and learning assistant fit a narrow phone in Tamil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final prefs = await SharedPreferences.getInstance();
    final locale = LocaleController(prefs);
    await locale.setLocale(const Locale('ta'));
    await tester.pumpWidget(
      LicensiaApp(
        authService: AuthService(prefs, iterations: 500),
        localeController: locale,
        assessmentService: AssessmentService(prefs),
        progressService: ProgressService(prefs),
      ),
    );

    final getStarted = find.text('தொடங்குங்கள்');
    await tester.ensureVisible(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(getStarted);
    await tester.pumpAndSettle();
    await tester.tap(find.text('கற்க'));
    await tester.pumpAndSettle();

    expect(find.text('அடிக்கடி கேட்கப்படும் கேள்விகள்'), findsOneWidget);
    await _tapVisible(tester, find.text('கேள்விகளைப் பார்'));

    expect(find.text('பொதுவான கேள்விகளுக்கான பதில்கள்'), findsOneWidget);
    expect(find.text('16 கேள்விகள்'), findsNWidgets(2));
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byType(TextField), 'TASL');
    await tester.pumpAndSettle();
    expect(find.text('1 கேள்வி'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('faq-item-faq-how-to-attribute')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('தேடலை அழி'));
    await tester.pumpAndSettle();
    expect(find.text('16 கேள்விகள்'), findsNWidgets(2));

    await _tapVisible(tester, find.widgetWithText(ChoiceChip, 'உரிமமிடல்'));
    await tester.pumpAndSettle();
    expect(find.text('3 கேள்விகள்'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('உதவியாளரிடம் கேளுங்கள்'));

    expect(find.text('கற்றல் உதவியாளர்'), findsOneWidget);
    expect(find.text('உங்கள் படிப்பு வழிகாட்டி'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await _tapVisible(
      tester,
      find.byKey(const ValueKey('assistant-suggestion-0')),
    );
    expect(find.textContaining('அடுத்ததாக'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byType(TextField), 'பொது உரிமை என்றால் என்ன?');
    await tester.tap(find.byTooltip('அனுப்பு'));
    await tester.pumpAndSettle();
    expect(find.textContaining('பொது உரிமையில் உள்ளன'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
