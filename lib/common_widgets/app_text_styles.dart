import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  // Typography scale based on design system
  // Headings use Inter / Poppins-style bold weight

  // Display: 32px / Bold
  static TextStyle get display => TextStyle(
    fontFamily: 'Inter',
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  // Headline: 24px / SemiBold
  static TextStyle get headline => TextStyle(
    fontFamily: 'Inter',
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // Title: 20px / SemiBold
  static TextStyle get title => TextStyle(
    fontFamily: 'Inter',
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // Subtitle: 16px / Medium
  static TextStyle get subtitle => TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  // Body: 14px / Regular
  static TextStyle get body => TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  // Caption: 12px / Regular
  static TextStyle get caption => TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textTertiary,
  );

  // Numeric styles (for stats, counters)
  static TextStyle get numeric => TextStyle(
    fontFamily: 'RobotoMono',
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  // Button text styles
  static TextStyle get buttonLarge => const TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );

  static TextStyle get buttonMedium => const TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );

  static TextStyle get buttonSmall => const TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.white,
  );

  // Legacy aliases
  static TextStyle get h1 => display;
  static TextStyle get h2 => headline;
  static TextStyle get h3 => title;
  static TextStyle get h4 => subtitle;
  static TextStyle get h5 => subtitle;
  static TextStyle get h6 => subtitle;

  static TextStyle get bodyLarge => subtitle;
  static TextStyle get bodyMedium => body;
  static TextStyle get bodySmall => caption;

  static TextStyle get quote => TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    fontStyle: FontStyle.italic,
  );

  static TextStyle get overline => TextStyle(
    fontFamily: 'Inter',
    fontSize: 10,
    fontWeight: FontWeight.w400,
    color: AppColors.textTertiary,
    letterSpacing: 1.5,
  );
}
