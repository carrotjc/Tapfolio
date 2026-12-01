import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The whole app's look (colors, font, shapes) in one place.
/// Screens never set colors themselves; they use `Theme.of(context)`.
///
/// Two versions: [dark] (the default brand look) and [light].
class AppTheme {
  AppTheme._();

  static const fontFamily = 'Sora';

  /// Corner sizes: modern and clean, not bubbly.
  static const radiusSmall = 12.0; // fields, buttons
  static const radiusLarge = 16.0; // cards
  static const radiusDialog = 20.0;

  static ThemeData get dark => _build(_darkScheme);
  static ThemeData get light => _build(_lightScheme);

  // Colors are set by hand (not generated) so the exact brand colors are used.
  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.electricBlue,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFF15265C),
    onPrimaryContainer: Color(0xFFDCE6FF),
    secondary: AppColors.electricViolet,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFF231C5C),
    onSecondaryContainer: Color(0xFFE4DEFF),
    tertiary: AppColors.electricViolet,
    onTertiary: Colors.white,
    error: AppColors.errorRedDark,
    onError: Colors.white,
    errorContainer: Color(0xFF3D1220),
    onErrorContainer: Color(0xFFFFD9DE),
    surface: AppColors.midnightNavy,
    onSurface: AppColors.softWhite,
    onSurfaceVariant: AppColors.mutedSilver,
    surfaceContainerLowest: AppColors.navyLowest,
    surfaceContainerLow: AppColors.navyLow,
    surfaceContainer: AppColors.deepNavy,
    surfaceContainerHigh: AppColors.navyHigh,
    surfaceContainerHighest: AppColors.navyHighest,
    outline: AppColors.navyOutline,
    outlineVariant: AppColors.navyBorder,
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
    secondary: AppColors.electricViolet,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFE6E0FF),
    onSecondaryContainer: Color(0xFF2A1A86),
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

    final small = BorderRadius.circular(radiusSmall);
    final smallShape = RoundedRectangleBorder(borderRadius: small);
    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: small,
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      // Transparent: each screen sits on BrandBackground (see app_routes).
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
      // Cards: a slightly lighter layer with a thin border, no shadow.
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLarge),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      // Text fields: filled, thin border, blue border when typing.
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: inputBorder(scheme.outlineVariant),
        enabledBorder: inputBorder(scheme.outlineVariant),
        disabledBorder: inputBorder(
          scheme.outlineVariant.withValues(alpha: .5),
        ),
        focusedBorder: inputBorder(scheme.primary, 1.5),
        errorBorder: inputBorder(scheme.error),
        focusedErrorBorder: inputBorder(scheme.error, 1.5),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        hintStyle: TextStyle(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
        ),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: smallShape,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: smallShape,
          side: BorderSide(color: scheme.outline),
          foregroundColor: scheme.onSurface,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: smallShape,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        extendedTextStyle: const TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusDialog),
          side: BorderSide(color: scheme.outlineVariant),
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
          borderRadius: small,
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w600,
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
          shape: smallShape,
          side: BorderSide(color: scheme.outlineVariant),
          selectedBackgroundColor: scheme.primaryContainer,
          selectedForegroundColor: scheme.onPrimaryContainer,
        ),
      ),
    );
  }

  /// Type hierarchy: bold, slightly tight headings; calm body text;
  /// semi-bold labels and buttons.
  static TextTheme _textTheme(TextTheme base, ColorScheme scheme) {
    TextStyle? heading(TextStyle? style, FontWeight weight) =>
        style?.copyWith(fontWeight: weight, letterSpacing: -0.5);

    return base.copyWith(
      displaySmall: heading(base.displaySmall, FontWeight.w700),
      headlineLarge: heading(base.headlineLarge, FontWeight.w700),
      headlineMedium: heading(base.headlineMedium, FontWeight.w700),
      headlineSmall: heading(base.headlineSmall, FontWeight.w600),
      titleLarge: heading(base.titleLarge, FontWeight.w600),
      titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      // Sora is already wide, so the default extra letter spacing is removed.
      bodyLarge: base.bodyLarge?.copyWith(height: 1.5, letterSpacing: 0),
      bodyMedium: base.bodyMedium?.copyWith(height: 1.45, letterSpacing: 0),
      bodySmall: base.bodySmall?.copyWith(
        color: scheme.onSurfaceVariant,
        letterSpacing: 0,
      ),
      labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}
