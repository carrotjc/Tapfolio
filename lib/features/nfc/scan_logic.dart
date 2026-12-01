import '../../app_config.dart';
import '../card/card_model.dart';
import '../card/card_repository.dart';

/// The three possible answers after reading a sticker.
enum ScanOutcome { unregistered, mine, someoneElse }

/// What the scan screen needs to show after a sticker is read.
class ScanResult {
  const ScanResult({
    required this.outcome,
    required this.message,
    this.card,
    this.existingData,
  });

  final ScanOutcome outcome;

  /// Short explanation for the user, e.g. "The sticker is blank."
  final String message;

  /// The portfolio, for `mine` and `someoneElse`. Null for `unregistered`.
  final CardModel? card;

  /// What is already on an unregistered sticker (null when blank).
  /// If this is not null we must ask before overwriting it.
  final String? existingData;
}

/// Gets the portfolio id out of a Tapfolio link.
///   "https://tapfolio-cd6af.web.app/card/abc123"  -> "abc123"
///   "https://example.com"                          -> null (not Tapfolio)
///   null / ""                                      -> null (blank sticker)
String? cardIdFromUrl(String? url) {
  if (url == null) return null;
  final text = url.trim();
  if (!text.startsWith(publicCardBaseUrl)) return null;
  final id = text.substring(publicCardBaseUrl.length);
  if (id.isEmpty || id.contains('/') || id.contains('?')) return null;
  return id;
}

/// Decides what a sticker is, from the link that was read from it.
///
/// Unregistered when: the sticker is blank, OR the link is not a Tapfolio
/// link, OR the Tapfolio id is not in the database (e.g. it was deleted).
/// Otherwise the owner decides: me -> `mine`, anyone else -> `someoneElse`.
Future<ScanResult> checkTag({
  required String? tagUrl,
  required CardRepository repository,
  required String myUserId,
}) async {
  final hasData = tagUrl != null && tagUrl.trim().isNotEmpty;
  if (!hasData) {
    return const ScanResult(
      outcome: ScanOutcome.unregistered,
      message: 'The sticker is blank.',
    );
  }

  final id = cardIdFromUrl(tagUrl);
  if (id == null) {
    return ScanResult(
      outcome: ScanOutcome.unregistered,
      message: 'The sticker has data, but it is not a Tapfolio link.',
      existingData: tagUrl,
    );
  }

  final card = await repository.getCard(id);
  if (card == null) {
    return ScanResult(
      outcome: ScanOutcome.unregistered,
      message:
          'The sticker has a Tapfolio link, but that portfolio '
          'does not exist anymore.',
      existingData: tagUrl,
    );
  }

  if (card.ownerId == myUserId) {
    return ScanResult(
      outcome: ScanOutcome.mine,
      message: 'This sticker is registered to you.',
      card: card,
    );
  }
  return ScanResult(
    outcome: ScanOutcome.someoneElse,
    message: 'This sticker belongs to someone else. You can view it only.',
    card: card,
  );
}
