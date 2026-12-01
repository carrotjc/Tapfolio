import 'package:flutter_test/flutter_test.dart';
import 'package:tapfolio_v1/features/card/card_model.dart';
import 'package:tapfolio_v1/features/card/fake_card_repository.dart';

void main() {
  const me = FakeCardRepository.currentUserId;

  test('myCards only returns my portfolios', () async {
    final repo = FakeCardRepository();
    final cards = await repo.myCards(me);
    expect(cards, isNotEmpty);
    expect(cards.every((card) => card.ownerId == me), isTrue);
  });

  test('getCard returns null for an unknown id', () async {
    final repo = FakeCardRepository();
    expect(await repo.getCard('does-not-exist'), isNull);
  });

  test('create, update and delete work', () async {
    final repo = FakeCardRepository();

    final created = await repo.createCard(
      const CardModel(id: '', ownerId: me, fullName: 'Test Person'),
    );
    expect(created.id, isNotEmpty);
    expect((await repo.getCard(created.id))?.fullName, 'Test Person');

    await repo.updateCard(created.copyWith(title: 'Tester'));
    expect((await repo.getCard(created.id))?.title, 'Tester');

    await repo.deleteCard(created.id);
    expect(await repo.getCard(created.id), isNull);
  });
}
