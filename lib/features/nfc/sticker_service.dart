/// What the scan screen needs from an NFC sticker reader/writer.
///
/// There are two versions, like the auth service and the repository:
/// - [PretendStickerService]: no NFC (Chrome, emulator, tests). The scan
///   screen shows a list of pretend stickers instead.
/// - `NfcStickerService`: the real phone NFC (nfc_sticker_service.dart).
/// The scan screen only uses this type, so it works with both.
abstract class StickerService {
  /// True = no real NFC; the scan screen offers pretend stickers.
  bool get isPretend;

  /// Can this phone use NFC right now?
  Future<NfcStatus> status();

  /// Waits until a sticker is held to the phone, then reads it.
  /// Throws [StickerCancelled] if [cancel] is called while waiting,
  /// or [StickerException] if the sticker could not be read.
  Future<StickerRead> read();

  /// Waits until a sticker is held to the phone, then writes [url] to it
  /// as a link (NDEF URI record). The sticker is never locked.
  ///
  /// [sameStickerId] = the id of the sticker that was scanned before. A
  /// different sticker is refused, because the user only agreed to replace
  /// the data on *that* one.
  Future<void> writeUrl(String url, {String? sameStickerId});

  /// Stops waiting for a sticker (e.g. the user left the screen).
  Future<void> cancel();
}

/// The answer of [StickerService.status].
enum NfcStatus {
  /// NFC is on.
  ready,

  /// The phone has NFC, but it is turned off in the settings.
  off,

  /// The phone has no NFC at all.
  notSupported,
}

/// What was read from a sticker.
class StickerRead {
  const StickerRead({required this.content, this.stickerId});

  /// The link on the sticker, a short description of other data
  /// (e.g. "Text: hello"), or null when the sticker is blank.
  final String? content;

  /// The sticker's own serial number (null when unknown).
  final String? stickerId;
}

/// A sticker problem with a friendly message, e.g. "This sticker is locked."
class StickerException implements Exception {
  const StickerException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Thrown when waiting for a sticker was stopped on purpose.
class StickerCancelled implements Exception {
  const StickerCancelled();
}

/// No real NFC: used in Chrome and in the tests. Writing just waits a
/// moment, like a real write would.
class PretendStickerService implements StickerService {
  @override
  bool get isPretend => true;

  @override
  Future<NfcStatus> status() async => NfcStatus.ready;

  /// Not used: the scan screen shows the pretend sticker list instead.
  @override
  Future<StickerRead> read() {
    throw UnsupportedError('Pick a pretend sticker instead.');
  }

  @override
  Future<void> writeUrl(String url, {String? sameStickerId}) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
  }

  @override
  Future<void> cancel() async {}
}
