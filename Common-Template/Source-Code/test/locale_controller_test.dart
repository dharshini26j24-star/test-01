import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:licensia/services/locale_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('defaults to English and persists Tamil across instances', () async {
    final prefs = await SharedPreferences.getInstance();
    final controller = LocaleController(prefs);
    expect(controller.locale.languageCode, 'en');
    expect(controller.languageLabel, 'English');

    await controller.setLocale(const Locale('ta'));
    expect(controller.locale.languageCode, 'ta');
    expect(controller.languageLabel, 'தமிழ்');

    final restored = LocaleController(prefs);
    expect(restored.locale.languageCode, 'ta');

    await restored.setLocale(const Locale('en'));
    expect(LocaleController(prefs).locale.languageCode, 'en');
  });
}
