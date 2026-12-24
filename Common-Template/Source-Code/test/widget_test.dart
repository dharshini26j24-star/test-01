import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:licensia/main.dart';

void main() {
  testWidgets('welcome screen shows branding, features and navigation',
      (tester) async {
    await tester.pumpWidget(const LicensiaApp());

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

    await tester.pumpWidget(const LicensiaApp());
    await tester.pumpAndSettle();

    expect(find.text('Get started'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
