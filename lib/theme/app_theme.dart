import 'package:flutter/material.dart';

final class AppTheme {
  static const Color background = Color(0xFF07111E);
  static const Color surface = Color(0xFF0F1C2A);
  static const Color surfaceMuted = Color(0xFF162738);
  static const Color primary = Color(0xFF79E0FF);
  static const Color accent = Color(0xFFB08CFF);
  static const Color success = Color(0xFF7FFFD4);
  static const Color warning = Color(0xFFFFB86B);
  static const Color danger = Color(0xFFFF6B7A);

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: accent,
        surface: surface,
        error: danger,
      ),
      textTheme: base.textTheme.copyWith(
        displaySmall: const TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: -1.2,
        ),
        headlineMedium: const TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
        ),
        titleLarge: const TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        bodyLarge: const TextStyle(height: 1.45, color: Color(0xFFE7EEF8)),
        bodyMedium: const TextStyle(height: 1.45, color: Color(0xFFC1D1E4)),
      ),
      cardTheme: CardThemeData(
        color: surface.withValues(alpha: 0.92),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: surfaceMuted,
        side: BorderSide.none,
        labelStyle: const TextStyle(
          color: Color(0xFFEAF7FF),
          fontWeight: FontWeight.w600,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: background,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
