import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapfolio_v1/app_routes.dart';
import 'package:tapfolio_v1/features/card/card_model.dart';
import 'package:tapfolio_v1/features/card/fake_card_repository.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('tapping my card opens the view with an Edit button', (
    tester,
  ) async {
    await pumpApp(tester);
    await signInAsDemo(tester);

    await tester.tap(find.text('IT Student · Sample University'));
    await settle(tester);

    expect(find.text('Portfolio'), findsOneWidget); // app bar title
    expect(find.text('alex.rivera@example.com'), findsOneWidget);
    expect(find.text('0912 345 6789'), findsOneWidget);
    expect(find.text('Your portfolio'), findsOneWidget);
    expect(
      find.text('https://tapfolio-cd6af.web.app/card/fake-card-1'),
      findsOneWidget,
    );
    expect(find.text('Edit portfolio'), findsOneWidget);
  });

  testWidgets('links are shown with their titles', (tester) async {
    await pumpApp(tester);
    await signInAsDemo(tester);

    await tester.tap(find.text('IT Student · Sample University'));
    await settle(tester);
    await scrollTo(tester, find.text('LinkedIn'));

    expect(find.text('Links'), findsOneWidget);
    expect(find.text('GitHub'), findsOneWidget);
    expect(
      find.text('https://linkedin.com/in/alex-rivera-sample'),
      findsOneWidget,
    );
  });

  testWidgets('empty fields are hidden', (tester) async {
    await pumpApp(tester);
    await signInAsDemo(tester);

    // The photographer card has no phone and no website.
    await tester.tap(find.text('Freelance Photographer'));
    await settle(tester);

    expect(find.text('photos@example.com'), findsOneWidget);
    expect(find.text('Phone'), findsNothing);
    expect(find.text('Website'), findsNothing);
    expect(find.text('Links'), findsNothing);
  });

  testWidgets('tapping a detail copies it', (tester) async {
    // Catch what the app sends to the clipboard.
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );

    await pumpApp(tester);
    await signInAsDemo(tester);
    await tester.tap(find.text('IT Student · Sample University'));
    await settle(tester);

    await tester.tap(find.text('alex.rivera@example.com'));
    await settle(tester);

    expect(copied, 'alex.rivera@example.com');
    expect(find.text('Email copied.'), findsOneWidget);
  });

  testWidgets('edit from the view shows the new values', (tester) async {
    await pumpApp(tester);
    await signInAsDemo(tester);
    await tester.tap(find.text('IT Student · Sample University'));
    await settle(tester);

    await tapScrolled(tester, find.text('Edit portfolio'));
    await tester.enterText(field('Title'), 'Senior IT Student');
    await tester.pump();
    await tapScrolled(tester, find.text('Save changes'));

    expect(find.text('Portfolio'), findsOneWidget); // back on the view
    expect(find.text('Senior IT Student · Sample University'), findsOneWidget);
  });

  testWidgets("someone else's portfolio has no Edit button", (tester) async {
    await pumpApp(tester);
    await signInAsDemo(tester);

    // Open the view directly, like the scan screen will in Step 6.
    const otherCard = CardModel(
      id: 'fake-card-3',
      ownerId: FakeCardRepository.otherUserId,
      fullName: 'Jamie Cruz',
      title: 'Graphic Designer',
    );
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed(AppRoutes.portfolioView, arguments: otherCard);
    await settle(tester);

    expect(find.text('Jamie Cruz'), findsOneWidget);
    expect(find.text('View only'), findsOneWidget);
    expect(find.text('Edit portfolio'), findsNothing);
  });
}
