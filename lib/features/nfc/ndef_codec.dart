import 'dart:convert';
import 'dart:typed_data';

import 'package:nfc_manager/ndef_record.dart';

/// Turning a link into the bytes stored on a sticker, and back.
///
/// Stickers store data as an "NDEF message" (a list of records). A link is
/// a "URI record": type `U`, and a payload whose first byte is a short code
/// for the start of the link (4 = "https://"), followed by the rest of the
/// link. Phones open these links in the browser when the sticker is tapped.
///
/// This file has no plugin calls, so it can be unit tested.

/// Makes the record that is written to the sticker for [url].
NdefRecord uriRecord(String url) {
  // Use the longest matching short code, to save space on the sticker.
  var code = 0;
  for (var i = 1; i < uriPrefixes.length; i++) {
    final prefix = uriPrefixes[i];
    if (url.startsWith(prefix) && prefix.length > uriPrefixes[code].length) {
      code = i;
    }
  }
  final rest = utf8.encode(url.substring(uriPrefixes[code].length));
  return NdefRecord(
    typeNameFormat: TypeNameFormat.wellKnown,
    type: Uint8List.fromList([0x55]), // "U" = URI
    identifier: Uint8List(0),
    payload: Uint8List.fromList([code, ...rest]),
  );
}

/// What a sticker holds, as one line of text for the scan screen:
/// - the first link, if there is one
/// - otherwise "Text: ..." for a text record
/// - otherwise "Other data"
/// Null when there are no records at all (a blank sticker).
String? describeRecords(List<NdefRecord> records) {
  if (records.isEmpty) return null;

  for (final record in records) {
    if (_isWellKnown(record, 'U')) {
      final url = decodeUri(record.payload);
      if (url != null && url.isNotEmpty) return url;
    }
  }
  for (final record in records) {
    if (_isWellKnown(record, 'T')) {
      final text = decodeText(record.payload);
      if (text != null && text.isNotEmpty) return 'Text: $text';
    }
  }
  // Only empty records = blank.
  if (records.every((r) => r.typeNameFormat == TypeNameFormat.empty)) {
    return null;
  }
  return 'Other data';
}

bool _isWellKnown(NdefRecord record, String type) {
  return record.typeNameFormat == TypeNameFormat.wellKnown &&
      record.type.length == 1 &&
      record.type.first == type.codeUnitAt(0);
}

/// A URI record's payload -> the full link.
String? decodeUri(Uint8List payload) {
  if (payload.isEmpty) return null;
  final code = payload.first;
  final prefix = code < uriPrefixes.length ? uriPrefixes[code] : '';
  try {
    return '$prefix${utf8.decode(payload.sublist(1))}';
  } on FormatException {
    return null;
  }
}

/// A text record's payload -> the text (UTF-8 only).
String? decodeText(Uint8List payload) {
  if (payload.isEmpty) return null;
  final status = payload.first;
  final languageLength = status & 0x3F;
  final isUtf16 = (status & 0x80) != 0;
  final textStart = 1 + languageLength;
  if (textStart > payload.length || isUtf16) return null;
  try {
    return utf8.decode(payload.sublist(textStart));
  } on FormatException {
    return null;
  }
}

/// The short codes for the start of a link (NFC Forum URI record).
/// The position in the list is the code: 4 = "https://".
const uriPrefixes = <String>[
  '',
  'http://www.',
  'https://www.',
  'http://',
  'https://',
  'tel:',
  'mailto:',
  'ftp://anonymous:anonymous@',
  'ftp://ftp.',
  'ftps://',
  'sftp://',
  'smb://',
  'nfs://',
  'ftp://',
  'dav://',
  'news:',
  'telnet://',
  'imap:',
  'rtsp://',
  'urn:',
  'pop:',
  'sip:',
  'sips:',
  'tftp:',
  'btspp://',
  'btl2cap://',
  'btgoep://',
  'tcpobex://',
  'irdaobex://',
  'file://',
  'urn:epc:id:',
  'urn:epc:tag:',
  'urn:epc:pat:',
  'urn:epc:raw:',
  'urn:epc:',
  'urn:nfc:',
];
