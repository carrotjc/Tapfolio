import 'package:flutter/material.dart';

/// Tapfolio brand colors. Use these names instead of raw hex values.
///
/// Usage: navy for backgrounds, blue for main actions and highlights,
/// violet for secondary accents, white for readable text, silver for
/// supporting text.
class AppColors {
  AppColors._(); // only constants, never created

  // ---- The 6 brand colors ----
  static const midnightNavy = Color(0xFF080D20); // main dark background
  static const deepNavy = Color(0xFF101A36); // cards / raised surfaces
  static const electricBlue = Color(0xFF286BFF); // main actions
  static const electricViolet = Color(0xFF6246F5); // secondary accents
  static const softWhite = Color(0xFFF4F6FF); // text on dark, light bg
  static const mutedSilver = Color(0xFF929BB5); // supporting text on dark

  // ---- Extra shades built from the brand colors ----
  // Dark theme: layers between midnight navy and deep navy, so surfaces can
  // sit "above" each other without heavy shadows.
  static const navyLowest = Color(0xFF060A19);
  static const navyLow = Color(0xFF0B1329);
  static const navyHigh = Color(0xFF16224A);
  static const navyHighest = Color(0xFF1C2A57);
  static const navyBorder = Color(0xFF243256); // subtle borders
  static const navyOutline = Color(0xFF3A4770);

  // Light theme: muted silver is too pale on white for reading, so light
  // mode uses a darker version of it.
  static const slate = Color(0xFF5A6380);
  static const lightBorder = Color(0xFFDCE0EE);
  static const lightOutline = Color(0xFFB9C0D6);
  static const lightHigh = Color(0xFFE9ECF8);
  static const lightHighest = Color(0xFFDFE3F3);

  // Status colors (kept close to the brand palette).
  static const errorRedDark = Color(0xFFFF5A6E);
  static const errorRedLight = Color(0xFFD92D47);
}
