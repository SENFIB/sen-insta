
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppController extends ChangeNotifier {
  static const String _languageKey = 'sen_insta_language';
  static const String _themeKey = 'sen_insta_theme';
  static const String _onboardingKey =
      'sen_insta_onboarding_completed';

  static const String _legalConsentKey =
      'sen_insta_legal_consent_version';

  // با تغییر متن قوانین، این شماره را افزایش می‌دهیم.
  static const String currentLegalVersion = '1.0';

  ThemeMode _themeMode = ThemeMode.dark;
  Locale _locale = const Locale('fa');

  bool _isReady = false;
  bool _hasCompletedOnboarding = false;
  bool _hasAcceptedLegal = false;

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;

  bool get isDark => _themeMode == ThemeMode.dark;
  bool get isRtl => _locale.languageCode != 'en';

  bool get isReady => _isReady;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  bool get hasAcceptedLegal => _hasAcceptedLegal;

  AppController() {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedLanguage = prefs.getString(_languageKey) ?? 'fa';
      final savedTheme = prefs.getString(_themeKey) ?? 'dark';
      final savedLegalVersion =
          prefs.getString(_legalConsentKey);

      if (['fa', 'en', 'ar'].contains(savedLanguage)) {
        _locale = Locale(savedLanguage);
      }

      _themeMode =
          savedTheme == 'light' ? ThemeMode.light : ThemeMode.dark;

      _hasCompletedOnboarding =
          prefs.getBool(_onboardingKey) ?? false;

      _hasAcceptedLegal =
          savedLegalVersion == currentLegalVersion;
    } catch (_) {
      _hasAcceptedLegal = false;
    }

    _isReady = true;
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (!['fa', 'en', 'ar'].contains(code)) return;

    _locale = Locale(code);
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, code);
  }

  Future<void> completeOnboarding(String code) async {
    await setLanguage(code);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);

    _hasCompletedOnboarding = true;
    notifyListeners();
  }

  Future<void> acceptLegalTerms() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _legalConsentKey,
      currentLegalVersion,
    );

    _hasAcceptedLegal = true;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    await setTheme(
      isDark ? ThemeMode.light : ThemeMode.dark,
    );
  }

  Future<void> setTheme(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _themeKey,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  Future<void> clearLocalData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    _locale = const Locale('fa');
    _themeMode = ThemeMode.dark;
    _hasCompletedOnboarding = false;
    _hasAcceptedLegal = false;

    notifyListeners();
  }
}
