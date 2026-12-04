import 'package:flutter_test/flutter_test.dart';
import 'package:tapfolio_v1/app_config.dart';
import 'package:tapfolio_v1/features/nfc/sticker_service.dart';

import 'test_helpers.dart';

/// Acts like the phone's real NFC (isPretend = false), but the test decides
/// what each "tap" returns. No phone needed.
class _FakeNfc implements StickerService {
  NfcStatus nfcStatus = NfcStatus.ready;

  /// What the next read returns (or throws).
  StickerRead nextRead = const StickerRead(content: null, stickerId: 'AA01');
  Object? readError;

  /// Error for the next write (null = write works).
  Object? writeError;

  final writes = <(String url, String? sameStickerId)>[];
  int reads = 0;

  @override
  bool get isPretend => false;

  @override
  Future<NfcStatus> status() async => nfcStatus;

  @override
  Future<StickerRead> read() async {
    reads++;
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final error = readError;
    if (error != null) throw error;
    return nextRead;
  }

  @override
  Future<void> writeUrl(String url, {String? sameStickerId}) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final error = writeError;
    writeError = null; // only fail once
    if (error != null) throw error;
    writes.add((url, sameStickerId));
  }

  @override
  Future<void> cancel() async {}
}

Future<void> _openScan(WidgetTester tester, _FakeNfc nfc) async {
  await pumpApp(tester, stickers: nfc);
  await signInAsDemo(tester);
  await tester.tap(find.text('Scan'));
  await settle(tester);
}

void main() {
  testWidgets('NFC turned off: explains it, Try again works after', (
    tester,
  ) async {
    final nfc = _FakeNfc()..nfcStatus = NfcStatus.off;
    await _openScan(tester, nfc);

    expect(find.text('Cannot scan right now'), findsOneWidget);
    expect(find.textContaining('NFC is turned off'), findsOneWidget);
    expect(find.text('Use a pretend sticker'), findsNothing);

    nfc.nfcStatus = NfcStatus.ready;
    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(find.text('Not registered'), findsOneWidget); // blank sticker read
  });

  testWidgets('phone without NFC says so', (tester) async {
    final nfc = _FakeNfc()..nfcStatus = NfcStatus.notSupported;
    await _openScan(tester, nfc);
    expect(find.textContaining('does not have NFC'), findsOneWidget);
  });

  testWidgets('real flow: blank sticker -> form -> written to SAME sticker', (
    tester,
  ) async {
    final nfc = _FakeNfc();
    await _openScan(tester, nfc);

    expect(find.text('Not registered'), findsOneWidget);
    await tester.tap(find.text('Register this sticker'));
    await settle(tester);
    await tester.enterText(field('Full name *'), 'Sam Lee');
    await tapScrolled(tester, find.text('Create portfolio'));

    expect(find.text('Sticker registered'), findsOneWidget);
    expect(nfc.writes, [('${publicCardBaseUrl}fake-card-4', 'AA01')]);
  });

  testWidgets('write fails: message, then Register retries without the form', (
    tester,
  ) async {
    final nfc = _FakeNfc()
      ..writeError = const StickerException('This sticker is locked.');
    await _openScan(tester, nfc);

    await tester.tap(find.text('Register this sticker'));
    await settle(tester);
    await tester.enterText(field('Full name *'), 'Sam Lee');
    await tapScrolled(tester, find.text('Create portfolio'));

    expect(find.textContaining('This sticker is locked.'), findsOneWidget);
    expect(
      find.textContaining('Your saved portfolio "Sam Lee"'),
      findsOneWidget,
    );
    expect(nfc.writes, isEmpty);

    await tester.tap(find.text('Register this sticker'));
    await settle(tester);
    expect(find.text('New portfolio'), findsNothing); // no form again
    expect(find.text('Sticker registered'), findsOneWidget);
    expect(nfc.writes.single.$1, '${publicCardBaseUrl}fake-card-4');
  });

  testWidgets('a sticker with a text note asks before replacing', (
    tester,
  ) async {
    final nfc = _FakeNfc()
      ..nextRead = const StickerRead(content: 'Text: Table 5');
    await _openScan(tester, nfc);

    expect(find.textContaining('Table 5'), findsWidgets);
    await tester.tap(find.text('Register this sticker'));
    await settle(tester);
    expect(find.text('Replace the data on this sticker?'), findsOneWidget);
  });

  testWidgets('read error shows the message and can try again', (tester) async {
    final nfc = _FakeNfc()
      ..readError = const StickerException(
        'The sticker moved away. Hold it still and try again.',
      );
    await _openScan(tester, nfc);

    expect(find.textContaining('The sticker moved away'), findsOneWidget);

    nfc.readError = null;
    await tester.tap(find.text('Try again'));
    await settle(tester);
    expect(find.text('Not registered'), findsOneWidget);
  });

  testWidgets('my own sticker is recognised with real NFC too', (tester) async {
    final nfc = _FakeNfc()
      ..nextRead = const StickerRead(
        content: '${publicCardBaseUrl}fake-card-1',
        stickerId: 'BB02',
      );
    await _openScan(tester, nfc);
    expect(find.text('Your sticker'), findsOneWidget);
  });
}
