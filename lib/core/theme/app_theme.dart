import 'package:flutter/material.dart';

class AppTheme {
  // Brand Gold Palette
  static const Color primaryGold = Color(0xFFE5B842);
  static const Color primaryGoldDark = Color(0xFFC79826);
  static const Color primaryGoldLight = Color(0xFFFFE28A);
  static const Color goldGlow = Color(0x33E5B842);

  // Backgrounds & Surfaces (Cosmic Dark)
  static const Color bgVoid = Color(0xFF0B0A11);
  static const Color bgSurface = Color(0xFF13121E);
  static const Color bgCard = Color(0xFF1A1828);
  static const Color bgCardHover = Color(0xFF222035);
  static const Color bgElevated = Color(0xFF2A2740);

  // Borders & Accents
  static const Color borderSubtle = Color(0xFF2D2A42);
  static const Color borderSubtleLight = Color(0xFF3E3A59);
  static const Color borderGold = Color(0x55E5B842);

  // Typography
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFFA5A1B8);
  static const Color textDim = Color(0xFF6E6A82);

  // Status Colors
  static const Color statusActive = Color(0xFF10B981); // Emerald
  static const Color statusActiveBg = Color(0x2210B981);
  static const Color statusPending = Color(0xFFF59E0B); // Amber
  static const Color statusPendingBg = Color(0x22F59E0B);
  static const Color statusError = Color(0xFFEF4444);
  static const Color statusErrorBg = Color(0x22EF4444);
  static const Color statusBlue = Color(0xFF3B82F6);
  static const Color statusBlueBg = Color(0x223B82F6);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgVoid,
      colorScheme: const ColorScheme.dark(
        primary: primaryGold,
        secondary: primaryGoldLight,
        surface: bgCard,
        error: statusError,
      ),
      fontFamily: 'Segoe UI',
      cardTheme: CardThemeData(
        color: bgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderSubtle, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: bgSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: primaryGold),
        titleTextStyle: TextStyle(
          color: textWhite,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: borderSubtle,
        thickness: 1,
        space: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGold,
          foregroundColor: const Color(0xFF0F0E17),
          elevation: 0,
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryGold,
          side: const BorderSide(color: borderGold),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgSurface,
        labelStyle: const TextStyle(color: textMuted, fontSize: 14),
        hintStyle: const TextStyle(color: textDim, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryGold, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: statusError),
        ),
      ),
    );
  }
}
