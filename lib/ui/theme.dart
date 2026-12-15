import 'package:flutter/material.dart';

/// Central palette + typography for the app.
///
/// A dark, calm "control panel" look: deep navy canvas, soft elevated cards,
/// one mint accent for primary actions, and amber/red only where something
/// actually needs attention.
class Palette {
  static const canvas = Color(0xFF080D16);
  static const canvasTop = Color(0xFF0C1424);
  static const card = Color(0xFF111A2B);
  static const cardAlt = Color(0xFF0E1626);
  static const border = Color(0xFF1F2C44);
  static const borderSoft = Color(0xFF18233A);

  static const accent = Color(0xFF35E0A1);
  static const accentDim = Color(0xFF1E8F69);
  static const info = Color(0xFF6EA8FE);
  static const warn = Color(0xFFFFB020);
  static const error = Color(0xFFFF6B6B);

  static const text = Color(0xFFE8EEF9);
  static const textMuted = Color(0xFF93A2BD);
  static const textFaint = Color(0xFF5F6E8A);
}

class AppTheme {
  static ThemeData build() {
    const base = ColorScheme.dark(
      primary: Palette.accent,
      onPrimary: Color(0xFF04150F),
      secondary: Palette.info,
      surface: Palette.card,
      onSurface: Palette.text,
      error: Palette.error,
    );

    const radius = BorderRadius.all(Radius.circular(18));

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: base,
      scaffoldBackgroundColor: Palette.canvas,
      fontFamily: 'Vazirmatn',
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          color: Palette.text,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: Palette.text,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Palette.text,
        ),
        bodyLarge: TextStyle(fontSize: 15, color: Palette.text, height: 1.75),
        bodyMedium: TextStyle(fontSize: 13.5, color: Palette.textMuted, height: 1.8),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Palette.text,
        ),
        labelSmall: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: Palette.textFaint,
        ),
      ),
      cardTheme: const CardThemeData(
        color: Palette.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: Palette.borderSoft),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: Palette.accent,
          foregroundColor: const Color(0xFF04150F),
          textStyle: const TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Palette.text,
          textStyle: const TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          side: const BorderSide(color: Palette.border),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: Palette.info,
          textStyle: const TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: Palette.cardAlt,
        contentTextStyle: TextStyle(
          fontFamily: 'Vazirmatn',
          color: Palette.text,
          fontSize: 13.5,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
      ),
      dividerTheme: const DividerThemeData(color: Palette.borderSoft, thickness: 1),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: Palette.cardAlt,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Palette.border),
        ),
        textStyle: const TextStyle(
          fontFamily: 'Vazirmatn',
          fontSize: 12.5,
          color: Palette.text,
        ),
      ),
    );
  }
}
