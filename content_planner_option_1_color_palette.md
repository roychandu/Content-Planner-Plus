# Content Planner+ Color Palette — Option 1

## Palette Name

**Creator Noir + Electric Mint**

This palette gives **Content Planner+** a premium, fast, creator-focused identity.  
It is designed for a **local-first productivity app** where the UI should feel instant, clean, modern, and professional.

---

## Design Direction

| Quality | Description |
|---|---|
| Brand Feel | Premium, focused, creator-friendly |
| UI Personality | Clean, fast, interactive, modern |
| Best For | Idea management, creator dashboard, planning tools, analytics, premium export features |
| Main Visual Mood | Deep navy + electric mint + soft purple |
| Theme Support | Light theme and dark theme |

---

# Light Theme

## Light Theme Color Tokens

| UI Role | Color Name | Hex Code | Usage |
|---|---|---:|---|
| Primary | Deep Creator Navy | `#123C69` | App bar, primary buttons, selected navigation, strong headings |
| Secondary | Royal Creator Purple | `#5B2A86` | Creative highlights, secondary actions, premium UI accents |
| Accent | Electric Mint | `#00C2A8` | FAB, progress indicators, active chips, interactive elements |
| Background | Soft Planner Canvas | `#F7F8F4` | Main app background |
| Surface | Clean White | `#FFFFFF` | Screens, modals, bottom sheets |
| Card | Soft Mint Gray | `#F1F4EF` | Idea cards, dashboard cards, subtle sections |
| Text Primary | Ink Navy | `#0E1726` | Main text, titles, important content |
| Text Secondary | Slate Gray | `#617080` | Descriptions, hints, secondary labels |
| Border | Mist Border | `#DDE5DF` | Dividers, outlines, card borders |
| Success | Positive Green | `#2FB344` | Completed status, success messages |
| Warning | Creator Amber | `#E9A227` | Premium badge, warnings, attention states |
| Error | Action Red | `#E5484D` | Errors, delete actions, failed states |
| Info | Focus Blue | `#2F80ED` | Informational messages, links, helper states |

---

## Light Theme Usage Guide

| Component | Recommended Color |
|---|---:|
| App background | `#F7F8F4` |
| App bar title | `#123C69` |
| Primary button background | `#123C69` |
| Primary button text | `#FFFFFF` |
| Floating action button | `#00C2A8` |
| Selected chip | `#123C69` |
| Selected chip text | `#FFFFFF` |
| Unselected chip background | `#FFFFFF` |
| Idea card background | `#FFFFFF` or `#F1F4EF` |
| Card border | `#DDE5DF` |
| Main text | `#0E1726` |
| Secondary text | `#617080` |
| Premium badge | `#E9A227` |
| Progress highlight | `#00C2A8` |
| Bottom nav active item | `#123C69` |
| Bottom nav inactive item | `#617080` |

---

# Dark Theme

## Dark Theme Color Tokens

| UI Role | Color Name | Hex Code | Usage |
|---|---|---:|---|
| Primary | Soft Electric Blue | `#7AB8FF` | Active navigation, app title, primary highlights |
| Secondary | Soft Royal Purple | `#B794F6` | Creative accents, secondary highlights |
| Accent | Luminous Mint | `#27E0C0` | FAB, CTA buttons, progress indicators, active states |
| Background | Creator Noir | `#07111F` | Main dark app background |
| Surface | Deep Navy Surface | `#0E1A2B` | Screens, sheets, elevated surfaces |
| Card | Elevated Navy Card | `#132337` | Idea cards, analytics cards, dashboard widgets |
| Text Primary | Frost White | `#F4F7FA` | Main text, titles, high-priority content |
| Text Secondary | Cool Slate | `#A7B4C2` | Descriptions, metadata, secondary labels |
| Border | Muted Navy Border | `#23384F` | Dividers, outlines, card borders |
| Success | Positive Green | `#2FB344` | Completed status, success messages |
| Warning | Creator Amber | `#E9A227` | Premium badge, warnings, attention states |
| Error | Action Red | `#E5484D` | Errors, delete actions, failed states |
| Info | Focus Blue | `#2F80ED` | Informational messages, links, helper states |

---

## Dark Theme Usage Guide

