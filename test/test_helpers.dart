import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tapfolio_v1/app_routes.dart';
import 'package:tapfolio_v1/features/auth/auth_provider.dart';
import 'package:tapfolio_v1/features/auth/fake_auth_service.dart';
import 'package:tapfolio_v1/features/card/card_repository.dart';
import 'package:tapfolio_v1/features/card/fake_card_repository.dart';
import 'package:tapfolio_v1/features/nfc/sticker_service.dart';
import 'package:tapfolio_v1/theme/app_theme.dart';
import 'package:tapfolio_v1/theme/theme_controller.dart';

/// Starts the app the same way main.dart does, but with fake auth and data.
///
/// [screenSize] is in logical pixels. The default is a tall phone, so most
/// screens fit without scrolling.
///
/// It waits until everything is finished (including the startup
/// animation), unless [wait] is false.
Future<void> pumpApp(
  WidgetTester tester, {
  Size screenSize = const Size(540, 1200),
  bool wait = true,
  bool reduceMotion = true,
  StickerService? stickers,
}) async {
  tester.view.physicalSize = screenSize * 2;
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);

  // Tests run with the phone's "remove animations" setting on, so endless
  // animations (like the scan screen's searching pulse) stand still and
  // pumpAndSettle can finish. The startup-animation tests turn it off.
  if (reduceMotion) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  // Empty fake phone storage (used by "Remember me" on the login screen).
  SharedPreferences.setMockInitialValues({});

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        // No saved settings in tests: starts dark, nothing is stored.
        ChangeNotifierProvider(create: (_) => ThemeController()),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authService: FakeAuthService()),
        ),
        ChangeNotifierProvider<CardRepository>(
          create: (_) => FakeCardRepository(),
        ),
        // Pretend stickers, unless a test passes its own (e.g. fake NFC).
        Provider<StickerService>(
          create: (_) => stickers ?? PretendStickerService(),
        ),
      ],
      // Same theme setup as main.dart, so tests see the real app.
      child: Builder(
        builder: (context) => MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: context.watch<ThemeController>().mode,
          initialRoute: AppRoutes.home,
          routes: AppRoutes.routes,
        ),
      ),
    ),
  );
  if (wait) await settle(tester);
}

/// Signs in with the demo account and waits for the dashboard to load.
Future<void> signInAsDemo(WidgetTester tester) async {
  await tester.enterText(
    find.byType(TextFormField).at(0),
    FakeAuthService.demoEmail,
  );
  await tester.enterText(
    find.byType(TextFormField).at(1),
    FakeAuthService.demoPassword,
  );
  await tester.tap(find.text('Login'));
  await settle(tester);
}

/// From the dashboard: Scan -> "Use a pretend sticker" -> pick one ->
/// result screen.
Future<void> scanPretendTag(WidgetTester tester, String label) async {
  await tester.tap(find.text('Scan'));
  await settle(tester);
  // The button sits at the bottom edge, where a pop-up message (e.g.
  // "Signed in successfully.") could cover it.
  ScaffoldMessenger.of(tester.element(find.byType(Scaffold).last))
      .clearSnackBars();
  await settle(tester);
  await tester.tap(find.text('Use a pretend sticker'));
  await settle(tester);
  await tester.tap(find.text(label));
  await settle(tester);
}

/// From the dashboard: scan a blank sticker and open the "New portfolio" form.
Future<void> openNewPortfolioForm(WidgetTester tester) async {
  await scanPretendTag(tester, 'Blank sticker');
  await tester.tap(find.text('Register this sticker'));
  await settle(tester);
}

/// Finds a text field by its label, e.g. field('Full name *').
Finder field(String label) => find.widgetWithText(TextFormField, label);

/// Scrolls the screen until [finder] is built and visible.
/// Needed because scrolling lists only build what is on screen.
/// Use a negative [delta] to scroll up instead of down.
Future<void> scrollTo(
  WidgetTester tester,
  Finder finder, {
  double delta = 200,
}) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      delta,
      scrollable: _pageScrollable(),
    );
  }
  await tester.ensureVisible(finder);
  await settle(tester);
}

/// Scrolls to [finder], taps it and waits for everything to finish.
///
/// It first closes any pop-up message (SnackBar): a button at the very end
/// of a list sits at the bottom edge, where the message would cover it.
Future<void> tapScrolled(WidgetTester tester, Finder finder) async {
  ScaffoldMessenger.of(tester.element(find.byType(Scaffold).last))
      .clearSnackBars();
  await settle(tester);
  await scrollTo(tester, finder);
  await tester.tap(finder);
  await settle(tester);
}

/// The page's main scrolling list (not the small scroll areas inside
/// text fields). Uses the top screen's ListView when there is one.
Finder _pageScrollable() {
  final lists = find.byType(ListView);
  if (lists.evaluate().isEmpty) return find.byType(Scrollable).last;
  return find
      .descendant(of: lists.last, matching: find.byType(Scrollable))
      .first;
}

/// Waits until the screen is finished: animations done AND short timers
/// (the fake 0.3-0.8 s "network" delays) passed.
///
/// pumpAndSettle alone only waits while something is animating. With
/// "remove animations" on, spinners stand still, so a pending fake delay
/// would be skipped. Moving the clock forward 1 second covers those delays.
Future<void> settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}
