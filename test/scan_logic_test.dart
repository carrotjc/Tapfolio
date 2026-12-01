import 'package:flutter_test/flutter_test.dart';
import 'package:tapfolio_v1/app_config.dart';
import 'package:tapfolio_v1/features/card/fake_card_repository.dart';
import 'package:tapfolio_v1/features/nfc/scan_logic.dart';

void main() {
  group('cardIdFromUrl', () {
    test('reads the id from a Tapfolio link', () {
      expect(cardIdFromUrl('${publicCardBaseUrl}abc123'), 'abc123');
    });

    test('returns null for blank or non-Tapfolio data', () {
      expect(cardIdFromUrl(null), isNull);
      expect(cardIdFromUrl(''), isNull);
      expect(cardIdFromUrl('https://example.com/card/abc123'), isNull);
      expect(cardIdFromUrl(publicCardBaseUrl), isNull); // no id
      expect(cardIdFromUrl('${publicCardBaseUrl}a/b'), isNull);
    });
  });

  group('checkTag', () {
    const me = FakeCardRepository.currentUserId;

    Future<ScanResult> check(String? url) =>
        checkTag(tagUrl: url, repository: FakeCardRepository(), myUserId: me);

    test('blank sticker is unregistered with nothing to overwrite', () async {
      final result = await check(null);
      expect(result.outcome, ScanOutcome.unregistered);
      expect(result.existingData, isNull);
    });

    test('other data is unregistered and must be confirmed', () async {
      final result = await check('https://example.com/menu');
      expect(result.outcome, ScanOutcome.unregistered);
      expect(result.existingData, 'https://example.com/menu');
    });

    test('unknown Tapfolio id is unregistered', () async {
      final result = await check('${publicCardBaseUrl}deleted-123');
      expect(result.outcome, ScanOutcome.unregistered);
      expect(result.existingData, isNotNull);
    });

    test('my card is mine', () async {
      final result = await check('${publicCardBaseUrl}fake-card-1');
      expect(result.outcome, ScanOutcome.mine);
      expect(result.card?.id, 'fake-card-1');
    });

    test("another user's card is someoneElse", () async {
      final result = await check('${publicCardBaseUrl}fake-card-3');
      expect(result.outcome, ScanOutcome.someoneElse);
      expect(result.card?.fullName, 'Jamie Cruz');
    });
  });
}
