import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  static const Color ink = Color(0xFF1F2937);
  static const Color mutedInk = Color(0xFF667085);
  static const Color surface = Color(0xFFFFFCF6);
  static const Color surfaceAlt = Color(0xFFF5EFE4);
  static const Color card = Color(0xFFFFFFFF);
  static const Color primary = Color(0xFF1F6B5C);
  static const Color secondary = Color(0xFFE88F5A);
  static const Color tertiary = Color(0xFF9DB9AB);
  static const Color accent = Color(0xFF2C8C7A);
  static const Color line = Color(0xFFE7DFD3);
  static const Color success = Color(0xFF2D8A5B);
  static const Color warning = Color(0xFFC77831);
  static const Color danger = Color(0xFFC94C4C);

  static const LinearGradient pageGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFBF5), Color(0xFFF3EEE3), Color(0xFFECE6D8)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF184C44), Color(0xFF2E7B6D), Color(0xFFE88F5A)],
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
      ),
    );

    final textTheme = TextTheme(
      displayLarge: GoogleFonts.outfit(
        color: AppColors.ink,
        fontWeight: FontWeight.w700,
      ),
      displayMedium: GoogleFonts.outfit(
        color: AppColors.ink,
        fontWeight: FontWeight.w700,
      ),
      headlineLarge: GoogleFonts.outfit(
        color: AppColors.ink,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: GoogleFonts.outfit(
        color: AppColors.ink,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: GoogleFonts.outfit(
        color: AppColors.ink,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: GoogleFonts.outfit(
        color: AppColors.ink,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: GoogleFonts.manrope(color: AppColors.ink, height: 1.45),
      bodyMedium: GoogleFonts.manrope(color: AppColors.ink, height: 1.45),
      labelLarge: GoogleFonts.manrope(
        color: Colors.white,
        fontWeight: FontWeight.w700,
      ),
      labelMedium: GoogleFonts.manrope(
        color: AppColors.mutedInk,
        fontWeight: FontWeight.w600,
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: Colors.transparent,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: AppColors.ink,
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.85),
        hintStyle: GoogleFonts.manrope(color: AppColors.mutedInk),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.3),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          textStyle: GoogleFonts.manrope(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 56),
          side: const BorderSide(color: AppColors.line),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          foregroundColor: AppColors.ink,
          textStyle: GoogleFonts.manrope(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        side: const BorderSide(color: AppColors.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        selectedColor: AppColors.tertiary.withValues(alpha: 0.28),
        backgroundColor: Colors.white,
        labelStyle: GoogleFonts.manrope(
          color: AppColors.ink,
          fontWeight: FontWeight.w600,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: GoogleFonts.manrope(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      dividerColor: AppColors.line,
    );
  }
}
