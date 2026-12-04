import 'package:flutter/foundation.dart';

/// Demo or real? Decided automatically:
///
/// - In Chrome (`kIsWeb`): demo. Fake login, fake data in memory and
///   pretend stickers, because Chrome has no NFC and Firebase is only set
///   up for Android.
/// - On the phone: real. Firebase Auth, Cloud Firestore and real NFC.
///
/// To try the demo on the phone, temporarily change this to `true`.
const bool useFakeData = kIsWeb;

/// Shown in Settings. Keep it the same as `version:` in pubspec.yaml.
const appVersion = '1.0.0';

/// The public web page for one portfolio is this + the portfolio id.
/// This full address is what gets written on the NFC sticker.
const publicCardBaseUrl = 'https://tapfolio-cd6af.web.app/card/';
