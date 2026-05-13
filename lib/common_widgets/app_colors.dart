import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // --- Option 1: Creator Noir + Electric Mint ---

  // Light Theme Tokens
  static const Color lightPrimary = Color(0xFF123C69);
  static const Color lightSecondary = Color(0xFF5B2A86);
  static const Color lightAccent = Color(0xFF00C2A8);
  static const Color lightBackground = Color(0xFFF7F8F4);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFF1F4EF);
  static const Color lightTextPrimary = Color(0xFF0E1726);
  static const Color lightTextSecondary = Color(0xFF617080);
  static const Color lightBorder = Color(0xFFDDE5DF);

  // Dark Theme Tokens
  static const Color darkPrimary = Color(0xFF7AB8FF);
  static const Color darkSecondary = Color(0xFFB794F6);
  static const Color darkAccent = Color(0xFF27E0C0);
  static const Color darkBackground = Color(0xFF07111F);
  static const Color darkSurface = Color(0xFF0E1A2B);
  static const Color darkCard = Color(0xFF132337);
  static const Color darkTextPrimary = Color(0xFFF4F7FA);
  static const Color darkTextSecondary = Color(0xFFA7B4C2);
  static const Color darkBorder = Color(0xFF23384F);

  // Shared Semantic Colors
  static const Color success = Color(0xFF2FB344);
  static const Color warning = Color(0xFFE9A227);
  static const Color error = Color(0xFFE5484D);
  static const Color info = Color(0xFF2F80ED);
  static const Color occupied = Color(0xFFB794F6); // Using darkSecondary for occupied

  // --- Main Application Palette (Mapped to Dark Theme for current UI) ---
  
  static const Color background = darkBackground;
  static const Color background2 = darkSurface;
  static const Color cardBackground = darkCard;
  static const Color surface = darkSurface;
  static const Color elevated = Color(0xFF1E2E42); // Custom elevated between surface and card

  static const Color textPrimary = darkTextPrimary;
  static const Color textSecondary = darkTextSecondary;
  static const Color textTertiary = Color(0xFF8B9BB4);
  static const Color textDisabled = Color(0xFF5E6F8A);
  static const Color textLight = Color(0x80F4F7FA);
  static const Color primaryText = textPrimary;
  static const Color primaryTextLight = textSecondary;

  static const Color primary = darkAccent; // Mapped to Accent as per guide for CTAs/FABs

  // Gradients
  static const List<Color> cta1Gradient = [
    Color(0xFF27E0C0),
    Color(0xFF7AB8FF),
  ];
  static const List<Color> cat1Gradient = cta1Gradient;
  
  static const List<Color> cta2Gradient = [
    Color(0xFFB794F6),
    Color(0xFF7AB8FF),
  ];
  static const List<Color> cat2Gradient = cta2Gradient;
  
  static const List<Color> cardGradient = [
    Color(0xFF0E1A2B),
    Color(0xFF132337),
  ];
  static const List<Color> card2Gradient = [
    Color(0xFF132337),
    Color(0xFF1E2E42),
  ];

  static const Color primaryGradientStart = Color(0xFF27E0C0);
  static const Color primaryGradientEnd = Color(0xFF7AB8FF);

  // Borders / dividers
  static const Color border = darkBorder;
  static const Color borderMuted = Color(0xFF1B2B3D);
  static const Color divider = Color(0x1AFFFFFF);

  // Shadow
  static const Color shadow = Color(0x40000000);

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
  static const Color ctaSecondary = darkPrimary;

  static const Color accent1 = primary;
  static const Color accent2 = darkPrimary;
  static const Color disabled = textDisabled;

  static const Color textFieldBackground = background;

  static const Color ctaPrimaryGradientStart = primaryGradientStart;
  static const Color ctaPrimaryGradientEnd = primaryGradientEnd;
  static const Color ctaSecondaryGradientStart = Color(0xFFB794F6);
  static const Color ctaSecondaryGradientEnd = Color(0xFF7AB8FF);

  // Legacy names from prompt
  static const Color sageMint = background;
  static const Color coralRose = primary;
  static const Color lavenderMist = surface;
  static const Color deepCharcoal = textPrimary;
  static const Color warmGray = textSecondary;

  // Vibrant Palette (for Analytics/Charts) - Adjusted to match Option 1 tone
  static const Color vibrantCyan = Color(0xFF00E5FF);
  static const Color vibrantPink = Color(0xFFFF4081);
  static const Color vibrantYellow = Color(0xFFBAFF00);
  static const Color vibrantOrange = Color(0xFFFFAB00);
  static const Color vibrantPurple = Color(0xFFB794F6);
  static const Color vibrantBlue = Color(0xFF7AB8FF);
  static const Color vibrantGreen = Color(0xFF27E0C0);

  // Planner Palette
  static const Color plannerBlue1 = Color(0xFF7AB8FF);
  static const Color plannerBlue2 = Color(0xFF2F80ED);
  static const Color plannerRed1 = Color(0xFFE5484D);
  static const Color plannerRed2 = Color(0xFFB71C1C);
  static const Color plannerDarkRed1 = Color(0xFF7D1B1C);
  static const Color plannerDarkRed2 = Color(0xFFC35F36);
}
