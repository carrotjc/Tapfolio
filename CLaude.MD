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
colors. Shared brand pieces in lib/theme/: BrandButton (one main action per
screen), BottomActionBar (keeps that button fixed at the bottom),
InitialsAvatar, ProfileCardSurface, BrandBackground (black + two slowly
drifting blue glows, still when "remove animations" is on), PillInputBorder
(grey pill text fields). The logo is drawn in code (lib/theme/tapfolio_logo.dart); after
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
- UI phase done: every screen works with fake data (`useFakeData = true` in
  lib/app_config.dart). Screens only use the `AuthService` / `CardRepository`
  contracts, so Firebase = new implementations + flip the switch.
- Next: Firebase (flutterfire configure, Firestore repository, allow owner-only
  `list` in rules), then real NFC in scan_screen.dart, then public/ page.
- Testing notes live in TESTING.md; keep them updated.

## Working style
- Build the UI first with fake data (runs in Chrome), then connect Firebase, then
  test NFC on a real Android phone (the emulator and Chrome have no NFC).
- One small step at a time; say which files changed; wait for me to test.
- Course needs: forms + validation, error/confirmation messages, Firestore CRUD,
  Firebase Auth, navigation with passed data, responsive layout, testing notes.
