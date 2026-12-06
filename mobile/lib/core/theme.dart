import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const switchRed = Color(0xFFE60012);
const bgLight = Color(0xFFF5F5F7);
const bgDark = Color(0xFF000000);
const cardDark = Color(0xFF2C2C2E);
const inkLight = Color(0xFF1C1C1E);
const successGreen = Color(0xFF34C759);
const starYellow = Color(0xFFFFCC00);

final baseFont = GoogleFonts.nunito;

TextTheme _textTheme(Color textColor) {
  return baseFont()
      .copyWith(
        displayLarge: baseFont(fontSize: 34, fontWeight: FontWeight.w900, color: textColor),
        headlineMedium: baseFont(fontSize: 24, fontWeight: FontWeight.w900, color: textColor),
        titleLarge: baseFont(fontSize: 19, fontWeight: FontWeight.w900, color: textColor),
        bodyLarge: baseFont(fontSize: 16, fontWeight: FontWeight.w700, color: textColor),
        bodyMedium: baseFont(fontSize: 14, fontWeight: FontWeight.w600, color: textColor.withValues(alpha: 0.65)),
        labelLarge: baseFont(fontSize: 15, fontWeight: FontWeight.w900, color: textColor),
      )
      .apply(bodyColor: textColor, displayColor: textColor);
}

ThemeData buildLightTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: bgLight,
    colorScheme: ColorScheme.fromSeed(
      seedColor: switchRed,
      brightness: Brightness.light,
    ).copyWith(surface: Colors.white, onSurface: inkLight, primary: switchRed),
    textTheme: _textTheme(inkLight),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: inkLight,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: inkLight),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: switchRed,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: switchRed),
  );
}

ThemeData buildDarkTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bgDark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: switchRed,
      brightness: Brightness.dark,
    ).copyWith(surface: cardDark, onSurface: Colors.white, primary: switchRed),
    textTheme: _textTheme(Colors.white),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      elevation: 0,
      titleTextStyle: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white),
    ),
    cardTheme: CardThemeData(
      color: cardDark,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: switchRed,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: switchRed),
  );
}
