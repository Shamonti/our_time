import 'package:flutter/material.dart';

// Palette from the Smart Pet Health Tracker reference shot.
const kCanvas = Color(0xFFF8FAD0);
const kGoldWash = Color(0xFFF2E8A7);
const kInk = Color(0xFF050504);
const kAmber = Color(0xFFE2881B);
const kSage = Color(0xFFB0BDA3);
const kForest = Color(0xFF3F5A42);
const kBrown = Color(0xFFA97A43);

const kBorder = 2.5;

/// Shown in the Home greeting. shortcut: hardcoded for v1, move to prefs if it needs editing.
const kMyName = 'love';

ThemeData buildTheme() {
  const scheme = ColorScheme.light(
    primary: kInk,
    onPrimary: kCanvas,
    secondary: kAmber,
    onSecondary: kInk,
    surface: Colors.white,
    onSurface: kInk,
    error: Color(0xFFB3261E),
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: kCanvas,
    fontFamily: 'Nunito',
    textTheme: const TextTheme(
      displaySmall: TextStyle(fontWeight: FontWeight.w800, color: kInk),
      headlineMedium: TextStyle(fontWeight: FontWeight.w800, color: kInk),
      titleLarge: TextStyle(fontWeight: FontWeight.w800, color: kInk),
      titleMedium: TextStyle(fontWeight: FontWeight.w700, color: kInk),
      bodyLarge: TextStyle(fontWeight: FontWeight.w500, color: kInk),
      bodyMedium: TextStyle(fontWeight: FontWeight.w500, color: kInk),
      labelLarge: TextStyle(fontWeight: FontWeight.w800),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: kInk, width: kBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: kInk, width: kBorder),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
