import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapfolio_v1/features/nfc/scan_pulse.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('blank sticker: register, save, write, back to dashboard', (
    tester,
  ) async {
    await pumpApp(tester);
    await signInAsDemo(tester);
    await scanPretendTag(tester, 'Blank sticker');

    expect(find.text('Not registered'), findsOneWidget);
    expect(find.text('The sticker is blank.'), findsOneWidget);

    await tester.tap(find.text('Register this sticker'));
    await settle(tester);
    expect(find.text('New portfolio'), findsOneWidget); // no overwrite dialog

    await tester.enterText(field('Full name *'), 'Sam Lee');
    await tapScrolled(tester, find.text('Create portfolio'));

    expect(find.text('Sticker registered'), findsOneWidget);
    expect(find.textContaining('/card/fake-card-4'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await settle(tester);
    expect(find.text('Sam Lee'), findsOneWidget);
  });

  testWidgets('sticker with other data asks before replacing', (tester) async {
    await pumpApp(tester);
    await signInAsDemo(tester);
    await scanPretendTag(tester, 'Sticker with other data');

    expect(find.text('Not registered'), findsOneWidget);
    expect(find.textContaining('example.com/menu'), findsWidgets);

    await tester.tap(find.text('Register this sticker'));
    await settle(tester);
    expect(find.text('Replace the data on this sticker?'), findsOneWidget);

    // Cancel: stay on the result, no form.
    await tester.tap(find.text('Cancel'));
    await settle(tester);
    expect(find.text('New portfolio'), findsNothing);

    // Replace: the form opens.
    await tester.tap(find.text('Register this sticker'));
    await settle(tester);
    await tester.tap(find.text('Replace'));
    await settle(tester);
    expect(find.text('New portfolio'), findsOneWidget);
  });

  testWidgets('sticker of a deleted portfolio is not registered', (
    tester,
  ) async {
    await pumpApp(tester);
    await signInAsDemo(tester);
    await scanPretendTag(tester, 'Sticker of a deleted portfolio');

    expect(find.text('Not registered'), findsOneWidget);
    expect(find.textContaining('does not exist anymore'), findsOneWidget);
  });

  testWidgets('my sticker offers Edit and View', (tester) async {
    await pumpApp(tester);
    await signInAsDemo(tester);
    await scanPretendTag(tester, 'My sticker');

    expect(find.text('Your sticker'), findsOneWidget);
    expect(find.text('Alex Rivera'), findsOneWidget);
    expect(find.text('Edit portfolio'), findsOneWidget);
    expect(find.text('View portfolio'), findsOneWidget);

    // Edit, save, and the result shows the new title.
    await tester.tap(find.text('Edit portfolio'));
    await settle(tester);
    await tester.enterText(field('Title'), 'Senior IT Student');
    await tester.pump();
    await tapScrolled(tester, find.text('Save changes'));
    expect(find.textContaining('Senior IT Student'), findsOneWidget);
  });

  testWidgets("someone else's sticker opens the view only", (tester) async {
    await pumpApp(tester);
    await signInAsDemo(tester);
    await scanPretendTag(tester, "Someone else's sticker");

    expect(find.text("Someone else's sticker"), findsWidgets);
    expect(find.text('Edit portfolio'), findsNothing);

    await tester.tap(find.text('View portfolio'));
    await settle(tester);
    expect(find.text('Jamie Cruz'), findsOneWidget);
    expect(find.text('View only'), findsOneWidget);
    expect(find.text('Edit portfolio'), findsNothing);
  });

  testWidgets('scan another goes back to the sticker list', (tester) async {
    await pumpApp(tester);
    await signInAsDemo(tester);
    await scanPretendTag(tester, 'My sticker');

    await tester.tap(find.text('Scan another sticker'));
    await settle(tester);
    expect(find.text('Hold your phone near the sticker'), findsOneWidget);
  });

  testWidgets('searching pulse moves, but stands still with reduced motion', (
    tester,
  ) async {
    // Normal phone: the rings keep rippling.
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ScanPulse())),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isTrue);

    // "Remove animations" on: still picture.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ScanPulse(key: ValueKey(2))),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.hasRunningAnimations, isFalse);
  });
}
