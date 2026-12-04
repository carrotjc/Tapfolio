# Tapfolio – Testing Notes

Tapfolio is an Android app that turns an NFC sticker into a digital portfolio.
The sticker stores only a link; the portfolio itself is stored online.

This document explains how the app was tested: the automated tests, a manual
test checklist, and what cannot be tested yet.

**Current phase:** all features are built. In **Chrome** the app runs as a
demo (fake data, pretend stickers). On the **Android phone** it uses real
Firebase and real NFC. The real-phone checklist is in section 4.

---

## 1. How to run

| What | Command |
|---|---|
| Run the demo in Chrome | `flutter run -d chrome` |
| Run the real app on the phone | `flutter run` (phone connected, NFC on) |
| Run all automated tests | `flutter test` |
| Check the code for problems | `flutter analyze` |

**Demo account (Chrome only):** `student@example.com` / `password123`
(or tap **Use demo account** on the login screen).

Fake data resets every time the app restarts.

---

## 2. Automated tests

79 automated tests. Last result: **all passed**, and `flutter analyze` found
**no issues**.

| Test file | Tests | What it checks |
|---|---|---|
| `widget_test.dart` | 6 | Login validation, wrong password, demo login shows only *my* portfolios, delete with confirm (Cancel and Delete), register password match, new account sees an empty dashboard |
| `portfolio_form_test.dart` | 8 | Full name required, bad email / phone / website rejected, an added link needs a title and a valid address, remove link, saved link shows in the view, create adds a card to the dashboard, edit pre-fills the form and saves, "Discard changes?" on back |
| `portfolio_validators_test.dart` | 8 | Every form rule on its own (name length, email, phone digits, website format, `https://` added, bio limit, link title, link address) |
| `portfolio_view_test.dart` | 6 | View shows details, links with their titles, empty fields hidden, tap to copy, edit from the view, **no Edit button on someone else's portfolio** |
| `scan_logic_test.dart` | 7 | Reading the portfolio id from a sticker link; deciding *unregistered / mine / someone else's* |
| `scan_screen_test.dart` | 7 | Each scan result on screen; full register flow (form → save → write sticker); **asks before replacing data on a sticker**; the searching pulse moves, but stands still when "remove animations" is on |
| `settings_screen_test.dart` | 3 | Email and mode shown, sign out (Cancel and confirm), info dialogs |
| `fake_card_repository_test.dart` | 3 | Create, read, update, delete on the fake database; list returns only the owner's portfolios |
| `theme_test.dart` | 5 | Dark is the default; the choice is saved and restored after a restart; unknown saved value falls back to dark; exact brand colors, Poppins font, glass text fields and cards, light display headings; Settings switch changes the whole app |
| `logo_test.dart` | 4 | Logo symbol, wordmark and app icon draw without errors in dark and light; screen readers hear "Tapfolio"; login shows the wordmark |
| `startup_splash_test.dart` | 4 | Startup animation plays while the app loads underneath, blocks taps while playing, then gets out of the way; "remove animations" setting gives a short still version; does not replay after sign in / sign out |
| `ndef_codec_test.dart` | 5 | A link is turned into sticker bytes with the right short code (4 = "https://"), and read back the same; blank / text / other data are described correctly; broken bytes do not crash |
| `real_nfc_flow_test.dart` | 7 | The scan screen with a stand-in for the phone's NFC: NFC off / no NFC messages + Try again; blank sticker -> form -> link written **to the same sticker**; write fails -> message, Register retries without the form; text on a sticker asks before replacing; read error + Try again; my own sticker recognised |
| `error_handling_test.dart` | 4 | Sign-in check fails → message + **Try again** works; an unexpected login error still shows a message; portfolio page opened without a portfolio shows "Portfolio not found"; unknown page shows "Page not found" (no crashes) |
| `responsive_test.dart` | 1 (runs at 2 sizes) | Every screen on a 320 × 568 phone and a 1440 × 900 desktop, using the longest allowed text in every field. Fails if anything overflows |

---

