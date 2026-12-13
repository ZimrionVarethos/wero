import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  static TextStyle get heroTitle => GoogleFonts.dmSans(
    fontSize: 34,
    fontWeight: FontWeight.w700,
    color: AppColors.onHero,
    height: 38 / 34,
    letterSpacing: -0.7,
  );

  static TextStyle get heroBody => GoogleFonts.dmSans(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.onHeroMuted,
    height: 24 / 16,
  );

  static TextStyle get display => GoogleFonts.dmSans(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.navy,
    height: 30 / 24,
    letterSpacing: -0.4,
  );

  static TextStyle get screenTitle => GoogleFonts.dmSans(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.navy,
    height: 24 / 18,
    letterSpacing: -0.2,
  );

  static TextStyle get sectionTitle => GoogleFonts.dmSans(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.navy,
    height: 24 / 18,
    letterSpacing: -0.2,
  );

  static TextStyle get cardTitle => GoogleFonts.dmSans(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: AppColors.navy,
    height: 23 / 17,
  );

  static TextStyle get body => GoogleFonts.dmSans(
    fontSize: 15.5,
    fontWeight: FontWeight.w400,
    color: AppColors.navy,
    height: 23 / 15.5,
  );

  static TextStyle get bodySecondary => GoogleFonts.dmSans(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.muted,
    height: 22 / 15,
  );

  static TextStyle get buttonLabel => GoogleFonts.dmSans(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.onHero,
    height: 20 / 16,
  );

  static TextStyle get label => GoogleFonts.dmSans(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.navy,
    height: 18 / 13,
  );

  static TextStyle get caption => GoogleFonts.dmSans(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: AppColors.muted,
    height: 18 / 13,
  );

  static TextStyle get badge => GoogleFonts.dmSans(
    fontSize: 11.5,
    fontWeight: FontWeight.w700,
    color: AppColors.navy,
    letterSpacing: 0.4,
  );

  static TextStyle get displayTitle => display;
  static TextStyle get displayEmphasis => display;
}
