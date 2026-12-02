import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapfolio_v1/app_routes.dart';
import 'package:tapfolio_v1/features/auth/fake_auth_service.dart';
import 'package:tapfolio_v1/features/card/card_model.dart';
import 'package:tapfolio_v1/features/card/fake_card_repository.dart';
import 'package:tapfolio_v1/features/card/portfolio_link.dart';

import 'test_helpers.dart';

/// Responsive layout check.
///
/// Opens every screen on a very small phone and on a wide desktop window.
/// If anything does not fit (the yellow/black "overflow" stripes), Flutter
/// reports an error and the test fails automatically.

/// Worst case: every field at its maximum length.
final longCard = CardModel(
  id: 'fake-card-1',
  ownerId: FakeCardRepository.currentUserId,
  fullName: 'Maximiliano Alexander Bartholomew Dela Cruz Santos Jr. II',
  title: 'Senior Full-Stack Software Engineering Student and Tutor',
  organization: 'University of Very Long Names and Extra Long Campus Title',
  email: 'a.very.long.email.address.for.testing@example-university.edu.ph',
  phone: '+63 (912) 345-6789',
  website: 'https://example.com/a/very/long/path/to/my/portfolio/page',
  bio: 'x ' * 100,
  links: [
    for (var i = 1; i <= 5; i++)
      PortfolioLink(
        title: 'Very Long Link Title Number $i!',
        url: 'https://example.com/a/very/long/path/number/$i/for/testing/links',
      ),
  ],
  updatedAt: DateTime(2026, 11, 16),
);

const sizes = {
  'small phone (320 x 568)': Size(320, 568),
  'wide desktop (1440 x 900)': Size(1440, 900),
};

NavigatorState navigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator).first);

/// Opens a route, lets it draw, then closes it again.
Future<void> visit(WidgetTester tester, String route, {Object? args}) async {
  navigator(tester).pushNamed(route, arguments: args);
  await settle(tester);
  navigator(tester).pop();
  await settle(tester);
}

/// Taps something even if it is below the visible area (scrolls first).
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  // Lists only build what is on screen, so scroll until the item exists.
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      100,
      scrollable: find.byType(Scrollable).last,
    );
  }
  await tester.ensureVisible(finder);
  await settle(tester);
  await tester.tap(finder);
  await settle(tester);
}

void main() {
  for (final entry in sizes.entries) {
    testWidgets('every screen fits on a ${entry.key}', (tester) async {
      await pumpApp(tester, screenSize: entry.value);

      // Login and register (not signed in yet).
      expect(find.text('Your portfolio is one tap away.'), findsOneWidget);
      await visit(tester, AppRoutes.register);

      // Sign in.
      await tester.enterText(
        find.byType(TextFormField).at(0),
        FakeAuthService.demoEmail,
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        FakeAuthService.demoPassword,
      );
      await tapVisible(tester, find.text('Login'));
      expect(find.text('My portfolios'), findsOneWidget);

      // Every other screen, with the longest possible portfolio.
      await visit(tester, AppRoutes.portfolioView, args: longCard);
      await visit(tester, AppRoutes.portfolioForm, args: longCard);
      await visit(tester, AppRoutes.portfolioForm); // empty "New portfolio"
      await visit(tester, AppRoutes.settings);

      // Scan screen and each kind of result.
      navigator(tester).pushNamed(AppRoutes.scan);
      await settle(tester);
      for (final tag in [
        'Blank sticker',
        'Sticker with other data',
        'My sticker',
        "Someone else's sticker",
      ]) {
        await tapVisible(tester, find.text('Use a pretend sticker'));
        await tapVisible(tester, find.text(tag));
        await tapVisible(tester, find.text('Scan another sticker'));
      }
    });
  }
}
