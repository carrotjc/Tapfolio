# Tapfolio

Your digital portfolio on an NFC sticker. An Android app built with Flutter.

- Register a blank NFC sticker and fill in your portfolio (name, title,
  organization, email, phone, website, short bio, and up to 5 links with
  your own titles, like GitHub or LinkedIn).
- The sticker stores only a link. Anyone who taps it opens your portfolio
  page in their browser, without installing the app.
- Manage your portfolios (view, edit, delete) from the dashboard.

## Run it

```bash
flutter pub get
flutter run -d chrome   # demo: fake data + pretend stickers (no NFC in Chrome)
flutter run             # on the Android phone: real Firebase + real NFC
flutter test            # automated tests
```

Demo account (Chrome only): `student@example.com` / `password123`

Demo or real is automatic (`useFakeData` in `lib/app_config.dart`):
Chrome runs the demo, the phone runs the real app.

## Going live (one time)

1. [Firebase console](https://console.firebase.google.com) -> project
   **tapfolio-cd6af**:
   - **Authentication** -> Get started -> Sign-in method -> enable
     **Email/Password**.
   - **Firestore Database** -> Create database -> choose a location near you
     -> start in **production mode** (our rules are uploaded in step 3).
2. Install the Firebase tools once: `npm install -g firebase-tools`, then
   `firebase login`.
3. In this folder: `firebase deploy --only firestore:rules,hosting`
   (uploads `firestore.rules` and the `public/` page).
4. Check the page: open `https://tapfolio-cd6af.web.app/card/test` ->
   it should say "Portfolio not found".
5. Phone: turn on NFC, connect it with USB debugging, `flutter run`.

## Project structure

```
lib/
  main.dart            app start, providers, theme
  app_routes.dart      all named routes
  theme/               brand colors, Poppins font, dark (glass) + light themes,
                       shared widgets (AppBackground, GlassCard, PillButton...),
                       theme switch, brand background
  app_config.dart      fake/real switch, public link, version
  app_messages.dart    showMessage() for pop-up messages
  features/
    auth/      login, register, auth services (fake + Firebase)
    card/      portfolio model, repository, form, read-only view
    home/      dashboard (portfolio list)
    nfc/       scan screen, scan rules, sticker services (real NFC +
               pretend), link <-> sticker bytes (ndef_codec.dart)
    settings/  settings screen
    splash/    startup logo animation (plays once, on top of the first screen)
test/          automated tests (see TESTING.md)
public/        public portfolio page (opened by tapping a sticker)
firestore.rules  who may read/change portfolios (checked by Firebase)
firebase.json    hosting + rules settings for `firebase deploy`
tool/          generate_icons.dart: makes all app icons from the logo
               (run: flutter test tool/generate_icons.dart)
```

## Status

- [x] All screens built with fake data (UI-first phase)
- [x] Brand redesign: logo, app icons, startup animation, dark + light themes
- [x] Firebase Auth and Cloud Firestore connected (code)
- [x] Real NFC read/write (code)
- [x] Public portfolio web page (code)
- [ ] Firebase console setup + `firebase deploy`
- [ ] Tested on a real Android phone with real stickers

See [TESTING.md](TESTING.md) for the testing notes.