| Component | Recommended Color |
|---|---:|
| App background | `#07111F` |
| App bar title | `#7AB8FF` |
| Primary button background | `#27E0C0` |
| Primary button text | `#07111F` |
| Floating action button | `#27E0C0` |
| Selected chip | `#7AB8FF` |
| Selected chip text | `#07111F` |
| Unselected chip background | `#132337` |
| Idea card background | `#132337` |
| Card border | `#23384F` |
| Main text | `#F4F7FA` |
| Secondary text | `#A7B4C2` |
| Premium badge | `#E9A227` |
| Progress highlight | `#27E0C0` |
| Bottom nav active item | `#27E0C0` |
| Bottom nav inactive item | `#A7B4C2` |

---

# Semantic Colors

These colors can be shared across both light and dark themes.

| Semantic Role | Hex Code | Usage |
|---|---:|---|
| Success | `#2FB344` | Success messages, completed tasks, synced status |
| Warning | `#E9A227` | Warnings, premium badge, attention states |
| Error | `#E5484D` | Errors, delete actions, failed sync |
| Info | `#2F80ED` | Info messages, links, helper states |

---

# Suggested Gradients

## Light Theme CTA Gradient

Use for primary CTA buttons, onboarding highlights, and premium creator moments.

```dart
const creatorGradient = LinearGradient(
  colors: [
    Color(0xFF123C69),
    Color(0xFF00C2A8),
  ],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
```

## Dark Theme CTA Gradient

Use for dark mode call-to-action buttons and highlighted creator actions.

```dart
const darkCreatorGradient = LinearGradient(
  colors: [
    Color(0xFF27E0C0),
    Color(0xFF7AB8FF),
  ],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
```

---

# Flutter Color Constants

```dart
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Light Theme
  static const lightPrimary = Color(0xFF123C69);
  static const lightSecondary = Color(0xFF5B2A86);
  static const lightAccent = Color(0xFF00C2A8);
  static const lightBackground = Color(0xFFF7F8F4);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFF1F4EF);
  static const lightTextPrimary = Color(0xFF0E1726);
  static const lightTextSecondary = Color(0xFF617080);
  static const lightBorder = Color(0xFFDDE5DF);

  // Dark Theme
  static const darkPrimary = Color(0xFF7AB8FF);
  static const darkSecondary = Color(0xFFB794F6);
  static const darkAccent = Color(0xFF27E0C0);
  static const darkBackground = Color(0xFF07111F);
  static const darkSurface = Color(0xFF0E1A2B);
  static const darkCard = Color(0xFF132337);
  static const darkTextPrimary = Color(0xFFF4F7FA);
  static const darkTextSecondary = Color(0xFFA7B4C2);
  static const darkBorder = Color(0xFF23384F);

  // Shared Semantic Colors
  static const success = Color(0xFF2FB344);
  static const warning = Color(0xFFE9A227);
  static const error = Color(0xFFE5484D);
  static const info = Color(0xFF2F80ED);
}
```

---

# Flutter Theme Mapping Suggestion

## Light Theme Mapping

```dart
final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: AppColors.lightBackground,
  primaryColor: AppColors.lightPrimary,
  cardColor: AppColors.lightCard,
  colorScheme: const ColorScheme.light(
    primary: AppColors.lightPrimary,
    secondary: AppColors.lightSecondary,
    surface: AppColors.lightSurface,
    error: AppColors.error,
  ),
);
```

## Dark Theme Mapping

```dart
final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: AppColors.darkBackground,
  primaryColor: AppColors.darkPrimary,
  cardColor: AppColors.darkCard,
  colorScheme: const ColorScheme.dark(
    primary: AppColors.darkPrimary,
    secondary: AppColors.darkSecondary,
    surface: AppColors.darkSurface,
    error: AppColors.error,
  ),
);
```

---

# Final Recommendation

Use **Creator Noir + Electric Mint** as the main brand palette for Content Planner+.

It works well because:

- **Deep navy** communicates trust, structure, and professionalism.
- **Electric mint** makes the app feel fast, interactive, and modern.
- **Purple** adds creator-focused personality without making the UI too playful.
- **Soft neutral backgrounds** keep the app comfortable for daily planning.
- **Dark mode** feels premium and polished, which supports advanced creator and premium features.
