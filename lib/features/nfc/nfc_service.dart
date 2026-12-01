import 'dart:convert';
import 'dart:typed_data';

import 'package:nfc_manager/ndef_record.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/nfc_manager_android.dart';
import 'package:nfc_manager_ndef/nfc_manager_ndef.dart';

/// Thin wrapper around `nfc_manager` 4.3.0.
///
/// Keeping the plugin calls in one place means the rest of the app does not
/// need to know how the NFC plugin works. It also makes it easy to explain at
/// the presentation: this class only checks availability, starts/stops a
/// session, and turns a discovered tag into plain data for the screen.
class NfcService {
  /// Returns `enabled`, `disabled` or `unsupported`.
  Future<NfcAvailability> checkAvailability() {
    return NfcManager.instance.checkAvailability();
  }

  /// Starts listening for ISO 14443 tags (NTAG21x, MIFARE, etc.).
  ///
  /// The session stays open until [stopSession] is called, so the user can tap
  /// more than one tag without leaving the screen.
  Future<void> startSession({
    required Future<void> Function(NfcTag tag) onTag,
    required void Function(Object error) onError,
  }) {
    return NfcManager.instance.startSession(
      pollingOptions: const {NfcPollingOption.iso14443},
      onDiscovered: (tag) async {
        try {
          await onTag(tag);
        } catch (error) {
          onError(error);
        }
      },
    );
  }

  /// Stops the session. Safe to call even if no session is running.
  Future<void> stopSession() => NfcManager.instance.stopSession();

  /// Converts the plugin's tag object into a simple summary for display.
  ///
  /// This step only reads. Writing the Tapfolio URL happens in Step 2.
  static Future<TagSummary> describe(NfcTag tag) async {
    final androidTag = NfcTagAndroid.from(tag);
    final ndef = Ndef.from(tag);
    final formatable = NdefFormatableAndroid.from(tag);

    final records = <RecordSummary>[];
    var isWritable = false;
    int? maxSize;
    String? note;

    if (ndef != null) {
      isWritable = ndef.isWritable;
      maxSize = ndef.maxSize;

      // `cachedMessage` is what Android saw when the tag was discovered.
      // Some tags only return their message from an explicit `read()`.
      NdefMessage? message = ndef.cachedMessage;
      if (message == null) {
        try {
          message = await ndef.read();
        } catch (error) {
          note = 'Could not read the NDEF message: $error';
        }
      }

      if (message == null) {
        note ??= 'Tag is NDEF-formatted but has no message.';
      } else {
        for (final record in message.records) {
          records.add(_describeRecord(record));
        }
        if (records.isEmpty) {
          note = 'NDEF message has zero records.';
        }
      }
    } else if (formatable != null) {
      note = 'Tag is blank but can be NDEF-formatted.';
    } else {
      note = 'Tag is not NDEF-compatible.';
    }

    return TagSummary(
      uid: androidTag == null ? 'Unknown' : _hex(androidTag.id).toUpperCase(),
      technologies: androidTag?.techList ?? const [],
      isNdef: ndef != null,
      isNdefFormatable: formatable != null,
      isWritable: isWritable,
      maxSize: maxSize,
      records: records,
      note: note,
    );
  }

  static RecordSummary _describeRecord(NdefRecord record) {
    final typeText = _tryAscii(record.type);
    String? decoded;

    if (record.typeNameFormat == TypeNameFormat.wellKnown) {
      if (typeText == 'U') {
        decoded = _decodeUri(record.payload);
      } else if (typeText == 'T') {
        decoded = _decodeText(record.payload);
      }
    }

    return RecordSummary(
      typeNameFormat: record.typeNameFormat.name,
      type: typeText ?? _hex(record.type),
      payloadLength: record.payload.length,
      decoded: decoded,
      hexPreview: _hex(record.payload, maxBytes: 32),
    );
  }

  /// NFC Forum URI records start with a one-byte prefix code.
  /// 0x04 means "https://", so we only store the rest of the URL on the tag.
  static String? _decodeUri(Uint8List payload) {
    if (payload.isEmpty) return null;

    final prefixCode = payload.first;
    final prefix = prefixCode < _uriPrefixes.length
        ? _uriPrefixes[prefixCode]
        : '';

    try {
      return '$prefix${utf8.decode(payload.sublist(1))}';
    } catch (_) {
      return null;
    }
  }

  static String? _decodeText(Uint8List payload) {
    if (payload.isEmpty) return null;

    final status = payload.first;
    final languageLength = status & 0x3F;
    final isUtf16 = (status & 0x80) != 0;
    final textStart = 1 + languageLength;

    if (textStart > payload.length) return null;
    if (isUtf16) return '(UTF-16 text record)';

    try {
      return utf8.decode(payload.sublist(textStart));
    } catch (_) {
      return null;
    }
  }

  static String? _tryAscii(Uint8List bytes) {
    if (bytes.isEmpty) return null;
    final text = String.fromCharCodes(bytes);
    return RegExp(r'^[\x20-\x7E]+$').hasMatch(text) ? text : null;
  }

  static String _hex(Uint8List bytes, {int maxBytes = 0}) {
    final slice = maxBytes > 0 && bytes.length > maxBytes
        ? bytes.sublist(0, maxBytes)
        : bytes;
    final text = slice
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join(' ');
    return maxBytes > 0 && bytes.length > maxBytes ? '$text ...' : text;
  }
}

/// Everything the debug screen needs to show about one tag.
class TagSummary {
  const TagSummary({
    required this.uid,
    required this.technologies,
    required this.isNdef,
    required this.isNdefFormatable,
    required this.isWritable,
    required this.maxSize,
    required this.records,
    required this.note,
  });

  final String uid;
  final List<String> technologies;
  final bool isNdef;
  final bool isNdefFormatable;
  final bool isWritable;
  final int? maxSize;
  final List<RecordSummary> records;
  final String? note;
}

/// One NDEF record, already decoded for display.
class RecordSummary {
  const RecordSummary({
    required this.typeNameFormat,
    required this.type,
    required this.payloadLength,
    required this.decoded,
    required this.hexPreview,
  });

  final String typeNameFormat;
  final String type;
  final int payloadLength;
  final String? decoded;
  final String hexPreview;
}

/// URI prefix codes defined by the NFC Forum URI Record Type Definition.
const _uriPrefixes = <String>[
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
