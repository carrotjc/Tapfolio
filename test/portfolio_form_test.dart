import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('create: full name is required', (tester) async {
    await pumpApp(tester);
    await signInAsDemo(tester);

    await openNewPortfolioForm(tester);
    expect(find.text('New portfolio'), findsOneWidget);

    await tapScrolled(tester, find.text('Create portfolio'));

    expect(find.text('Enter your full name.'), findsOneWidget);
    expect(find.text('Please fix the highlighted fields.'), findsOneWidget);
  });

  testWidgets('create: bad optional fields show errors', (tester) async {
    await pumpApp(tester);
    await signInAsDemo(tester);
    await openNewPortfolioForm(tester);

    await tester.enterText(field('Full name *'), 'Sam Lee');
    await tester.enterText(field('Email'), 'not-an-email');
    await tester.enterText(field('Phone'), '12ab');
    await tester.enterText(field('Website'), 'no dot');
    await tapScrolled(tester, find.text('Create portfolio'));

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Use only numbers, spaces and + - ( ).'), findsOneWidget);
    expect(find.text('A web address cannot contain spaces.'), findsOneWidget);
  });

  testWidgets('links: added link needs a title and a valid address', (
    tester,
  ) async {
    await pumpApp(tester);
    await signInAsDemo(tester);
    await openNewPortfolioForm(tester);

    await tester.enterText(field('Full name *'), 'Sam Lee');
    await tapScrolled(tester, find.text('Add link'));
    expect(find.text('Link 1'), findsOneWidget);

    await tester.enterText(field('Link address'), 'not a link');
    await tapScrolled(tester, find.text('Create portfolio'));

    expect(find.text('Give this link a title, like GitHub.'), findsOneWidget);
    expect(find.text('A web address cannot contain spaces.'), findsOneWidget);
  });

  testWidgets('links: remove button deletes the link', (tester) async {
    await pumpApp(tester);
    await signInAsDemo(tester);
    await openNewPortfolioForm(tester);

    await tapScrolled(tester, find.text('Add link'));
    await tapScrolled(tester, find.text('Add link'));
    expect(find.text('Link 2'), findsOneWidget);

    await tapScrolled(tester, find.byTooltip('Remove link').first);
    expect(find.text('Link 2'), findsNothing);
    expect(find.text('Link 1'), findsOneWidget);
  });

  testWidgets('links: saved link shows in the view with its own title', (
    tester,
  ) async {
    await pumpApp(tester);
    await signInAsDemo(tester);

    // Edit the photographer card (it has no links yet) and add one.
    await tester.tap(find.text('Freelance Photographer'));
    await settle(tester);
    await tapScrolled(tester, find.text('Edit portfolio'));
    await tapScrolled(tester, find.text('Add link'));
    await tester.enterText(field('Link title'), 'My Behance');
    await tester.enterText(field('Link address'), 'behance.net/alex');
    await tapScrolled(tester, find.text('Save changes'));

    await scrollTo(tester, find.text('My Behance'));
    expect(find.text('Links'), findsOneWidget);
    expect(find.text('https://behance.net/alex'), findsOneWidget);
  });

  testWidgets('create: saved portfolio appears on the dashboard', (
    tester,
  ) async {
    await pumpApp(tester);
    await signInAsDemo(tester);
    await openNewPortfolioForm(tester);

    await tester.enterText(field('Full name *'), 'Sam Lee');
    await tester.enterText(field('Title'), 'Web Developer');
    await tapScrolled(tester, find.text('Create portfolio'));

    // Back on the scan screen, which "writes" the sticker.
    expect(find.text('Sticker registered'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await settle(tester);

    expect(find.text('My portfolios'), findsOneWidget); // back on dashboard
    expect(find.text('Sam Lee'), findsOneWidget);
    expect(find.textContaining('3 portfolios'), findsOneWidget);
  });

  testWidgets('edit: form starts filled, saved change shows in the list', (
    tester,
  ) async {
    await pumpApp(tester);
    await signInAsDemo(tester);

    await tester.tap(find.byTooltip('Options').first);
    await settle(tester);
    await tester.tap(find.text('Edit'));
    await settle(tester);

    expect(find.text('Edit portfolio'), findsOneWidget);
    expect(find.text('Alex Rivera'), findsOneWidget); // pre-filled name

    // Save is disabled until something changes.
    final saveButton = find.widgetWithText(FilledButton, 'Save changes');
    await scrollTo(tester, saveButton);
    expect(tester.widget<FilledButton>(saveButton).onPressed, isNull);

    // Back up to the Title field (the form is long), change it.
    await scrollTo(tester, field('Title'), delta: -200);
    await tester.enterText(field('Title'), 'Senior IT Student');
    await tester.pump();
    await scrollTo(tester, saveButton);
    expect(tester.widget<FilledButton>(saveButton).onPressed, isNotNull);

    await tapScrolled(tester, saveButton);

    expect(find.text('Changes saved.'), findsOneWidget);
    expect(find.textContaining('Senior IT Student'), findsOneWidget);
  });

  testWidgets('back with unsaved changes asks to discard', (tester) async {
    await pumpApp(tester);
    await signInAsDemo(tester);
    await openNewPortfolioForm(tester);

    await tester.enterText(field('Full name *'), 'Half done');
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await settle(tester);

    expect(find.text('Discard changes?'), findsOneWidget);

    await tester.tap(find.text('Keep editing'));
    await settle(tester);
    expect(find.text('New portfolio'), findsOneWidget); // still here

    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tester.tap(find.text('Discard'));
    await settle(tester);

    expect(find.text('Not registered'), findsOneWidget); // back on scan
    expect(find.text('Half done'), findsNothing); // nothing was saved
  });
}
