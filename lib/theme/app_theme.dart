import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'pill_input_border.dart';

/// The whole app's look (colors, font, shapes) in one place.
/// Screens never set colors themselves; they use `Theme.of(context)`.
///
/// Two versions: [dark] (the default brand look) and [light].
class AppTheme {
  AppTheme._();

  static const fontFamily = 'Poppins';

  /// Corner sizes. Fields and buttons are full "pills"; cards are softly
  /// rounded.
  static const radiusPill = 30.0; // text fields, buttons
  static const radiusSmall = 14.0; // menus, small boxes
  static const radiusLarge = 28.0; // cards (glass)
  static const radiusDialog = 28.0;

  /// Height of the main buttons (same as the design's fields).
  static const buttonHeight = 58.0;

  static ThemeData get dark => _build(_darkScheme);
  static ThemeData get light => _build(_lightScheme);

  // Colors are set by hand (not generated) so the exact brand colors are used.
  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.electricBlue,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFF13285E),
    onPrimaryContainer: Color(0xFFDCE6FF),
    secondary: AppColors.glowBlue,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFF1B2850),
    onSecondaryContainer: Color(0xFFDDE5FF),
    tertiary: AppColors.electricViolet,
    onTertiary: Colors.white,
    error: AppColors.errorRedDark,
    onError: Colors.white,
    errorContainer: Color(0xFF3D1220),
    onErrorContainer: Color(0xFFFFD9DE),
    surface: AppColors.black,
    onSurface: Colors.white,
    onSurfaceVariant: AppColors.mutedSilver,
    surfaceContainerLowest: AppColors.darkLowest,
    surfaceContainerLow: AppColors.darkLow,
    surfaceContainer: AppColors.darkCard,
    surfaceContainerHigh: AppColors.graphite,
    surfaceContainerHighest: AppColors.darkHighest,
    outline: AppColors.darkOutline,
    outlineVariant: AppColors.darkBorder,
    inverseSurface: AppColors.softWhite,
    onInverseSurface: AppColors.midnightNavy,
    inversePrimary: Color(0xFF0A3DB8),
    shadow: Colors.black,
    scrim: Colors.black,
  );

  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.electricBlue,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFDDE7FF),
    onPrimaryContainer: Color(0xFF0A2A80),
    secondary: AppColors.glowBlue,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFE2E8FF),
    onSecondaryContainer: Color(0xFF16307A),
    tertiary: AppColors.electricViolet,
    onTertiary: Colors.white,
    error: AppColors.errorRedLight,
    onError: Colors.white,
    errorContainer: Color(0xFFFFE0E4),
    onErrorContainer: Color(0xFF5C0A18),
    surface: AppColors.softWhite,
    onSurface: AppColors.midnightNavy,
    onSurfaceVariant: AppColors.slate,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Colors.white,
    surfaceContainer: Colors.white,
    surfaceContainerHigh: AppColors.lightHigh,
    surfaceContainerHighest: AppColors.lightHighest,
    outline: AppColors.lightOutline,
    outlineVariant: AppColors.lightBorder,
    inverseSurface: AppColors.midnightNavy,
    onInverseSurface: AppColors.softWhite,
    inversePrimary: Color(0xFF9DB9FF),
    shadow: Colors.black,
    scrim: Colors.black,
  );

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
    );

    final isDark = scheme.brightness == Brightness.dark;
    const pill = StadiumBorder();
    final smallShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusSmall),
    );
    PillInputBorder ring(Color color, [double width = 1.5]) => PillInputBorder(
      borderSide: BorderSide(color: color, width: width),
    );
    const buttonText = TextStyle(
      fontFamily: fontFamily,
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );

    return base.copyWith(
      // Transparent: each screen sits on AppBackground (see app_routes).
      scaffoldBackgroundColor: Colors.transparent,
      textTheme: _textTheme(base.textTheme, scheme),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      // Cards (for any plain Card): dark = see-through glass with a thin
      // white border; light = white with a soft shadow. GlassCard adds the
      // background blur on top of this look.
      cardTheme: CardThemeData(
        color: isDark ? AppColors.glassFill : Colors.white,
        elevation: isDark ? 0 : 3,
        shadowColor: AppColors.midnightNavy.withValues(alpha: 0.25),
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLarge),
          side: isDark
              ? const BorderSide(color: AppColors.glassBorder)
              : BorderSide.none,
        ),
      ),
      // Text fields: grey pills with no border; a blue ring while typing.
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        // Dark: see-through white (looks dark grey on the dark gradient).
        fillColor: isDark ? AppColors.glassFill : Colors.white,
        contentPadding: const EdgeInsets.fromLTRB(24, 13, 24, 13),
        border: const PillInputBorder(),
        enabledBorder: const PillInputBorder(),
        disabledBorder: const PillInputBorder(),
        focusedBorder: ring(scheme.primary),
        errorBorder: ring(scheme.error, 1),
        focusedErrorBorder: ring(scheme.error),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        floatingLabelStyle: TextStyle(color: scheme.primary),
        hintStyle: TextStyle(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
        ),
        // Space so error and helper texts line up with the text inside.
        errorStyle: const TextStyle(height: 1.3),
        helperStyle: TextStyle(color: scheme.onSurfaceVariant),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(buttonHeight),
          shape: pill,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        // The "secondary action": a see-through pill with a thin border.
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(buttonHeight),
          shape: pill,
          backgroundColor: isDark
              ? AppColors.glassFill
              : AppColors.midnightNavy.withValues(alpha: 0.04),
          side: BorderSide(
            color: isDark ? AppColors.glassBorder : AppColors.lightOutline,
          ),
          foregroundColor: scheme.onSurface,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: pill,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        shape: pill,
        extendedTextStyle: const TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        side: BorderSide(color: scheme.onSurface, width: 1.2),
      ),
      dialogTheme: DialogThemeData(
        // Solid (a dialog must be easy to read), navy to match the glass.
        backgroundColor: isDark ? const Color(0xFF0E1630) : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusDialog),
          side: BorderSide(
            color: isDark ? AppColors.glassBorder : AppColors.lightBorder,
          ),
        ),
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusSmall),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: scheme.onInverseSurface,
        ),
        shape: smallShape,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        side: BorderSide(color: scheme.outlineVariant),
        shape: pill,
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: scheme.onSurface,
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        shape: smallShape,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: pill,
          side: BorderSide(color: scheme.outlineVariant),
          selectedBackgroundColor: scheme.primary,
          selectedForegroundColor: scheme.onPrimary,
        ),
      ),
    );
  }

  /// Type scale:
  /// - display (40-48): big light headings with tight letter spacing;
  /// - title (20-24): medium weight;
  /// - body (14): 70% strength, so headings stand out;
  /// - caption (12): 50% strength, for small extra facts.
  static TextTheme _textTheme(TextTheme base, ColorScheme scheme) {
    TextStyle? display(TextStyle? style, double size) => style?.copyWith(
      fontSize: size,
      fontWeight: FontWeight.w300,
      letterSpacing: -1.5,
      height: 1.1,
    );
    TextStyle? title(TextStyle? style, double size) => style?.copyWith(
      fontSize: size,
      fontWeight: FontWeight.w500,
      letterSpacing: -0.3,
    );

    return base.copyWith(
      displayLarge: display(base.displayLarge, 48),
      displayMedium: display(base.displayMedium, 44),
      displaySmall: display(base.displaySmall, 40),
      headlineLarge: title(base.headlineLarge, 28),
      headlineMedium: title(base.headlineMedium, 26),
      headlineSmall: title(base.headlineSmall, 24),
      titleLarge: title(base.titleLarge, 20),
      titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      bodyLarge: base.bodyLarge?.copyWith(height: 1.5, letterSpacing: 0),
      bodyMedium: base.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.45,
        letterSpacing: 0,
        color: scheme.onSurface.withValues(alpha: 0.7),
      ),
      bodySmall: base.bodySmall?.copyWith(
        fontSize: 12,
        letterSpacing: 0,
        color: scheme.onSurface.withValues(alpha: 0.5),
      ),
      labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}
