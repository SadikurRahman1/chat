import 'package:flutter/material.dart';

ThemeData lightMode = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.light(
    background: const Color(0xFFF4F8FB),
    primary: const Color(0xFF1877F2),
    secondary: const Color(0xFFFFFFFF),
    tertiary: const Color(0xFFE7EEF7),
    inversePrimary: const Color(0xFF10243E),
  ),
  scaffoldBackgroundColor: const Color(0xFFF4F8FB),
  appBarTheme: const AppBarTheme(
    centerTitle: false,
    elevation: 0,
    backgroundColor: Color(0xFF1877F2),
    foregroundColor: Colors.white,
  ),
  cardTheme: CardThemeData(
    color: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide.none,
    ),
  ),
);
