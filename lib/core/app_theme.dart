import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  // ---------- رنگ‌های برند ----------
  static const Color purple = Color(0xFF8B42F5);
  static const Color pink = Color(0xFFEC4899);
  static const Color gold = Color(0xFFFFC857);

  // گرادیان برند (برای استفاده در بخش‌های بعدی)
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8E2DE2), Color(0xFFEC4899)],
  );

  // ---------- تم تاریک ----------
  static final ThemeData dark = _build(
    brightness: Brightness.dark,
    scheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF9556F7),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFF2B1B52),
      onPrimaryContainer: Color(0xFFE6D9FF),
      secondary: Color(0xFFEC4899),
      onSecondary: Colors.white,
      tertiary: Color(0xFFFFC857),
      onTertiary: Color(0xFF2A1F00),
      error: Color(0xFFFF6B6B),
      onError: Colors.white,
      surface: Color(0xFF14121F),
      onSurface: Color(0xFFF3F0FA),
      surfaceContainerHighest: Color(0xFF1E1B2E),
      onSurfaceVariant: Color(0xFFA9A3BD),
      outline: Color(0xFF3A3452),
      outlineVariant: Color(0xFF2A2540),
    ),
    background: const Color(0xFF0A0912),
    card: const Color(0xFF14121F),
    field: const Color(0xFF1B1829),
    border: const Color(0xFF2A2540),
    softText: const Color(0xFFA9A3BD),
    snackBar: const Color(0xFF2A2540),
  );

  // ---------- تم روشن ----------
  static final ThemeData light = _build(
    brightness: Brightness.light,
    scheme: const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF7435D5),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFEBDDFF),
      onPrimaryContainer: Color(0xFF2B1055),
      secondary: Color(0xFFDB398D),
      onSecondary: Colors.white,
      tertiary: Color(0xFFE5A100),
      onTertiary: Colors.white,
      error: Color(0xFFD93636),
      onError: Colors.white,
      surface: Colors.white,
      onSurface: Color(0xFF1A1627),
      surfaceContainerHighest: Color(0xFFF0ECF9),
      onSurfaceVariant: Color(0xFF6B6480),
      outline: Color(0xFFCFC6E3),
      outlineVariant: Color(0xFFE6E0F2),
    ),
    background: const Color(0xFFF7F5FC),
    card: Colors.white,
    field: const Color(0xFFF0ECF9),
    border: const Color(0xFFE6E0F2),
    softText: const Color(0xFF6B6480),
    snackBar: const Color(0xFF2A2540),
  );

  // ---------- سازنده مشترک هر دو تم ----------
  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme scheme,
    required Color background,
    required Color card,
    required Color field,
    required Color border,
    required Color softText,
    required Color snackBar,
  }) {
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    const buttonPadding = EdgeInsets.symmetric(
      horizontal: 22,
      vertical: 14,
    );
    const buttonText = TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: 14,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      iconTheme: IconThemeData(color: softText),

      // نوار بالا
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 19,
          fontWeight: FontWeight.w800,
        ),
      ),

      // کارت‌ها
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: border),
        ),
      ),

      // دکمه‌ها
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: border,
          disabledForegroundColor: softText,
          elevation: 0,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: border,
          disabledForegroundColor: softText,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          disabledForegroundColor: softText,
          side: BorderSide(color: scheme.outline, width: 1.2),
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: scheme.onSurface,
        ),
      ),

      // کادرهای ورودی و منوی انتخاب
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: field,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        labelStyle: TextStyle(color: softText),
        hintStyle: TextStyle(color: softText),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
      ),

      // منوی بازشونده (مثل انتخاب زبان)
      popupMenuTheme: PopupMenuThemeData(
        color: card,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: border),
        ),
        textStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),

      // پنجره‌های تأیید و هشدار
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: border),
        ),
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 19,
          fontWeight: FontWeight.w800,
        ),
      ),

      // منوی کشویی گوشی
      drawerTheme: DrawerThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(),
      ),

      // پیام‌های کوتاه پایین صفحه
      snackBarTheme: SnackBarThemeData(
        backgroundColor: snackBar,
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),

      // ردیف‌های لیست
      listTileTheme: ListTileThemeData(
        iconColor: softText,
        textColor: scheme.onSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),

      // سوییچ و چک‌باکس
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? Colors.white
              : softText;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? scheme.primary
              : field;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? Colors.transparent
              : border;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? scheme.primary
              : Colors.transparent;
        }),
        checkColor: const WidgetStatePropertyAll(Colors.white),
        side: BorderSide(color: softText, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),

      // خط جداکننده و راهنمای شناور
      dividerTheme: DividerThemeData(
        color: border,
        thickness: 1,
        space: 1,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: snackBar,
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
      ),
    );
  }
}
