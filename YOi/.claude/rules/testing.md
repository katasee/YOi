---
paths:
  - "YOiTests/**"
  - "YOiUITests/**"
  - "YOi/Services/Fakes/**"
---
# App tests

New or changed logic ships with its tests in the same PR. Views are not unit-tested; check them on
the simulator.

**One run, at the end of the PR**, after the review, its fixes and the approved design: the full
suite, units and UI flows. If it fails, fix everything it found, then rerun only the failed suites
(`-only-testing:YOiTests/<Suite>`); the full suite again only if the fix touched code other features
use. A change to copy only needs no run.

**Red first only where a mistake hurts a master**: money, dates, lost data, a wrong booking, a fixed
bug. Just before the full run, break the expected values of all those tests at once, run their
suites once, read both values, restore. A race test proves itself by failing with its guard removed.

## Units (`YOi/YOiTests/`, Swift Testing)

- One `<Type>Tests.swift` per type, a plain `struct`; `@MainActor` when it tests a view model.
  Fixtures are private factories, so each test gets fresh values.
- Dates come from `TestDate.make`, never a fixed timestamp: tests pass in any zone.
- Drive the fakes and check what was **written**, not which method was called. `failsWrites`,
  `failListeners()` and `holdsSnapshots` make the failures. Add a fake, or teach it to fail, in the
  PR that first needs it.
- Start `observe…` in a `Task`, cancel it in a `defer`, wait with `eventually { }`. `settle()` only
  shows that nothing changed.
- In a race the fake takes its answer when the request starts and then delays, like the network. Wait
  for the read by a counter relative to its value before the call.
- The app skips Firebase and `RootView` when it hosts tests, so tests never reach production.
- Compiler traps: import `Foundation` in a file that compares `Date`s; `#expect` cannot call a
  `mutating` method (store the result first); a default argument cannot build a `@MainActor` type.
- A check two suites share is a helper file, not a copy.

## UI flows (`YOi/YOiUITests/`, XCUITest)

- One `<Flow>UITests` class per flow, launched with `launchedOnFakes()`, in English; the new
  onboarding opens with `-setupFlow <screen>` until it replaces the tour. Find controls by
  their text or label; no `accessibilityIdentifier` in production code.
- A control that is still sliding, as after the keyboard hides, is tapped with `tapWhenStill()`: a plain
  `tap()` lands on what has moved into its old place.
- `waitForExistence(timeout: 5)`, never a sleep. Reuse the shared seed in `AppRepositories.fake(now:)`.
- Work on tomorrow (`showTomorrow()`), which is always in the future. Never swipe a day list: the
  row takes the swipe.
- Times carry a narrow no-break space, prices a no-break space.

## Throwaway `swiftc` checks

Compile the script together with the real source file, never a copy. Change the zone with `TZ=`:
`NSTimeZone.default` does not move `.autoupdatingCurrent`.
