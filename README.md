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
flutter run -d chrome   # UI with fake data (no NFC in Chrome)
flutter test            # automated tests
```

Demo account: `student@example.com` / `password123`

The switch between fake data and Firebase is `useFakeData` in
`lib/app_config.dart`.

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
    nfc/       scan screen, scan rules, NFC plugin wrapper
    settings/  settings screen
    splash/    startup logo animation (plays once, on top of the first screen)
test/          automated tests (see TESTING.md)
tool/          generate_icons.dart: makes all app icons from the logo
               (run: flutter test tool/generate_icons.dart)
```

## Status

- [x] All screens built with fake data (UI-first phase)
- [x] Brand redesign: logo, app icons, startup animation, dark + light themes
- [ ] Connect Firebase Auth and Cloud Firestore
- [ ] Real NFC read/write, tested on an Android phone
- [ ] Public portfolio web page (Firebase Hosting)

See [TESTING.md](TESTING.md) for the testing notes.
