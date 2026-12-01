import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapfolio_v1/theme/app_theme.dart';
import 'package:tapfolio_v1/theme/tapfolio_logo.dart';

import 'test_helpers.dart';

void main() {
  for (final theme in [AppTheme.dark, AppTheme.light]) {
    testWidgets('logo pieces draw in ${theme.brightness.name} theme', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Scaffold(
            body: Column(
              children: [
                TapfolioMark(size: 64),
                TapfolioWordmark(height: 40),
                TapfolioAppIcon(size: 64),
                // Waves partly hidden, like during the startup animation.
                TapfolioMark(size: 64, waves: [1, 0.5, 0]),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      // 2 on their own + 1 inside the wordmark + 1 inside the app icon.
      expect(find.byType(TapfolioMark), findsNWidgets(4));
      expect(find.text('apfolio'), findsOneWidget);
    });
  }

  testWidgets('screen readers hear "Tapfolio", not "apfolio"', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: TapfolioWordmark())),
    );
    expect(find.bySemanticsLabel('Tapfolio'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('login screen shows the wordmark', (tester) async {
    await pumpApp(tester);
    expect(find.byType(TapfolioWordmark), findsOneWidget);
  });
}
