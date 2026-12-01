import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tapfolio_v1/theme/app_colors.dart';
import 'package:tapfolio_v1/theme/app_theme.dart';
import 'package:tapfolio_v1/theme/theme_controller.dart';

import 'test_helpers.dart';

void main() {
  group('ThemeController', () {
    test('starts in dark mode', () {
      expect(ThemeController().mode, ThemeMode.dark);
    });

    test('saves the choice and loads it again after a restart', () async {
      SharedPreferences.setMockInitialValues({}); // empty fake storage
      final prefs = await SharedPreferences.getInstance();

      ThemeController(prefs: prefs).setMode(ThemeMode.light);

      // A new controller = the app starting again.
      expect(ThemeController(prefs: prefs).mode, ThemeMode.light);
    });

    test('unknown saved value falls back to dark', () async {
      SharedPreferences.setMockInitialValues({'themeMode': 'purple'});
      final prefs = await SharedPreferences.getInstance();
      expect(ThemeController(prefs: prefs).mode, ThemeMode.dark);
    });
  });

  test('themes use the exact brand colors and the Sora font', () {
    final dark = AppTheme.dark;
    expect(dark.colorScheme.surface, AppColors.midnightNavy);
    expect(dark.colorScheme.surfaceContainer, AppColors.deepNavy);
    expect(dark.colorScheme.primary, AppColors.electricBlue);
    expect(dark.colorScheme.secondary, AppColors.electricViolet);
    expect(dark.colorScheme.onSurface, AppColors.softWhite);
    expect(dark.colorScheme.onSurfaceVariant, AppColors.mutedSilver);
    expect(dark.textTheme.bodyMedium?.fontFamily, 'Sora');

    final light = AppTheme.light;
    expect(light.brightness, Brightness.light);
    expect(light.colorScheme.surface, AppColors.softWhite);
    expect(light.colorScheme.primary, AppColors.electricBlue);
  });

  testWidgets('Settings switch changes the app to light and back', (
    tester,
  ) async {
    await pumpApp(tester);
    await signInAsDemo(tester);

    Brightness brightness() =>
        Theme.of(tester.element(find.text('My portfolios'))).brightness;
    expect(brightness(), Brightness.dark); // default

    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    await tester.tap(find.text('Light'));
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    expect(brightness(), Brightness.light);

    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    await tester.tap(find.text('Dark'));
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    expect(brightness(), Brightness.dark);
  });
}
