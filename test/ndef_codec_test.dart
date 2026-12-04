import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nfc_manager/ndef_record.dart';
import 'package:tapfolio_v1/app_config.dart';
import 'package:tapfolio_v1/features/nfc/ndef_codec.dart';

NdefRecord _text(String text) => NdefRecord(
  typeNameFormat: TypeNameFormat.wellKnown,
  type: Uint8List.fromList('T'.codeUnits),
  identifier: Uint8List(0),
  // status byte (language length 2) + "en" + text
  payload: Uint8List.fromList([2, ...'en'.codeUnits, ...utf8.encode(text)]),
);

void main() {
  test('a Tapfolio link is stored with the short "https://" code', () {
    final record = uriRecord('${publicCardBaseUrl}abc123');

    expect(record.typeNameFormat, TypeNameFormat.wellKnown);
    expect(String.fromCharCodes(record.type), 'U');
    expect(record.payload.first, 4); // 4 = "https://"
    expect(
      utf8.decode(record.payload.sublist(1)),
      'tapfolio-cd6af.web.app/card/abc123',
    );
  });

  test('the longest matching start is used ("https://www.")', () {
    expect(uriRecord('https://www.example.com').payload.first, 2);
    expect(uriRecord('mailto:a@b.com').payload.first, 6);
    expect(uriRecord('weird:thing').payload.first, 0); // no short code
  });

  test('writing then reading gives back the same link', () {
    const url = '${publicCardBaseUrl}xYz789';
    expect(describeRecords([uriRecord(url)]), url);
  });

  test('describes what is on a sticker', () {
    expect(describeRecords([]), isNull); // blank
    expect(describeRecords([_text('Table 5')]), 'Text: Table 5');
    expect(
      describeRecords([
        NdefRecord(
          typeNameFormat: TypeNameFormat.media,
          type: Uint8List.fromList('text/vcard'.codeUnits),
          identifier: Uint8List(0),
          payload: Uint8List.fromList([1, 2, 3]),
        ),
      ]),
      'Other data',
    );
    // A link wins over text when both are on the sticker.
    expect(
      describeRecords([_text('hi'), uriRecord('https://example.com')]),
      'https://example.com',
    );
  });

  test('broken payloads do not crash', () {
    expect(decodeUri(Uint8List(0)), isNull);
    expect(decodeUri(Uint8List.fromList([4, 0xff, 0xfe])), isNull);
    expect(decodeText(Uint8List.fromList([50])), isNull);
  });
}
