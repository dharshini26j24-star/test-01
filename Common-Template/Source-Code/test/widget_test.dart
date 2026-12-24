import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:licensia/main.dart';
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
}) =>
    {
      'score': score,
      'total': 5,
      'incorrectTopics': incorrectTopics,
      'completedAt': completedAt.toIso8601String(),
    };

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('welcome screen shows branding, features and navigation',
      (tester) async {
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

  testWidgets('welcome screen lays out on a narrow phone width',
      (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(await _buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Get started'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('account tab opens the sign-in screen when signed out',
      (tester) async {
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

  testWidgets('switches between English and Tamil across screens',
      (tester) async {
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
    expect(find.text('உள்நுழையவும் அல்லது கணக்கை உருவாக்கவும்'), findsOneWidget);
  });

  testWidgets('initial assessment builds a personalized learning path',
      (tester) async {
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
    expect(find.text('Copyright basics'), findsOneWidget);
    expect(find.text('Public domain'), findsOneWidget);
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
    expect(find.text('Public domain'), findsOneWidget);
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

  testWidgets('fresh dashboard shows stats, streak, score and check CTA',
      (tester) async {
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

  testWidgets('dashboard shows personalized progress, streak and quiz history',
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
  });

  testWidgets('marking a topic reviewed updates dashboard progress',
      (tester) async {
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
    final markButton = find.byTooltip('Mark as reviewed');
    expect(markButton, findsOneWidget);
    await tester.ensureVisible(markButton);
    await tester.pumpAndSettle();
    await tester.tap(markButton);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Reviewed'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Your dashboard'), findsOneWidget);
    expect(find.text('1 / 5'), findsOneWidget);
    expect(find.text('Public domain'), findsNothing);
    expect(find.text('Copyright basics'), findsOneWidget);
  });

  testWidgets('dashboard fits a narrow phone with Tamil labels',
      (tester) async {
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
}