**How the widget tests run:** they use the phone's "remove animations"
setting, so endless animations (the scan pulse) stand still and each test can
finish. The `settle()` helper in `test/test_helpers.dart` also moves the clock
forward 1 second, so the fake 0.3–0.8 s network delays pass. The startup
animation tests switch "remove animations" off to check the real motion.

## 3. Manual test checklist (Chrome)

Fill in the **Result** column while testing (Pass / Fail + note).

### Login and register

| # | Steps | Expected result | Result |
|---|---|---|---|
| A1 | Tap **Login** with empty fields | "Enter your email." and "Enter your password." under the fields | |
| A2 | Demo email + wrong password → Login | Message "Email or password is incorrect."; stays on login | |
| A3 | **Use demo account** → Login | Spinner, then dashboard; message "Signed in successfully." | |
| A4 | Create an account → two different passwords | "Passwords do not match." | |
| A5 | Register `student@example.com` again | "An account already uses that email." | |
| A6 | Register a new email (matching passwords) | Dashboard with "No portfolios yet" | |
| A7 | Tap the eye icon in a password field | Password is shown / hidden | |
| A8 | Tick **Remember me** → Login → Settings → Sign out | Login screen opens with the email already filled in and Remember me ticked | |
| A9 | Untick **Remember me** → Login → sign out | Email field is empty again | |
| A10 | **Forgot password?** → Send link with an empty email | "Enter your email." in the dialog | |
| A11 | **Forgot password?** → `student@example.com` → Send link | "Demo mode: a reset link would be sent to student@example.com." | |
| A12 | **Forgot password?** → `nobody@example.com` → Send link | "No account uses that email." | |

### Dashboard (demo account)

| # | Steps | Expected result | Result |
|---|---|---|---|
| D1 | Open the dashboard | 2 "Alex Rivera" cards and "2 portfolios"; Jamie Cruz is **not** listed | |
| D2 | ⋮ → Delete → Cancel | Nothing changes | |
| D3 | ⋮ → Delete → Delete | "Portfolio deleted."; count becomes 1 | |
| D4 | Pull down on the list | List reloads | |

### Portfolio form

| # | Steps | Expected result | Result |
|---|---|---|---|
| F1 | Scan → Blank sticker → Register → Create with empty name | "Enter your full name." and "Please fix the highlighted fields." | |
| F2 | Email `abc`, phone `12ab`, website `no dot` | Each field shows its own error | |
| F3 | Website `example.com` → save → open the view | Website shows `https://example.com` | |
| F4 | ⋮ → Edit | Fields pre-filled; **Save changes** disabled until something changes | |
| F6 | **Add link** → leave Link title empty, Link address `not a link` → save | "Give this link a title…" and an address error | |
| F7 | **Add link** → title `My Behance`, address `behance.net/sam` → save → open the view | Under **Links**: "My Behance" with `https://behance.net/sam` | |
| F8 | Add 2 links → ✕ on one | That link is removed; after 5 links the button says "Maximum of 5 links" | |
| F5 | Change a field → back arrow | "Discard changes?" with Keep editing / Discard | |

### Read-only view

| # | Steps | Expected result | Result |
|---|---|---|---|
| V1 | Tap the "IT Student" card | Details, "Your portfolio" badge, Edit button, sticker link | |
| V2 | Tap the email, then paste elsewhere | "Email copied."; the email is pasted | |
| V3 | Open the "Photographer" card | Phone, website and Links section are hidden (empty) | |
| V5 | Open the "IT Student" card | **Links** section shows "GitHub" and "LinkedIn"; tap copies the link | |
| V4 | Edit from the view and save | View shows the new values right away | |

### Scan (pretend stickers)

Open Scan, then tap **Use a pretend sticker** at the bottom and pick one of
the stickers below (Chrome and the emulator have no NFC).

| # | Steps | Expected result | Result |
|---|---|---|---|
| S1 | Blank sticker → Register → fill in → Create | "Writing to the sticker…", then "Sticker registered" with the link; **Done** → new card on the dashboard | |
| S2 | Sticker with other data → Register | "Replace the data on this sticker?"; Cancel stays, Replace opens the form | |
| S3 | Sticker of a deleted portfolio | "Not registered … does not exist anymore" | |
| S4 | My sticker | "Your sticker" with Edit and View | |
| S5 | Someone else's sticker → View | "View only" badge, **no** Edit button | |
| S6 | Sign in with a new account → My sticker | Shown as "Someone else's sticker" (ownership comes from the account) | |

