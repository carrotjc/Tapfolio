import 'dart:async';
import 'dart:typed_data';

import 'package:nfc_manager/ndef_record.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/nfc_manager_android.dart';
import 'package:nfc_manager_ndef/nfc_manager_ndef.dart';

import 'ndef_codec.dart';
import 'sticker_service.dart';

/// The real NFC reader/writer, using the `nfc_manager` 4.3 plugin.
///
/// How a "session" works: we tell Android "tell me when a sticker comes
/// near" (startSession). When one does, Android gives us the sticker
/// (onDiscovered). We read or write it, then stop the session.
///
/// Rules from the project:
/// - Never lock a sticker (we never call writeLock / formatReadOnly).
/// - Only write to the same sticker the user agreed to replace.
class NfcStickerService implements StickerService {
  /// Set while waiting for a sticker, so [cancel] can stop the wait.
  Completer<NfcTag>? _waiting;

  @override
  bool get isPretend => false;

  @override
  Future<NfcStatus> status() async {
    try {
      final availability = await NfcManager.instance.checkAvailability();
      return switch (availability) {
        NfcAvailability.enabled => NfcStatus.ready,
        NfcAvailability.disabled => NfcStatus.off,
        NfcAvailability.unsupported => NfcStatus.notSupported,
      };
    } catch (_) {
      return NfcStatus.notSupported;
    }
  }

  @override
  Future<StickerRead> read() async {
    final tag = await _waitForSticker();
    try {
      return await _readSticker(tag);
    } finally {
      await _stopSession();
    }
  }

  @override
  Future<void> writeUrl(String url, {String? sameStickerId}) async {
    final tag = await _waitForSticker();
    try {
      await _writeSticker(tag, url, sameStickerId);
    } finally {
      await _stopSession();
    }
  }

  @override
  Future<void> cancel() async {
    final waiting = _waiting;
    _waiting = null;
    if (waiting != null && !waiting.isCompleted) {
      waiting.completeError(const StickerCancelled());
    }
    await _stopSession();
  }

  /// Starts a session and waits for the first sticker.
  Future<NfcTag> _waitForSticker() async {
    await _stopSession(); // only one session at a time
    final completer = Completer<NfcTag>();
    _waiting = completer;
    try {
      await NfcManager.instance.startSession(
        // ISO 14443 = the normal NFC stickers (NTAG213/215/216).
        pollingOptions: const {NfcPollingOption.iso14443},
        onDiscovered: (tag) {
          if (!completer.isCompleted) completer.complete(tag);
        },
      );
    } catch (_) {
      _waiting = null;
      throw const StickerException(
        'Could not start NFC. Check that NFC is on and try again.',
      );
    }
    try {
      return await completer.future;
    } finally {
      if (identical(_waiting, completer)) _waiting = null;
    }
  }

  Future<StickerRead> _readSticker(NfcTag tag) async {
    final stickerId = _idOf(tag);
    final ndef = Ndef.from(tag);

    if (ndef == null) {
      // Not formatted yet = a brand-new blank sticker.
      if (NdefFormatableAndroid.from(tag) != null) {
        return StickerRead(content: null, stickerId: stickerId);
      }
      throw const StickerException(
        'This type of sticker is not supported. Use an NTAG213, 215 or '
        '216 sticker.',
      );
    }

    // `cachedMessage` = what Android already read when the sticker came
    // near. Some stickers need an extra read().
    NdefMessage? message = ndef.cachedMessage;
    if (message == null) {
      try {
        message = await ndef.read();
      } catch (_) {
        throw const StickerException(
          'The sticker moved away. Hold it still and try again.',
        );
      }
    }
    return StickerRead(
      content: describeRecords(message?.records ?? const []),
      stickerId: stickerId,
    );
  }

  Future<void> _writeSticker(
    NfcTag tag,
    String url,
    String? sameStickerId,
  ) async {
    final stickerId = _idOf(tag);
    if (sameStickerId != null &&
        stickerId != null &&
        stickerId != sameStickerId) {
      throw const StickerException(
        'This is a different sticker. Use the sticker you scanned.',
      );
    }

    final message = NdefMessage(records: [uriRecord(url)]);

    try {
      final ndef = Ndef.from(tag);
      if (ndef != null) {
        if (!ndef.isWritable) {
          throw const StickerException(
            'This sticker is locked, so it cannot be changed.',
          );
        }
        if (message.byteLength > ndef.maxSize) {
          throw const StickerException(
            'This sticker is too small for the link.',
          );
        }
        await ndef.write(message: message);
        return;
      }

      // A brand-new sticker: format it and write in one step.
      // (format, NOT formatReadOnly: the sticker stays changeable.)
      final formatable = NdefFormatableAndroid.from(tag);
      if (formatable != null) {
        await formatable.format(message);
        return;
      }
    } on StickerException {
      rethrow; // already has a friendly message
    } catch (_) {
      // e.g. the sticker moved away in the middle of writing.
      throw const StickerException(
        'Could not write to the sticker. Hold it still and try again.',
      );
    }

    throw const StickerException(
      'This type of sticker is not supported. Use an NTAG213, 215 or 216 '
      'sticker.',
    );
  }

  /// The sticker's serial number as text, e.g. "04A2...". Null if unknown.
  String? _idOf(NfcTag tag) {
    final Uint8List? id = NfcTagAndroid.from(tag)?.id;
    if (id == null || id.isEmpty) return null;
    return id.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  Future<void> _stopSession() async {
    try {
      await NfcManager.instance.stopSession();
    } catch (_) {
      // No session running: nothing to stop.
    }
  }
}
