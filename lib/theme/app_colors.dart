import 'package:flutter/material.dart';

/// Tapfolio brand colors. Use these names instead of raw hex values.
///
/// Dark look (the default): a black background with soft blue glows,
/// dark-grey pill-shaped fields, and one bright blue for main actions.
class AppColors {
  AppColors._(); // only constants, never created

  // ---- Brand colors ----
  static const electricBlue = Color(0xFF2A69FE); // main actions, links
  static const glowBlue = Color(0xFF567CEA); // background glows
  static const electricViolet = Color(0xFF6246F5); // small secondary accents
  static const softWhite = Color(0xFFF4F6FF); // text on dark, light bg
  static const mutedSilver = Color(0xFFA4A4A4); // placeholders, extra text

  // Navy: text color in light mode, and the app icon's background.
  static const midnightNavy = Color(0xFF080D20);
  static const deepNavy = Color(0xFF101A36);

  // ---- Background gradient (top to bottom) ----
  static const navyTop = Color(0xFF0B1A3D); // dark mode, top of the screen
  static const offWhiteTop = Color(0xFFF8F9FD); // light mode, top
  static const offWhiteBottom = Color(0xFFECEFF7); // light mode, bottom

  // ---- Glass (dark mode): see-through white layers ----
  static const glassFill = Color(0x12FFFFFF); // white at 7%
  static const glassBorder = Color(0x1FFFFFFF); // white at 12%
  static const glassButton = Color(0x1AFFFFFF); // white at 10%, round buttons
  static const inkCircle = Color(0xFF0D1426); // dark circle of PillButton

  // ---- Dark theme: black and greys, layered from darkest to lightest ----
  static const black = Color(0xFF000000); // page background
  static const darkLowest = Color(0xFF050505);
  static const darkLow = Color(0xFF0E0E0E);
  static const darkCard = Color(0xFF141414); // cards
  static const graphite = Color(0xFF1C1C1C); // text fields (from the design)
  static const darkHighest = Color(0xFF262626);
  static const darkBorder = Color(0xFF262626); // subtle borders
  static const darkOutline = Color(0xFF3D3D3D);

  // Light theme: muted silver is too pale on white for reading, so light
  // mode uses a darker grey-blue for extra text.
  static const slate = Color(0xFF5A6380);
  static const lightBorder = Color(0xFFDCE0EE);
  static const lightOutline = Color(0xFFB9C0D6);
  static const lightHigh = Color(0xFFE9ECF8);
  static const lightHighest = Color(0xFFDFE3F3);

  // Status colors.
  static const errorRedDark = Color(0xFFFF5A6E);
  static const errorRedLight = Color(0xFFD92D47);
}
