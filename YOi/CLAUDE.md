# iOS app

SwiftUI + Firebase, iOS 18.1+, Swift 5 mode. MVVM + Repository, dependencies through `init`, no
singletons of our own.

## Commands

```bash
cd YOi && xcodebuild -scheme YOi -destination 'generic/platform=iOS Simulator' build
cd YOi && xcodebuild test -scheme YOi -destination 'platform=iOS Simulator,name=iPhone 16 Pro,OS=18.6'
```

- The build must succeed before a change is done; tests too when it touches tested code. Any
  installed iPhone simulator name works.
- One simulator at a time, on iOS 18.6: the Intel Mac has 16 GB, and two runs or cloned simulators time
  the UI tests out. iOS 26 only to look at a screen. `/usr/local/bin/xcodebuild` queues the runs of all
  sessions, so "waiting" is not a hang; do not go around it.
- With Xcode open on the project add `-derivedDataPath <a scratch folder>`: a shared DerivedData
  breaks both builds ("database is locked").
- During a task run only the suites it touches (`-only-testing:YOiTests/<Suite>`), the full suite
  once at the end of the PR. For repeated runs: `build-for-testing`, then `test-without-building`.
- `TEST_RUNNER_TZ=<zone>` runs the tests in another time zone.

## Where code lives

- **By feature, not by layer**: a screen's view, view model, private model, subviews and
  `*Metrics` sit in one folder (`YOi/YOi/Master/Schedule/`). App-wide settings get a top-level folder
  (`YOi/YOi/Appearance/`, `YOi/YOi/Currency/`).
- `YOi/YOi/Models/` is the domain layer: every type more than one feature reads, its derived
  properties, and any rule two features must agree on, even one line. No UI there.
- `YOi/YOi/Assets/UICommons/` holds views used by several features. They never depend on a feature's
  types; their constants are a nested `private enum Layout` (file scope when the type is generic:
  Swift forbids static stored properties inside generic types).
- A `*Metrics` file holds layout numbers only. A number a view model reasons about is domain config
  (`WorkHours.swift`).
- An extension of our type lives beside the type; of a foreign type, where it is used. An extension
  that only adds presentation to a domain type is `private` in its view's file; when a second
  screen needs it, make a presentation model.
- A type that only serves one neighbour lives in that neighbour's file, above it. A type that spans
  several files gets a subfolder.
- A calculator returns numbers; the presentation model formats them. Mixed, a check depends on the
  device locale.
- Dropping a file into `YOi/YOi/` adds it to the target; there is no "Add Files" step.

## Dependencies

- `YOi/YOi/Services/Repositories/` holds protocols only and never imports Firebase, so a fake can
  stand in. View models depend on these protocols.
- The signed-in app gets every repository from `AppRepositories.swift`, built once and passed
  through `init`; a new repository is one more property in both builders. A view model on a
  UI-tested path must not fall back to its Firestore default: `-uiTesting` never configures
  Firebase, so it crashes.
- One SDK, one place: EventKit, UserNotifications, Google and Apple sign-in are each imported only
  behind their protocol in `YOi/YOi/Services/`.
- **A backup restores `UserDefaults` but not the notification permission**: a saved "on" does not mean
  this phone may notify.
- **`AppDelegate` answers UserNotifications through the completion handlers, not `async`**: the `async`
  form ends off the main thread, and UIKit crashes the app on a notification tap.
- **Offline, iOS answers a push registration with neither callback**: `RemotePushRegistrar` ends the
  wait itself. Its one instance is made by `AppDelegate`, which receives the callbacks.
- HTTP goes through `WebService`, which throws `HTTPError.status`; the **repository** maps it to a
  domain error, once. No error type per client.
- State the whole app shares (`ToastCenter`, `OnboardingTour`, `CurrencySetting`, the calendars, the
  morning digest, the push switch, `BookingNotificationFeed`) is owned by `MasterRootView`. What must
  be undone at sign-out is undone in `RootViewModel`, above the router.

## Swift

- 3 or more arguments inside the parentheses, in a call or a declaration: one per line. A trailing
  closure does not count. Literal fixtures in preview data and tests may stay packed.
- View models are `@Observable`, held with `@State`; never `ObservableObject`. No `@AppStorage`
  inside an `@Observable` class: it does not publish. Inject `UserDefaults` through `init`.
- **A `Task {}` in a `View`'s helper method does not inherit `MainActor`**, and nothing warns.
  If anything synchronous follows an `await`, write `Task { @MainActor in … }`. Do not annotate the
  method: that cascades through every caller.
- A default argument is evaluated outside the main actor, so `@MainActor` goes on a protocol's
  method, not on the type a default builds.
- The compiler warning "No 'async' operations occur within 'await'" is a real bug (`data.md`).
  SourceKit's "No such module" / "Cannot find type" after a write is usually stale: trust
  `xcodebuild`.
- No code comments.
