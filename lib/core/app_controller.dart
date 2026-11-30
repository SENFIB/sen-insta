
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppController extends ChangeNotifier {
  static const String _languageKey = 'sen_insta_language';
  static const String _themeKey = 'sen_insta_theme';
  static const String _onboardingKey = 'sen_insta_onboarding_completed';

  ThemeMode _themeMode = ThemeMode.dark;
  Locale _locale = const Locale('fa');
  bool _isReady = false;
  bool _hasCompletedOnboarding = false;

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;
  bool get isDark => _themeMode == ThemeMode.dark;
  bool get isRtl => _locale.languageCode != 'en';
  bool get isReady => _isReady;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;

  AppController() {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedLanguage = prefs.getString(_languageKey) ?? 'fa';
      final savedTheme = prefs.getString(_themeKey) ?? 'dark';

      if (['fa', 'en', 'ar'].contains(savedLanguage)) {
        _locale = Locale(savedLanguage);
      }

      _themeMode = savedTheme == 'light'
          ? ThemeMode.light
          : ThemeMode.dark;

      _hasCompletedOnboarding =
          prefs.getBool(_onboardingKey) ?? false;
    } catch (_) {
      // در صورت خطا، تنظیمات پیش‌فرض استفاده می‌شوند.
    }

    _isReady = true;
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (!['fa', 'en', 'ar'].contains(code)) return;

    _locale = Locale(code);
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_languageKey, code);
    } catch (_) {
      // زبان فعلی تا زمان بسته‌شدن برنامه حفظ می‌شود.
    }
  }

  Future<void> completeOnboarding(String code) async {
    await setLanguage(code);

    _hasCompletedOnboarding = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_onboardingKey, true);
    } catch (_) {
      _hasCompletedOnboarding = false;
      notifyListeners();
    }
  }

  Future<void> toggleTheme() async {
    await setTheme(
      isDark ? ThemeMode.light : ThemeMode.dark,
    );
  }

  Future<void> setTheme(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _themeKey,
        mode == ThemeMode.dark ? 'dark' : 'light',
      );
    } catch (_) {
      // تم فعلی تا زمان بسته‌شدن برنامه حفظ می‌شود.
    }
  }

  Future<void> clearLocalData() async {
    final prefs = await SharedPreferences.getInstance();

    // تمام اطلاعات ذخیره‌شده در SharedPreferences برنامه پاک می‌شوند.
    await prefs.clear();

    _locale = const Locale('fa');
    _themeMode = ThemeMode.dark;
    _hasCompletedOnboarding = false;

    notifyListeners();
  }
}
