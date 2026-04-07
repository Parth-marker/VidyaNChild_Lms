import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lms_project/theme/app_theme.dart';

class AppTextStyles {
  AppTextStyles._();

  // Headers
  static TextStyle get h1Teal => GoogleFonts.outfit(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
  );

  static TextStyle get h1Purple => GoogleFonts.outfit(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  // Body / Paragraph
  static TextStyle get body =>
      GoogleFonts.manrope(fontSize: 16, color: AppColors.ink, height: 1.45);

  // Inputs
  static TextStyle get input =>
      GoogleFonts.manrope(fontSize: 16, color: AppColors.ink);

  // Buttons
  static TextStyle get buttonPrimary => GoogleFonts.manrope(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: Colors.white,
  );

  // Links / Actions
  static TextStyle get linkPurple => GoogleFonts.manrope(
    fontSize: 14,
    color: AppColors.primary,
    fontWeight: FontWeight.w700,
  );
}
