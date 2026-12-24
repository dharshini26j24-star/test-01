import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:licensia/main.dart';
import 'package:licensia/services/auth_service.dart';
import 'package:licensia/services/locale_controller.dart';

Future<LicensiaApp> _buildApp() async {
  final prefs = await SharedPreferences.getInstance();
  return LicensiaApp(authService: AuthService(prefs, iterations: 500));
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
    expect(find.text('Plain-language lessons on copyright and Creative Commons.'),
        findsOneWidget);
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
}
