import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapfolio_v1/features/auth/fake_auth_service.dart';

import 'test_helpers.dart';

Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Settings'));
  await settle(tester);
}

void main() {
  testWidgets('settings shows the account email and demo mode', (tester) async {
    await pumpApp(tester);
    await signInAsDemo(tester);
    await openSettings(tester);

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text(FakeAuthService.demoEmail), findsOneWidget);
    expect(find.text('Demo mode'), findsOneWidget);
  });

  testWidgets('sign out: Cancel stays, confirm goes to login', (tester) async {
    await pumpApp(tester);
    await signInAsDemo(tester);
    await openSettings(tester);

    await tester.tap(find.text('Sign out'));
    await settle(tester);
    expect(find.text('Sign out?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(find.text('Settings'), findsOneWidget); // still signed in

    await tester.tap(find.text('Sign out'));
    await settle(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Sign out'));
    await settle(tester);

    expect(find.text('Your portfolio is one tap away.'), findsOneWidget);
    expect(find.text('Signed out.'), findsOneWidget);
  });

  testWidgets('how it works and about open', (tester) async {
    await pumpApp(tester);
    await signInAsDemo(tester);
    await openSettings(tester);

    await tester.tap(find.text('How Tapfolio works'));
    await settle(tester);
    expect(
      find.textContaining('The sticker stores only that link'),
      findsOneWidget,
    );
    await tester.tap(find.text('Got it'));
    await settle(tester);

    await tester.tap(find.text('About Tapfolio'));
    await settle(tester);
    expect(find.text('Your portfolio on an NFC sticker.'), findsOneWidget);
    expect(find.text('View licenses'), findsOneWidget);
  });
}
