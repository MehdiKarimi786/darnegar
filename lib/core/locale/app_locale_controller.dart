import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLanguageOption {
  const AppLanguageOption({
    required this.code,
    required this.nativeName,
    required this.englishName,
    required this.isRtl,
  });

  final String code;
  final String nativeName;
  final String englishName;
  final bool isRtl;

  Locale get locale => Locale(code);
}

class AppLocaleController extends ChangeNotifier {
  static const String _localePrefKey = 'darnegar_locale_code';
  static const String _themePrefKey = 'darnegar_theme_mode';

  static const List<AppLanguageOption> supportedLanguages = [
    AppLanguageOption(
      code: 'fa',
      nativeName: 'فارسی',
      englishName: 'Persian',
      isRtl: true,
    ),
    AppLanguageOption(
      code: 'en',
      nativeName: 'English',
      englishName: 'English',
      isRtl: false,
    ),
    AppLanguageOption(
      code: 'it',
      nativeName: 'Italiano',
      englishName: 'Italian',
      isRtl: false,
    ),
    AppLanguageOption(
      code: 'de',
      nativeName: 'Deutsch',
      englishName: 'German',
      isRtl: false,
    ),
    AppLanguageOption(
      code: 'fr',
      nativeName: 'Français',
      englishName: 'French',
      isRtl: false,
    ),
    AppLanguageOption(
      code: 'ru',
      nativeName: 'Русский',
      englishName: 'Russian',
      isRtl: false,
    ),
    AppLanguageOption(
      code: 'ar',
      nativeName: 'العربية',
      englishName: 'Arabic',
      isRtl: true,
    ),
    AppLanguageOption(
      code: 'el',
      nativeName: 'Ελληνικά',
      englishName: 'Greek',
      isRtl: false,
    ),
  ];

  // Persian (fa) is the default language as requested.
  Locale _locale = const Locale('fa');
  ThemeMode _themeMode = ThemeMode.light;

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;

  AppLanguageOption get currentLanguage => supportedLanguages.firstWhere(
        (l) => l.code == _locale.languageCode,
        orElse: () => supportedLanguages.first,
      );

  bool get isRtl => currentLanguage.isRtl;

  Future<void> loadSavedPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCode = prefs.getString(_localePrefKey);
      if (savedCode != null &&
          supportedLanguages.any((l) => l.code == savedCode)) {
        _locale = Locale(savedCode);
      } else {
        _locale = const Locale('fa');
      }

      final savedTheme = prefs.getString(_themePrefKey);
      if (savedTheme == 'dark') {
        _themeMode = ThemeMode.dark;
      } else {
        _themeMode = ThemeMode.light;
      }
      notifyListeners();
    } catch (_) {
      // Keep default Persian locale & light theme if storage is unavailable.
    }
  }

  Future<void> setLocale(String languageCode) async {
    if (!supportedLanguages.any((l) => l.code == languageCode)) return;
    if (_locale.languageCode == languageCode) return;
    _locale = Locale(languageCode);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localePrefKey, languageCode);
    } catch (_) {}
  }

  Future<void> toggleTheme() async {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _themePrefKey,
        _themeMode == ThemeMode.dark ? 'dark' : 'light',
      );
    } catch (_) {}
  }
}
