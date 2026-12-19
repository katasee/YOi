# Firebase SDK

The Firebase iOS SDK is a normal remote Swift package dependency
(`https://github.com/firebase/firebase-ios-sdk`, "Up to Next Major Version"), providing the
`FirebaseAuth`, `FirebaseFirestore` and `FirebaseAppCheck` products to the `YOi` target. Requires
Xcode 16.3+ (Swift tools version 6.1); the project now builds on Xcode 16.4. (Earlier this was a
local Swift package reference pointing at a machine-specific `~/Developer/firebase-ios-sdk` checkout, needed because
Firebase >= 12.15.0 requires Swift tools 6.1 and the project was still on Xcode 16.1 — that
workaround is gone now that Xcode is updated.)

`GoogleService-Info.plist` is gitignored (regenerate from Firebase Console per environment) but
must exist on disk in `YOi/YOi/` for the app to run — Xcode's synchronized-folder project
format (`PBXFileSystemSynchronizedRootGroup`) means any file dropped into that directory tree is
picked up automatically, no manual "Add Files" step needed.

## Google Sign-In

`GoogleSignIn-iOS` (`https://github.com/google/GoogleSignIn-iOS`, up to next major from 10.1.0,
product `GoogleSignIn` only) is the second remote package (Y-82). It and UIKit are imported only
in `Services/SignIn/GoogleSignInRequest.swift` (the presenting controller lookup) and `YOiApp.swift`, which
sets `GIDSignIn.sharedInstance.configuration` from `FirebaseApp.app()?.options.clientID` after
`configure()` and forwards `.onOpenURL` to `GIDSignIn.sharedInstance.handle(_:)`.

- The plist must carry `CLIENT_ID` / `REVERSED_CLIENT_ID`: it is generated *after* Google is
  enabled in Authentication, so an older download has neither. `Info.plist`'s `CFBundleURLTypes`
  holds the literal `REVERSED_CLIENT_ID` and must change with the plist.
- **The SDK throws an `NSException`, not an error**, when it has no configuration or the URL scheme
  is missing — the app crashes on the tap. `GoogleSignInRequest` checks the configuration; the
  scheme is a build setting, found on the first tap.
- A browser saves a second download as `GoogleService-Info-5.plist`, which `.gitignore` does not
  match — rename it before `git add`, or it is committed with the API key (caught in Y-82).
- `GoogleSignInRequest` calls `GIDSignIn.sharedInstance.signOut()` once it has the tokens: the SDK
  keeps the Google session in the keychain, and YOi needs it only to sign in to Firebase.
- The Google Calendar connection (Y-104, `GoogleCalendarAPIRepository`) is a second `signIn` on
  the same `GIDSignIn.sharedInstance`, with the calendar scopes, kept in the keychain and
  restored at launch. The SDK holds one user, so the two never overlap: YOi sign-in happens only
  signed out, sign-out and `reset()` call `disconnect()` first, and a Google re-auth for account
  deletion disconnects the calendar before its `signIn`.

## Sign in with Apple

Apple needs no package (AuthenticationServices). Firebase → Authentication → Apple holds the
"OAuth code flow configuration" that `revokeAppleToken` (account deletion, Y-83) depends on:
Services ID `app.yoi.kate.signin`, team ID `78HWZYA4DR`, key ID `3Y83XYRNY3` and that key's
private key. The Console requires a Services ID once the code flow is set, though the iOS sign-in
itself does not use it; the Services ID's return URL is
`https://yoi-fb372.firebaseapp.com/__/auth/handler`.

- The `.p8` key downloads once and lives only in the Console. If it is lost or leaked, revoke it in
  Apple Developer → Keys, create a new "Sign in with Apple" key for `app.yoi.kate`, and replace the
  key ID and private key in the Console; no code changes.
- Without the code flow configuration, deleting an Apple account fails at revocation and deletes
  nothing.

## App Check

`YOiApp.init()` installs `AppCheckFactory` (private, in `YOiApp.swift`) **before**
`FirebaseApp.configure()` — App Check is created during `configure()` with whatever factory is set
then, and a late one is ignored without an error. Firestore and Auth attach the token themselves.
When the app hosts `YOiTests` (`XCTestConfigurationFilePath` set, Y-90), `init()` returns before
any of this and the scene shows no `RootView`: a unit test run never configures Firebase, so a
signed-in simulator cannot start production listeners or writes. A test that needs Firebase
belongs to the emulator steps of `docs/plan.md` item 33. A launch with `-uiTesting` (Y-98, the
`YOiUITests` flows) skips the same setup and runs on `AppRepositories.fake()`.

- **Simulator: the debug provider** (`#if targetEnvironment(simulator)`, not `DEBUG`, so a device
  Debug build attests like the App Store one). It prints `Firebase App Check debug token: …` on
  launch; register it in Console → App Check → Apps → ⋮ → Manage debug tokens. A token is per
  install — a new simulator or a reinstall prints a new one. **Never commit a debug token**: the
  scheme `YOi.xcscheme` is shared, so it cannot go into the scheme's environment either.
- **Device: App Attest**, which needs `YOi/YOi.entitlements`
  (`com.apple.developer.devicecheck.appattest-environment` = `production`, both configurations).
  Without the entitlement the provider is created but iOS refuses the attestation.
- **Enforcement is a Console switch** (App Check → APIs). It was off in Y-77; found **on for
  Authentication** in Y-108 (a REST sign-in without an App Check token answers
  `401 Firebase App Check token is invalid`). With it on, a build without App Check — every
  build before Y-77 — gets every Auth request rejected; check Firestore's switch before relying
  on either state.
- **The API key is restricted to the iOS app** (`app.yoi.kate`): a request from outside the app
  needs `X-Ios-Bundle-Identifier`, or Google answers `403 Permission denied` (`backend.md` has
  the full `curl` sign-in).
