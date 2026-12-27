---
paths:
  - "YOi/YOiApp.swift"
  - "YOi/Auth/**"
  - "YOi/Info.plist"
  - "YOi/YOi.entitlements"
  - "YOi/Services/SignIn/**"
  - "YOi/Services/GoogleCalendar/**"
  - "YOi/Services/Firestore/Firebase*.swift"
---
# Firebase, sign-in, App Check

`GoogleService-Info.plist` is gitignored but must be in `YOi/YOi/`; copy it into a new worktree. A
second download gets a number in its name, which `.gitignore` misses: rename it before `git add`, or
the API key is committed.

## Google

- `Info.plist` holds the literal `REVERSED_CLIENT_ID` and must change together with the plist, which
  has it only if downloaded after Google was enabled in Authentication.
- **The SDK throws an `NSException`** when its configuration or URL scheme is missing: the app crashes
  on the tap.
- It holds one user. YOi sign-in signs Google out once it has the tokens; the Google Calendar
  connection is a second sign-in on the same instance, so sign-out and a Google re-auth for account
  deletion disconnect the calendar first.

## Apple

- Account deletion revokes the Apple token through the "OAuth code flow configuration" in Firebase →
  Authentication → Apple: Services ID `app.yoi.kate.signin`, team `78HWZYA4DR`, key `3Y83XYRNY3`.
  Without it, deleting an Apple account fails and deletes nothing.
- The `.p8` key lives only in the Console. Lost or leaked: revoke it in Apple Developer → Keys, make a
  new one for `app.yoi.kate`, replace the key and its ID in the Console.
- `AppleSignInRequest` is built by the view: only a view can read `AuthorizationController`.

## App Check

- The factory is installed **before** `FirebaseApp.configure()`; a later one is ignored silently.
- The simulator uses the debug provider: register the token it prints in Console → App Check →
  Manage debug tokens (one per install). **Never commit one**; the scheme is shared.
- A device uses App Attest and needs the entitlement in `YOi.entitlements`.
- Enforcement is a Console switch, found **on for Authentication** in Y-108: a build without App
  Check cannot sign in. Check Firestore's switch before relying on either state.
- The API key is limited to the bundle `app.yoi.kate`; calling Google from outside the app is in
  `backend/.claude/rules/testing.md`.

## Accounts

- The rules read `email_verified` from the ID token, so it is force-refreshed right after
  verification.
- A signed-in user with no `users/{uid}` document gets one recreated, not a sign-out: otherwise a
  half-finished sign-up locks the email out.

## App Store privacy answers

- App Store Connect lists **10 data types on purpose**, more than `PrivacyInfo.xcprivacy`: Apple counts
  what the SDKs collect too. Phone number, coarse location, other usage data, other data and the
  Analytics purpose of the user and device IDs come from Google Sign-In; other diagnostic data from
  Firebase. Do not remove them as unused; compare with the SDKs' own privacy manifests after an update.