### Settings

| # | Steps | Expected result | Result |
|---|---|---|---|
| T1 | Gear icon | Account email and "Demo mode" shown | |
| T2 | Sign out → Cancel | Stays signed in | |
| T3 | Sign out → Sign out | Spinner, then login screen with "Signed out." | |
| T5 | Appearance → **Light**, go back; restart the app | Whole app turns light and **stays light after restart**; **Dark** switches back | |
| T6 | Look at the login screen in dark and light | Like the design: wordmark, "Your portfolio is one tap away.", grey pill fields with icons, Remember me + Forgot password?, blue pill **Login** button, "New to Tapfolio? Create an account" link. Poppins font everywhere | |
| T7 | Install on the phone, look at the home screen | Tapfolio app icon (navy square, white T, blue waves) instead of the Flutter logo | |
| T8 | Start the app | Black screen (no white flash) → T fades in with a glow → waves light up and rings ripple out → "apfolio" slides in → fades into the app (~2.6 s) | |
| T9 | Sign in, sign out, go back and forth | The animation does **not** play again until the app is restarted | |
| T10 | Phone: Settings → Accessibility → "Remove animations" on → start the app | Short still logo (~0.7 s), no movement | |
| T11 | Watch any screen for 20 seconds | The two blue glows (top, bottom-right) drift slowly; with "Remove animations" on they stand still. Opening another screen does not make them jump | |
| T12 | Dashboard | Wordmark top-left, "My portfolios" + count badge, cards with gradient initials and info chips; ⋮ → Delete is red. Wide window: 2 columns | |
| T13 | New account (empty dashboard) | Tapfolio symbol in a glow, "No portfolios yet", **Scan a sticker** button opens the scan screen | |
| T14 | Open a portfolio | Profile card (gradient initials, name, title, ownership badge, small T in the corner); Links show the owner's title first; **Edit portfolio** fixed at the bottom (own portfolio only) | |
| T15 | Edit form: scroll to the bottom; on a wide window type a new name | **Save changes** always visible at the bottom; wide window shows a live preview that updates while typing | |
| T16 | Open Scan | Like the design: plain back arrow, "Scan" title, blue circle with a contactless icon in a big blue glow, three thin blue rings rippling out (still with "Remove animations" on), "Hold your phone near the sticker", the hint under it, blue **Cancel** (goes back), and a small **Use a pretend sticker** button at the bottom that opens the sticker list. Results show a colored circle (violet = not registered, blue = yours, grey = someone else's) | |
| T17 | Settings | Gradient initial next to your email, tinted icons on every row, red Sign out | |
| T18 | Dark mode, any screen except Login | Glass look: navy-to-black background, see-through cards with a thin white border and blurred background; main button is a **white pill + dark circle with ↗** (both parts work); outlined buttons are see-through pills | |
| T19 | Back, Settings and ⋮ buttons | Round 44 px see-through buttons; back on the Edit form still asks "Discard changes?" | |
| T20 | Light mode (Settings → Light) | Off-white background, white cards with soft shadows (no glass), main button a white pill with shadow + navy circle | |
| T21 | Dashboard heading | "My portfolios" big and light (thin font), info chips are small rounded pills | |
| T4 | About Tapfolio → View licenses | Version 1.0.0; licenses page opens | |

### Responsive layout

| # | Steps | Expected result | Result |
|---|---|---|---|
| R1 | Chrome DevTools (F12) → phone view → iPhone SE | Nothing cut off; footer links wrap to a second line | |
| R2 | Wide Chrome window | Content stays centered (max ~600 px), not stretched | |

### Error handling (where each error is caught)

| Where it can fail | What the user sees |
|---|---|
| Firebase cannot start (real mode) | "Tapfolio could not start…" screen instead of a crash |
| Phone storage cannot be read/saved (theme, Remember me) | App still works with the default theme / empty email; nothing shown |
| Sign-in status cannot be checked | Message + **Try again** button |
| Login, register, forgot password, sign out | Friendly message for known errors; "Something went wrong. Please try again." for anything else |
| Dashboard list cannot load | Error message + retry |
| Save / delete portfolio fails | "Could not save/delete. Please try again." (form stays open, nothing lost) |
| Sticker cannot be checked | "Could not check the sticker. Please try again." |
| Sticker cannot be written | Message; the portfolio is already saved, so **Register** retries the write without the form again |
| Copy to clipboard fails | "Could not copy. Please try again." |
| Portfolio page opened without data / unknown page | "Portfolio not found" / "Page not found" |
| Broken portfolio data in Firestore | Missing optional fields become empty; broken links are skipped |

---

## 4. Real phone checklist (to do)

Before testing: do the one-time setup in README.md -> "Going live"
(enable Email/Password, create Firestore, `firebase deploy`).
Use NTAG213/215/216 stickers. Turn NFC on.

### Firebase

| # | Steps | Expected result | Result |
|---|---|---|---|
| F1 | Register a new account | Empty dashboard; account visible in Firebase console -> Authentication | |
| F2 | Log out, log in with a wrong password | "Email or password is incorrect." | |
| F3 | Forgot password? with your real email | "Reset link sent..." and the email arrives | |
| F4 | Create a portfolio (via a sticker, see N1) | Appears on the dashboard and in Firestore -> `cards` with your `ownerId` | |
| F5 | Edit it, then close and reopen the app | Changes are still there | |
| F6 | Delete it | Gone from the dashboard and from Firestore | |
| F7 | Turn on airplane mode -> pull to refresh / save | "Check your internet connection..." message (save gives up after 15 s) | |
| F8 | Second account: scan the first account's sticker | "Someone else's sticker", view only | |

### NFC

| # | Steps | Expected result | Result |
|---|---|---|---|
| N1 | Scan -> hold a **blank** sticker | "Not registered - The sticker is blank." -> Register -> form -> "Tap the same sticker again" -> hold it -> "Sticker registered" | |
| N2 | Scan the sticker from N1 again | "Your sticker" with Edit and View | |
| N3 | Sticker with other data (e.g. written by another app) -> Register | "Replace the data on this sticker?" first | |
| N4 | At "Tap the same sticker again", hold a **different** sticker | "This is a different sticker..."; Register tries again without the form | |
| N5 | Move the sticker away while writing | "Could not write... Your portfolio is saved"; Register retries | |
| N6 | Turn NFC off -> open Scan | "NFC is turned off..." + Try again | |
| N7 | Delete the portfolio, scan its sticker | "...that portfolio does not exist anymore" (can be registered again) | |
| N8 | A sticker is never locked | After N1, another app (e.g. NFC Tools) can still rewrite it | |

### Public page

| # | Steps | Expected result | Result |
|---|---|---|---|
| P1 | Close the app, tap the sticker with any phone (even without the app) | Browser opens the portfolio page with the name, details and links | |
| P2 | Tap **Save contact** | A contact file downloads / opens Contacts | |
| P3 | Open `https://tapfolio-cd6af.web.app/card/doesnotexist` | "Portfolio not found" | |
| P4 | Type `<b>hi</b>` in a bio, open the page | Shown as plain text, not bold | |
| P5 | Phone in light mode | Page uses the light colors | |

## 5. Not tested yet

Everything is built. Until the phone tests in section 4 are done, these
parts are only checked by the automated tests (with stand-ins), not with the
real services:

| Area | Checked so far by | Still needs |
|---|---|---|
| Firebase Auth + Firestore | Same screens with fake services | Section 4, F1-F8 |
| Firestore security rules | Written in `firestore.rules` | F8 + trying to edit someone else's portfolio |
| Real stickers | `real_nfc_flow_test`, `ndef_codec_test` | Section 4, N1-N8 |
| Public page | Parsing and safety checked with sample data | Section 4, P1-P5 |
