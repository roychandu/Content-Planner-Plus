import 'package:flutter/material.dart';

class AppColors {
  // Backgrounds
  static const Color background = Color(0xFF232939); // Background 1
  static const Color background2 = Color(0xFF2E3548); // Background 2
  static const Color cardBackground = Color(0xFF2B3141); // Ui Card 2 Start
  static const Color surface = Color(0xFF2E3548); // Background 2
  static const Color elevated = Color(0xFF475569);

  // Text colors
  static const Color textPrimary = Color(0xFFFFFFFF); // Highest hierarchy
  static const Color textSecondary = Color(0xFFCBD5E1); // Secondary hierarchy
  static const Color textTertiary = Color(0xFF94A3B8); // Muted/Hint hierarchy
  static const Color textDisabled = Color(0xFF64748B); // Disabled/De-emphasized
  static const Color textLight = Color(0x80F8FAFC);
  static const Color primaryText = textPrimary;
  static const Color primaryTextLight = textSecondary;

  // Primary theme
  static const Color primary = Color(0xFFFFC905); // CTA 1 Start

  // Status colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF06B6D4);
  static const Color occupied = Color(0xFF8B5CF6);

  // Gradients
  static const List<Color> cta1Gradient = [
    Color(0xFFFFC905),
    Color(0xFFFDE51D),
  ];
  static const List<Color> cat1Gradient = cta1Gradient;
  static const List<Color> cta2Gradient = [
    Color(0xFFCBCBCB),
    Color(0xFFFFFFFF),
  ];
  static const List<Color> cat2Gradient = cta2Gradient;
  static const List<Color> cardGradient = [
    Color(0xFF0A1861),
    Color(0xFF2C3899),
  ];
  static const List<Color> card2Gradient = [
    Color(0xFF2B3141),
    Color(0xFF474F66),
  ];

  // Legacy Button gradients (using CTA 1)
  static const Color primaryGradientStart = Color(0xFFFFC905);
  static const Color primaryGradientEnd = Color(0xFFFDE51D);

  // Borders / dividers
  static const Color border = Color(0xFF456074); // textSecondary
  static const Color borderMuted = Color(0xFF2B3141);
  static const Color divider = Color(0x26FFFFFF);

  // Shadow
  static const Color shadow = Color(0x1A000000);

  // Common colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);

  static const Color appleButtonColor = Color(0xFFFFFFFF);
  static const Color appleButtonTextColor = Color(0xFF000000);

  // Compatibility aliases
  static const Color mainBackground = background;
  static const Color text1 = textPrimary;
  static const Color text2 = textSecondary;
  static const Color highlight = error;

  static const Color background3 = cardBackground;
  static const Color ctaPrimary = primary;
  static const Color ctaSecondary = Color(0xFFFDE51D);

  static const Color accent1 = primary;
  static const Color accent2 = Color(0xFF2C3899);
  static const Color disabled = textDisabled;

  static const Color textFieldBackground = background;

  static const Color ctaPrimaryGradientStart = primaryGradientStart;
  static const Color ctaPrimaryGradientEnd = primaryGradientEnd;
  static const Color ctaSecondaryGradientStart = Color(0xFFCBCBCB);
  static const Color ctaSecondaryGradientEnd = Color(0xFFFFFFFF);

  static const Color sageMint = background;
  static const Color coralRose = primary;
  static const Color lavenderMist = surface;
  static const Color deepCharcoal = textPrimary;
  static const Color warmGray = textSecondary;
  // Vibrant Palette (for Analytics/Charts)
  static const Color vibrantCyan = Color(0xFF00E5FF);
  static const Color vibrantPink = Color(0xFFD81B60);
  static const Color vibrantYellow = Color(0xFFBAFF00);
  static const Color vibrantOrange = Color(0xFFFFAB00);
  static const Color vibrantPurple = Color(0xFF8B5CF6);
  static const Color vibrantBlue = Color(0xFF4E4FF5);
  static const Color vibrantGreen = Color(0xFF6CA66B);

  // Planner Palette
  static const Color plannerBlue1 = Color(0xFF2DADE2);
  static const Color plannerBlue2 = Color(0xFF158396);
  static const Color plannerRed1 = Color(0xFFD38F70);
  static const Color plannerRed2 = Color(0xFFBD2666);
  static const Color plannerDarkRed1 = Color(0xFF7D1B1C);
  static const Color plannerDarkRed2 = Color(0xFFC35F36);
}
