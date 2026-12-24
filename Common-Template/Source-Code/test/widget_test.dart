import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:licensia/main.dart';
import 'package:licensia/services/assessment_service.dart';
import 'package:licensia/services/auth_service.dart';
import 'package:licensia/services/locale_controller.dart';

Future<LicensiaApp> _buildApp({AssessmentService? assessmentService}) async {
  final prefs = await SharedPreferences.getInstance();
  return LicensiaApp(
    authService: AuthService(prefs, iterations: 500),
    assessmentService: assessmentService,
  );
}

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
}
