import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Global theme state for static constant compatibility
  static bool isDark = false;

  // --- Option 1: Creator Noir + Electric Mint ---

  // Light Theme Tokens
  static const Color lightPrimary = Color(0xFF123C69);
  static const Color lightSecondary = Color(0xFF5B2A86);
  static const Color lightAccent = Color(0xFF00C2A8);
  static const Color lightBackground = Color(0xFFF7F8F4);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFF1F4EF);
  static const Color lightTextPrimary = Color(0xFF0E1726);
  static const Color lightTextSecondary = Color(0xFF475569); // Darker Slate gray
  static const Color lightTextTertiary = Color(0xFF64748B);  // Medium Slate gray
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
  static const Color darkTextTertiary = Color(0xFF8B9BB4);
  static const Color darkBorder = Color(0xFF23384F);

  // Shared Semantic Colors
  static const Color success = Color(0xFF2FB344);
  static const Color warning = Color(0xFFE9A227);
  static const Color error = Color(0xFFE5484D);
  static const Color info = Color(0xFF2F80ED);

  // --- Dynamic Getters for Codebase Compatibility ---
  
  static Color get background => isDark ? darkBackground : lightBackground;
  static Color get background2 => isDark ? darkSurface : lightSurface;
  static Color get cardBackground => isDark ? darkCard : lightCard;
  static Color get surface => isDark ? darkSurface : lightSurface;
  static Color get elevated => isDark ? const Color(0xFF1E2E42) : const Color(0xFFF0F2F5);

  static Color get textPrimary => isDark ? darkTextPrimary : lightTextPrimary;
  static Color get textSecondary => isDark ? darkTextSecondary : lightTextSecondary;
  static Color get textTertiary => isDark ? darkTextTertiary : lightTextTertiary;
  static Color get textDisabled => isDark ? const Color(0xFF5E6F8A) : const Color(0xFF94A3B8);
  static Color get textLight => isDark ? const Color(0x80F4F7FA) : const Color(0x800E1726);
  
  static Color get primary => isDark ? darkAccent : lightAccent;

  // Gradients
  static List<Color> get cta1Gradient => isDark 
    ? [const Color(0xFF27E0C0), const Color(0xFF7AB8FF)]
    : [const Color(0xFF123C69), const Color(0xFF00C2A8)];
    
  static List<Color> get cat1Gradient => cta1Gradient;
  
  static List<Color> get cta2Gradient => isDark
    ? [const Color(0xFFB794F6), const Color(0xFF7AB8FF)]
    : [const Color(0xFF5B2A86), const Color(0xFF00C2A8)];
    
  static List<Color> get cat2Gradient => cta2Gradient;
  
  static List<Color> get cardGradient => isDark
    ? [const Color(0xFF0E1A2B), const Color(0xFF132337)]
    : [const Color(0xFFF7F8F4), const Color(0xFFF1F4EF)];
    
  static List<Color> get card2Gradient => isDark
    ? [const Color(0xFF132337), const Color(0xFF1E2E42)]
    : [const Color(0xFFF1F4EF), const Color(0xFFFFFFFF)];

  // Borders / dividers
  static Color get border => isDark ? darkBorder : lightBorder;
  static Color get borderMuted => isDark ? const Color(0xFF1B2B3D) : const Color(0xFFDDE5DF);
  static Color get divider => isDark ? const Color(0x1AFFFFFF) : const Color(0x26123C69);

  // Shadow
  static Color get shadow => isDark ? const Color(0x40000000) : const Color(0x1A000000);

  // Common colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);

  static Color get appleButtonColor => isDark ? white : black;
  static Color get appleButtonTextColor => isDark ? black : white;

  // Compatibility aliases
  static Color get text1 => textPrimary;
  static Color get text2 => textSecondary;
  static Color get accent1 => primary;
  static Color get accent2 => isDark ? darkPrimary : lightPrimary;
  static Color get textFieldBackground => background;
  static Color get occupied => isDark ? darkSecondary : lightSecondary;

  // Vibrant Palette (for Analytics/Charts)
  static const Color vibrantCyan = Color(0xFF00E5FF);
  static const Color vibrantPink = Color(0xFFFF4081);
  static const Color vibrantYellow = Color(0xFFBAFF00);
  static const Color vibrantOrange = Color(0xFFFFAB00);
  static const Color vibrantPurple = Color(0xFFB794F6);
  static const Color vibrantBlue = Color(0xFF7AB8FF);
  static const Color vibrantGreen = Color(0xFF27E0C0);

  // Planner Palette
  static Color get plannerBlue1 => isDark ? darkPrimary : lightPrimary;
  static Color get plannerBlue2 => isDark ? const Color(0xFF2F80ED) : const Color(0xFF123C69);
  static Color get plannerRed1 => isDark ? const Color(0xFFE5484D) : const Color(0xFFB71C1C);
  static Color get plannerRed2 => isDark ? const Color(0xFFB71C1C) : const Color(0xFF7D1B1C);
  static Color get plannerDarkRed1 => isDark ? const Color(0xFF7D1B1C) : const Color(0xFFB71C1C);
  static Color get plannerDarkRed2 => isDark ? const Color(0xFFC35F36) : const Color(0xFFE5484D);

  // Theme Data Generation
  static ThemeData getLightTheme() {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: lightPrimary,
      scaffoldBackgroundColor: lightBackground,
      cardColor: lightCard,
      dividerColor: lightBorder,
      colorScheme: const ColorScheme.light(
        primary: lightPrimary,
        secondary: lightSecondary,
        surface: lightSurface,
        error: error,
        onPrimary: white,
        onSecondary: white,
        onSurface: lightTextPrimary,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: lightBackground,
        selectedItemColor: lightPrimary,
        unselectedItemColor: lightTextTertiary,
        type: BottomNavigationBarType.fixed,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: lightBackground,
        foregroundColor: lightTextPrimary,
        elevation: 0,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: lightTextPrimary),
        bodyMedium: TextStyle(color: lightTextPrimary),
        titleLarge: TextStyle(color: lightTextPrimary, fontWeight: FontWeight.bold),
      ),
      useMaterial3: true,
    );
  }

  static ThemeData getDarkTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: darkPrimary,
      scaffoldBackgroundColor: darkBackground,
      cardColor: darkCard,
      dividerColor: darkBorder,
      colorScheme: const ColorScheme.dark(
        primary: darkPrimary,
        secondary: darkSecondary,
        surface: darkSurface,
        error: error,
        onPrimary: darkBackground,
        onSecondary: white,
        onSurface: darkTextPrimary,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: darkBackground,
        selectedItemColor: darkPrimary,
        unselectedItemColor: darkTextTertiary,
        type: BottomNavigationBarType.fixed,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        foregroundColor: darkTextPrimary,
        elevation: 0,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: darkTextPrimary),
        bodyMedium: TextStyle(color: darkTextPrimary),
        titleLarge: TextStyle(color: darkTextPrimary, fontWeight: FontWeight.bold),
      ),
      useMaterial3: true,
    );
  }
}
