import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const marioRed = Color(0xFFE52521);
const marioBlue = Color(0xFF049CD8);
const coinYellow = Color(0xFFFCB414);
const coinOrange = Color(0xFFFB8500);
const grassGreen = Color(0xFF43B047);
const skyLight = Color(0xFFBDE0FE);
const nightNavy = Color(0xFF0F1B33);
const nightCard = Color(0xFF1B2A4A);

final displayFont = GoogleFonts.bungee;
final bodyFont = GoogleFonts.baloo2;

ThemeData buildLightTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: marioBlue, brightness: Brightness.light);
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: scheme.copyWith(
      primary: marioRed,
      secondary: coinYellow,
      surface: Colors.white,
      onSurface: const Color(0xFF1E2A4A),
    ),
    scaffoldBackgroundColor: skyLight,
    textTheme: bodyFont().apply(bodyColor: const Color(0xFF1E2A4A)),
    appBarTheme: AppBarTheme(
      backgroundColor: marioRed,
      foregroundColor: Colors.white,
      titleTextStyle: displayFont(fontSize: 20, color: Colors.white),
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: marioBlue, width: 3),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: marioBlue,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        textStyle: displayFont(fontSize: 16),
        elevation: 4,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: grassGreen),
  );
}

ThemeData buildDarkTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: marioBlue, brightness: Brightness.dark);
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme.copyWith(
      primary: coinYellow,
      secondary: marioBlue,
      surface: nightCard,
      onSurface: Colors.white,
    ),
    scaffoldBackgroundColor: nightNavy,
    textTheme: bodyFont().apply(bodyColor: Colors.white),
    appBarTheme: AppBarTheme(
      backgroundColor: nightCard,
      foregroundColor: coinYellow,
      titleTextStyle: displayFont(fontSize: 20, color: coinYellow),
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: nightCard,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: coinYellow, width: 3),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: coinYellow,
        foregroundColor: nightNavy,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        textStyle: displayFont(fontSize: 16),
        elevation: 4,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: coinYellow,
        side: const BorderSide(color: coinYellow, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: coinYellow),
  );
}
