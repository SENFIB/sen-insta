
import 'package:flutter/material.dart';

class AppTheme {
  static const purple = Color(0xFF8B42F5);
  static const pink = Color(0xFFEC4899);
  static const gold = Color(0xFFFFC857);

  static ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF080811),
    colorScheme: const ColorScheme.dark(
      primary: purple,
      secondary: pink,
      surface: Color(0xFF151521),
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF151521),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFF29243A)),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF080811),
      elevation: 0,
    ),
  );

  static ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF6F4FA),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF7435D5),
      secondary: Color(0xFFDB398D),
      surface: Colors.white,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFEAE5F2)),
      ),
    ),
  );
}
