import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the app language (English or Tamil) and persists the choice.
class LocaleController extends ChangeNotifier {
  LocaleController([this._prefs]) {
    final saved = _prefs?.getString(_prefsKey);
    if (saved != null &&
        supportedLocales.any((locale) => locale.languageCode == saved)) {
      _locale = Locale(saved);
    }
  }

  static const String _prefsKey = 'licensia.locale';
  static const List<Locale> supportedLocales = [Locale('en'), Locale('ta')];

  final SharedPreferences? _prefs;
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  bool get isTamil => _locale.languageCode == 'ta';

  String get languageLabel => isTamil ? 'தமிழ்' : 'English';

  Future<void> setLocale(Locale locale) async {
    if (!supportedLocales.any((l) => l.languageCode == locale.languageCode)) {
      return;
    }
    if (_locale.languageCode == locale.languageCode) return;
    _locale = Locale(locale.languageCode);
    notifyListeners();
    await _prefs?.setString(_prefsKey, _locale.languageCode);
  }
}
