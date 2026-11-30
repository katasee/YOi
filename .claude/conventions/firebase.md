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
in `Auth/GoogleSignInRequest.swift` (the presenting controller lookup) and `YOiApp.swift`, which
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

## App Check

`YOiApp.init()` installs `AppCheckFactory` (private, in `YOiApp.swift`) **before**
`FirebaseApp.configure()` — App Check is created during `configure()` with whatever factory is set
then, and a late one is ignored without an error. Firestore and Auth attach the token themselves.

- **Simulator: the debug provider** (`#if targetEnvironment(simulator)`, not `DEBUG`, so a device
  Debug build attests like the App Store one). It prints `Firebase App Check debug token: …` on
  launch; register it in Console → App Check → Apps → ⋮ → Manage debug tokens. A token is per
  install — a new simulator or a reinstall prints a new one. **Never commit a debug token**: the
  scheme `YOi.xcscheme` is shared, so it cannot go into the scheme's environment either.
- **Device: App Attest**, which needs `YOi/YOi.entitlements`
  (`com.apple.developer.devicecheck.appattest-environment` = `production`, both configurations).
  Without the entitlement the provider is created but iOS refuses the attestation.
- **Enforcement is a Console switch** (App Check → APIs), off since Y-77. Once on, a build without
  App Check — every build before Y-77 — gets every Firestore and Auth request rejected.
