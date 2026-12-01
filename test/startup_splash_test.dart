import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapfolio_v1/features/splash/startup_splash.dart';
import 'package:tapfolio_v1/theme/tapfolio_logo.dart';

import 'test_helpers.dart';

final splash = find.byKey(const Key('startup-splash'));

void main() {
  testWidgets('plays at start, then the app is usable', (tester) async {
    await pumpApp(tester, wait: false, reduceMotion: false);
    await tester.pump(const Duration(milliseconds: 1500)); // mid-animation

    expect(splash, findsOneWidget);
    // The app is already loading underneath (not waiting for the splash).
    expect(find.text('Your portfolio is one tap away.'), findsOneWidget);

    await tester.pump(StartupSplash.duration); // past the end
    // Not settle(): with animations on, the background glows drift
    // forever, so "wait until nothing moves" would never finish.
    await tester.pump(const Duration(seconds: 1));
    expect(splash, findsNothing);

    // Taps work again.
    await tester.tap(find.text('Login'));
    await tester.pump();
    expect(find.text('Enter your email.'), findsOneWidget);
  });

  testWidgets('taps are blocked while the animation plays', (tester) async {
    await pumpApp(tester, wait: false, reduceMotion: false);
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('Login'), warnIfMissed: false);
    await tester.pump();
    expect(find.text('Enter your email.'), findsNothing);
    await tester.pump(StartupSplash.duration); // let the splash finish
  });

  testWidgets('"remove animations" setting gives a short still version', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await pumpApp(tester, wait: false);
    await tester.pump(const Duration(milliseconds: 50));

    // Full logo straight away: all letters, no movement needed.
    final wordmark = tester.widget<TapfolioWordmark>(
      find.descendant(of: splash, matching: find.byType(TapfolioWordmark)),
    );
    expect(wordmark.lettersReveal, 1);

    // Gone after the short duration (much shorter than the full one).
    await tester.pump(StartupSplash.reducedDuration);
    await tester.pump();
    expect(splash, findsNothing);
  });

  testWidgets('does not replay after signing in and out', (tester) async {
    await pumpApp(tester);
    await signInAsDemo(tester);
    expect(splash, findsNothing);

    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    await tester.tap(find.text('Sign out'));
    await settle(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Sign out'));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Your portfolio is one tap away.'), findsOneWidget);
    expect(splash, findsNothing); // back on login, no animation again
    await settle(tester);
  });
}
