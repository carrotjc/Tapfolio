/// One switch for the whole app.
///
/// `true`  = UI-first phase: no Firebase, fake data in memory, runs in Chrome.
/// `false` = real phase: Firebase Auth + Cloud Firestore.
const bool useFakeData = true;

/// Shown in Settings. Keep it the same as `version:` in pubspec.yaml.
const appVersion = '1.0.0';

/// The public web page for one portfolio is this + the portfolio id.
/// This full address is what gets written on the NFC sticker.
const publicCardBaseUrl = 'https://tapfolio-cd6af.web.app/card/';
