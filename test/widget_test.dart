import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapfolio_v1/features/auth/fake_auth_service.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('login form shows errors for empty fields', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Login'));
    await tester.pump();

    expect(find.text('Enter your email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('wrong password shows an error message', (tester) async {
    await pumpApp(tester);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      FakeAuthService.demoEmail,
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong-password');
    await tester.tap(find.text('Login'));
    await settle(tester);

    expect(find.text('Email or password is incorrect.'), findsOneWidget);
    expect(
      find.text('Your portfolio is one tap away.'),
      findsOneWidget,
    ); // still on login
  });

  testWidgets('demo login shows my portfolios, sign out returns to login', (
    tester,
  ) async {
    await pumpApp(tester);
    await signInAsDemo(tester);

    expect(find.text('My portfolios'), findsOneWidget);
    expect(find.textContaining('2 portfolios'), findsOneWidget);
    expect(find.text('Alex Rivera'), findsNWidgets(2));
    // Someone else's portfolio must NOT be in my list.
    expect(find.text('Jamie Cruz'), findsNothing);

    // Sign out lives in Settings and asks first.
    await tester.tap(find.byTooltip('Settings'));
    await settle(tester);
    await tester.tap(find.text('Sign out'));
    await settle(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Sign out'));
    await settle(tester);

    expect(find.text('Your portfolio is one tap away.'), findsOneWidget);
  });

  testWidgets('delete asks first, then removes the portfolio', (tester) async {
    await pumpApp(tester);
    await signInAsDemo(tester);

    // Cancel: nothing is deleted.
    await tester.tap(find.byTooltip('Options').first);
    await settle(tester);
    await tester.tap(find.text('Delete'));
    await settle(tester);
    expect(find.text('Delete this portfolio?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(find.textContaining('2 portfolios'), findsOneWidget);

    // Confirm: one portfolio is removed.
    await tester.tap(find.byTooltip('Options').first);
    await settle(tester);
    await tester.tap(find.text('Delete'));
    await settle(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await settle(tester);

    expect(find.text('Portfolio deleted.'), findsOneWidget);
    expect(find.textContaining('1 portfolio'), findsOneWidget);
  });

  testWidgets('register checks that passwords match', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Create an account'));
    await settle(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'new@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret1');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret2');
    await tester.tap(find.text('Create account'));
    await tester.pump();

    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  testWidgets('new account opens an empty dashboard', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Create an account'));
    await settle(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'new@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret1');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret1');
    await tester.tap(find.text('Create account'));
    await settle(tester);

    expect(find.text('No portfolios yet'), findsOneWidget);
  });
}
