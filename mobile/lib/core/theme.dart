import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const primaryBlue = Color(0xFF00B6ED);
const primaryDark = Color(0xFF004D99);
const energyYellow = Color(0xFFFFC629);
const adventureRed = Color(0xFFFF4D4D);
const successGreen = Color(0xFF4CAF50);
const skyColor = Color(0xFFE6F7FF);
const cream = Color(0xFFFFF9E6);
const lilac = Color(0xFFB388FF);
const orange = Color(0xFFFF9800);
const gray = Color(0xFF6B7280);
const textDark = Color(0xFF17365D);
const locked = Color(0xFFC9D3DE);

const darkBg = Color(0xFF081C33);
const darkCard = Color(0xFF10365C);
const darkBg2 = Color(0xFF0D2B4F);

const radiusButton = 20.0;
const radiusCard = 24.0;
const buttonMainHeight = 64.0;
const shadowCard = [BoxShadow(color: Color.fromRGBO(0, 50, 100, 0.12), blurRadius: 14, offset: Offset(0, 5))];

final headingFont = GoogleFonts.fredoka;
final textFont = GoogleFonts.nunito;

TextTheme _textTheme(Color textColor) {
  return TextTheme(
    displayLarge: headingFont(fontSize: 32, fontWeight: FontWeight.w600, color: textColor),
    headlineMedium: headingFont(fontSize: 26, fontWeight: FontWeight.w600, color: textColor),
    titleLarge: headingFont(fontSize: 20, fontWeight: FontWeight.w600, color: textColor),
    titleMedium: headingFont(fontSize: 17, fontWeight: FontWeight.w600, color: textColor),
    bodyLarge: textFont(fontSize: 16, fontWeight: FontWeight.w700, color: textColor),
    bodyMedium: textFont(fontSize: 14, fontWeight: FontWeight.w600, color: textColor.withValues(alpha: 0.7)),
    labelLarge: headingFont(fontSize: 16, fontWeight: FontWeight.w600, color: textColor),
  );
}

ThemeData buildLightTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: skyColor,
    colorScheme: ColorScheme.fromSeed(seedColor: primaryBlue, brightness: Brightness.light).copyWith(
      primary: primaryBlue,
      secondary: energyYellow,
      surface: Colors.white,
      onSurface: primaryDark,
    ),
    textTheme: _textTheme(textDark),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shadowColor: const Color.fromRGBO(0, 50, 100, 0.12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusCard)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: energyYellow,
        foregroundColor: textDark,
        minimumSize: const Size.fromHeight(buttonMainHeight),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusButton)),
        textStyle: headingFont(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: energyYellow),
  );
}

ThemeData buildDarkTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: darkBg,
    colorScheme: ColorScheme.fromSeed(seedColor: primaryBlue, brightness: Brightness.dark).copyWith(
      primary: primaryBlue,
      secondary: energyYellow,
      surface: darkCard,
      onSurface: Colors.white,
    ),
    textTheme: _textTheme(Colors.white),
    cardTheme: CardThemeData(
      color: darkCard,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusCard)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: energyYellow,
        foregroundColor: textDark,
        minimumSize: const Size.fromHeight(buttonMainHeight),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusButton)),
        textStyle: headingFont(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: darkCard,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: energyYellow),
  );
}
