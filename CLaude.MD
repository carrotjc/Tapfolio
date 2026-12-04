# Tapfolio

Android-only Flutter app (school final project, beginner developer). An NFC sticker
is a digital personal portfolio. The sticker stores ONLY a URL; the portfolio data
lives in Cloud Firestore. Explain code simply: I must defend every part in person.

## Core flow
1. User registers/logs in (Firebase Auth, email + password).
2. Scan screen detects an NFC sticker and reports one of:
   - Unregistered (blank, or no Tapfolio link, or ID not found in Firestore)
   - Registered to me (ownerId == my uid) -> edit form
   - Registered to someone else -> read-only view
3. Unregistered: form -> save to Firestore (auto ID + ownerId) -> write
   https://tapfolio-cd6af.web.app/card/<id> to the tag as an NDEF record.
4. Anyone tapping the sticker (no app needed) opens a static public HTML page
   that reads the portfolio from Firestore.
5. Dashboard lists my portfolios (read), with edit (update) and delete.

## Portfolio fields
Full name, title, organization, email, phone, website, short bio, and up to 5
extra links, each with a title the user types (e.g. "GitHub") and an address.
Only full name is required. Links are saved as a `links` list of
{title, url} maps (lib/features/card/portfolio_link.dart).

## Rules
- Never lock a tag. Confirm before overwriting a tag that already has data.
- Edit rights come from Firestore rules (ownerId == request.auth.uid), not the tag.
- Rules: public `get` on one card, no public `list`; writes only by the owner.
- Public page goes in public/ (not web/, which is Flutter's web folder). Insert
  data with textContent, never innerHTML. Show "Portfolio not found" for bad IDs.
- No Cloud Functions; stay on the free Firebase Spark plan.

## Stack
Flutter, Dart, Material 3, Provider, Navigator named routes, firebase_core,
firebase_auth, cloud_firestore, nfc_manager (check its current API, do not use
old tutorials), shared_preferences (saves the theme choice and the "Remember me" email).
Brand colors, Poppins font, dark (default) + light themes live in lib/theme/; screens never hard-code
colors. Look: "glass on a dark gradient". Shared brand pieces in lib/theme/:
AppBackground (navy-to-black gradient + slowly drifting blue glows, still
when "remove animations" is on), GlassCard (see-through card, blur; white
card with soft shadow in light mode), PillButton (main action outside Login:
white pill + dark circle with an arrow; `secondary` = see-through pill),
BrandButton (blue pill, Login only), CircleIconButton / CircleBackButton
(round 44 px top-bar buttons), StatChip (small fact pills), BottomActionBar,
InitialsAvatar, ProfileCardSurface, PillInputBorder (pill text fields).
Spacing scale in app_spacing.dart (4/8/12/16/24/32, screen padding 24).
The logo is drawn in code (lib/theme/tapfolio_logo.dart); after
changing it, regenerate the Android/web icons with
`flutter test tool/generate_icons.dart`. Folder structure is feature-first:
lib/features/{auth,card,home,nfc,settings,splash}.

## Status
- Brand redesign done (R1-R8): colors, Sora, logo + app icons, startup
  animation, all screens restyled; checked in dark/light at 320 px, phone and
  wide sizes.
- Login design applied (from the user's SVG): black background, Poppins,
  pill fields/buttons, Remember me, Forgot password? (AuthService
  .sendPasswordReset). Other screens follow through the theme.
- Glass restyle done: type scale (display 40-48 light, title 20-24,
  body 14 at 70%, caption 12 at 50%), glass cards, white pill buttons,
  round top-bar buttons. Login keeps its blue button (user's choice).
- All features built (not yet tested on a real phone):
  - Mode is automatic: `useFakeData = kIsWeb` (Chrome = demo with fake data
    and pretend stickers; phone = real Firebase + NFC). Tests inject fakes.
  - Firebase: FirestoreCardRepository (friendly CardException messages,
    15 s timeout); Android config from google-services.json (no
    firebase_options.dart needed); rules allow owner-only `list` + validate.
  - NFC: StickerService contract; NfcStickerService (real, nfc_manager 4.3)
    and PretendStickerService. Writes only to the same sticker that was
    scanned; never locks. ndef_codec.dart = link <-> bytes (unit tested).
  - public/: card.html + card.js + style.css, reads Firestore REST (no SDK),
    textContent only, safe links only, "Portfolio not found". firebase.json
    rewrites /card/** to card.html.
- Next: user does the console setup + `firebase deploy`, then tests on the
  phone (TESTING.md section 4) and reports errors to fix.
- Testing notes live in TESTING.md; keep them updated.

## Working style
- Build the UI first with fake data (runs in Chrome), then connect Firebase, then
  test NFC on a real Android phone (the emulator and Chrome have no NFC).
- One small step at a time; say which files changed; wait for me to test.
- Course needs: forms + validation, error/confirmation messages, Firestore CRUD,
  Firebase Auth, navigation with passed data, responsive layout, testing notes.
