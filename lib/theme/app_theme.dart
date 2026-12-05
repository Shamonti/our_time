import 'package:flutter/material.dart';

// Romantic red palette. Text on kAccent/kTogether must be white (dark ink is only 3:1 on red).
const kCanvas = Color(0xFFFFF0F3); // blush page background
const kWash = Color(0xFFFAD3DB); // soft pink panels behind cards
const kInk = Color(0xFF2B0A12); // deep wine-black for text and outlines
const kAccent = Color(0xFFC8102E); // romantic red: CTAs, chart bars
const kMuted = Color(0xFFE6B3BD); // dusty rose: "Apart", empty states
const kTogether = Color(0xFF8E1530); // deep wine: "Together" status
const kSubtle = Color(0xFFA3304B); // rose-wine secondary text

const kBorder = 2.5;

/// Shown in the Home greeting. shortcut: hardcoded for v1, move to prefs if it needs editing.
const kMyName = 'love';

ThemeData buildTheme() {
  const scheme = ColorScheme.light(
    primary: kInk,
    onPrimary: kCanvas,
    secondary: kAccent,
    onSecondary: Colors.white,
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
