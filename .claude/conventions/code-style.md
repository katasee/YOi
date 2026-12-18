# Code style

Any function/initializer call with 3 or more arguments gets one argument per line, not packed onto
one line:

```swift
throw NSError(
    domain: "Auth",
    code: 401,
    userInfo: [NSLocalizedDescriptionKey: "Not signed in"]
)
```

Same for declaring a function with 3+ parameters. Under 3 arguments, keep it on one line.

**A trailing closure does not count toward that total — only the arguments inside the parentheses
do.** So `VStack(alignment: .leading, spacing: 8) { ... }` is a two-argument call and stays on one
line, even though `VStack.init` genuinely takes three parameters and the closure is the third
(`content:`). Counting it would split every stack, `Button(action:)` and `ForEach` in the app,
which is not what the rest of the code does — the whole of `Auth/`, `Master/Schedule/` and
`Assets/UICommons/` writes these on one line, and the handful of split ones that had accumulated in
`Client/Booking/` (removed in M-30) were normalized back to match.

One agreed exception: **literal fixture arrays inside `#if DEBUG` preview data may stay packed**
(`ServicesPreviewData.swift`, `SchedulePreviewData.swift`). A column of `Service(...)` / `Slot(...)`
calls reads as a table, which is the point of the file, and none of it ships. The exception is for
fixture *literals* only — production code and preview *views* follow the normal rule.
The same holds in `YOiTests/` (Y-90) for value literals (`CGRect(x: 0, y: 60, width: 100, height: 50)`,
`TestDate.make(2026, 12, 4, 10)`), a `@Test(arguments:)` table, and fixture rows — calls to the
test file's own factories (`slot("2026-12-02", "10:00", client: "a", price: 500)`). A test
helper's own declaration and body, and every call into app code, follow the normal rule.

**Tests** (`YOi/YOiTests/`, Swift Testing, Y-90). One file per type under test, named
`<Type>Tests.swift` (`Service+Order` → `ServiceOrderTests`), a plain `struct` with `@Test`
methods and `#expect`; `@Test(arguments:)` when one rule is checked on several inputs. Fixtures are
`private` factories or computed properties inside the test file, so every test gets fresh values.
Dates are built with `TestDate.make` (`DateFormat.calendar`), never a fixed timestamp, so a test
passes in any zone. Two compiler rules met on the way: the target has `MemberImportVisibility`, so
a file comparing `Date`s imports `Foundation` itself (kept from the template on purpose); and `#expect` cannot call a `mutating`
method — store the result in a `let` first. A third (Y-96): a test factory's default argument is
evaluated outside the main actor, so `toastCenter: ToastCenter = ToastCenter()` does not compile —
take `ToastCenter? = nil` and build it in the body. A check two suites share is a helper file in
`YOiTests/`, not a copy per suite: `TestDate`, `eventually`/`settle()` (`Eventually.swift`) and
`ToastCenter.showsSaveFailure` (`ToastCenter+SaveFailure.swift`, the save-failed toast). A new test is shown to fail before it is trusted:
break the expected values of every new test of the task at once, run them in one red run with
both values in each message, restore them (Y-92: one cycle per test made a task several full runs
long). A test only lightly changed is not broken again. A copy-only change (a String Catalog value, a key or title rename) runs no tests at all (user, Y-107). The app
skips Firebase and `RootView` when it hosts tests (`YOiApp.isHostingTests`), so a test never
touches production data; a test that needs Firebase belongs to the emulator steps of the plan.
A view-model test drives the `#if DEBUG` fakes in `Services/Fakes/` (Y-91): a fake fails every
`add`, `update` and `delete` with `failsWrites = true` (throwing before it changes anything) and exposes its store
(`services`, `clients`), so a test checks what was written, not which method was called. A
view-model test struct is `@MainActor`, like the view models. A fake is added, or taught to fail,
in the PR whose test first needs it.
The fakes are thin wrappers over `FakeCollection<Element>` (Y-92), which owns the store, the
listeners, `failsWrites` and `failListeners()` — finishing every open stream with an error, for a
listener that fails after a good snapshot — and `holdsSnapshots` (Y-95), which registers a new
listener without yielding until the next write, for a screen read between attach and snapshot. A test that listens starts the view model's `observe…`
in a `Task`, cancels it in a `defer`, and waits with `eventually { condition }` (polls up to
2 s); `settle()`, a fixed 50 ms pause, only where the test shows that nothing changed.
A test of a race — an action while a read is in flight (Y-105, `disconnectDuringRefreshKeepsNothing`)
— proves itself by failing with the guard it covers removed, not only with a broken expectation:
its first version passed without the guard. Two traps: the fake must take its answer when the
request starts and only then delay (as the network does), or the action changes the fake and the
read fails before the guarded path; and the test waits for the read to start by a counter
measured from its value before the call (`eventsCount == reads + 1`), never a fixed pause or an
absolute number earlier calls may already have reached.

**UI tests** (`YOi/YOiUITests/`, Y-98) are XCTest — Swift Testing cannot drive UI — one
`@MainActor final class <Flow>UITests: XCTestCase` per flow, `continueAfterFailure = false`. Each
launches through `XCUIApplication.launchedOnFakes()` (`-uiTesting`, English) and finds controls by
their English text from the String Catalog, icon buttons by their accessibility label — no
`accessibilityIdentifier` in production code (user). Wait with `waitForExistence(timeout: 5)`,
never a sleep. A flow starts from the data in `AppRepositories.fake(now:)` (Y-99): one shared
seed built relative to launch — a service, a client, a plan template, booked and free slots —
not a seed per flow; a new flow reuses it and adds only what none of it covers. Schedule flows
work on tomorrow (`showTomorrow()`, `XCUIApplication+Schedule.swift`), which is always in the
future; the runner's `UITestDay.now` and zone reach the app as `UITEST_NOW` and `TZ`, so both
sides agree on that day. A day row is one combined element found by `dayRow(at:containing:)`; times are labelled
with a narrow no-break space and prices with a no-break space, which `timeChip(_:)` and
`"PLN\u{00A0}450"` spell out. Never swipe a day list: a row's `SwipeToDelete` takes it. Shown
red first like unit tests: break the last expectation, run, restore.

**`#if DEBUG` around a `#Preview` is a feature-folder convention, not an app-wide one.** Feature
views wrap their previews because those previews reference `*PreviewData` fixtures, which are
themselves `#if DEBUG` — without the wrapper the file wouldn't compile for release. A component in
`Assets/UICommons/` builds its preview from literals and fakes nothing, so it needs no wrapper, and
none of the components there has one. Match the folder you're writing in.

**Surfaces are modifiers, not fills.** The page (`Background`) and a card (`Card`) are both white
in the light theme, so a bare `.background(Color.card, …)` is invisible. Use one of two
modifiers from `Assets/UICommons/`: `.cardSurface(padding:cornerRadius:)` for cards and boxes —
popup summaries included (contour + two soft shadows; pass `padding: 0` when the card pads itself
asymmetrically) — and `.raisedSurface(shape)` for small raised controls (unselected chips, round
buttons, fields; filled with `Raised`). In dark the shadows (tinted with `Shadow`, black there)
vanish on the near-black page, so depth comes from tone (`Card` `#1F1A1F` and `Raised` `#2C252C`
on `Background` `#0B080B`) plus a top rim and a soft top-down sheen tinted with `Highlight` —
clear in light, white in dark, so the light theme is untouched. Both modifiers draw it; don't add
`colorScheme` branches to get depth. **Nothing a user reads as an object is flat**: a flat outlined box
(`.insetSurface`) existed in M-27 and was removed after a device pass, because a summary plate that
does not lift reads as a hole in the popup. The deliberately flat exceptions are markers, not
objects: the dashed free window (`FreeSlotRow`), the wine "today" ring in `WeekDayCell` and `MonthDayCell`, the
conflict warning line (`ConflictNoticeView`, M-37.7: a tinted note, not a card), and the dashed
"+ Нова послуга" chip (`ChoiceChipsAdd` in `ChoiceChips`, Y-57: a raised chip with a plus read as
one more service on the simulator; the dashed `Stroke` capsule and `TextSecondary` text say "nothing
here yet, add one", like the free window). It is always the grid's last chip: `ChoiceChipsLayout`
lets a chip marked `ChoiceChipTrailing` fill an open half row only when that row is the last one
(Y-60; before, it back-filled the gap beside a short chip above a wide one).
A raised control that can be *selected* swaps its surface for a `PrimaryFill` fill with
`.brandShadow()` (the selected day in `WeekDayStrip`); write that as an explicit `if`/`else` in
`.background`, not as a fill stacked over a raised one — for a plain chip or field that is
`.selectableSurface(isSelected:in:)` (`Assets/UICommons/`, M-37.3), which holds exactly that
`if`/`else` (on iOS 26 it is glass instead — see "Liquid Glass on our own views"). `Hairline` is for dividers and outlines
only — never a fill (the client avatar, removed in M-30, shaded with a `Raised` → `Shadow` gradient instead) — and
`Stroke` is for dashed outlines: a free window (`FreeSlotRow`) and the "+ Нова послуга" chip. Shadows sit on the surface's background shape,
never on the whole content — `.shadow` on a view with children shadows each child. A horizontal `ScrollView` of raised chips
clips their shadows; the client booking chip row (removed in M-30) used `.scrollClipDisabled()` (scrolled chips may then paint into
the screen gutters — accepted).

**Liquid Glass on our own views** (first used in M-36.1's reschedule lens,
`RescheduleDayScroller`). `.glassEffect` exists only on iOS 26 and the deployment target is 18.1,
so it goes under `if #available(iOS 26, *)` with a token fallback in the `else` (the lens: a
`Raised` pill with a `Hairline` outline). Three things learned on the simulator: glass laid *over*
text refracts and blurs it — put it behind the content; over a flat card there is nothing to
refract, so glass reads only by its rim and highlight; and an opaque `.tint` hides the glass
entirely (the "black" lens was just a black pill). Keep it untinted unless a device pass says
otherwise.
Since Y-42 every control we draw is glass on iOS 26, at its drawing site, with today's surface in
the `else`: `RoundIconLabel`, `CapsuleButton`, `.selectableSurface`, the selected day in
`WeekDayCell`/`MonthDayCell`, the auth submit button, the client card's
"Зв'язатися" and `ClientAvatar`. Unfilled roles are `.regular`; filled ones keep their colour as
`Glass.primary` / `Glass.destructive` (`Glass+Roles.swift`: `.regular` tinted with `PrimaryFill` /
`DestructiveFill`) — one place to change, never an inline `.tint` — and the "opaque tint" rule
above still bites: in the light theme `PrimaryFill` is near-black, which glass cannot lighten, so
the black buttons read as plain black and only the dark theme's wine shows the glass. The user
tried 85% opacity and a graphite `#2A2A2E` tint and kept the plain black. Four more rules, all
found on a device:
- **Glass goes on the view that is touched, not in `.background { }`.** `.interactive()` reacts only
  on the view that receives the touch, so a tappable surface puts `.glassEffect` on its label; a
  glass button also drops `PressableButtonStyle` for `.plain`, because interactive glass is the
  press feedback and the scale + 0.75 opacity on top doubled it and washed the glass out. Markers
  (a selected day) are not interactive and may keep glass in a `.background`.
- **Glass in a `.background` must not sit inside a `GlassEffectContainer`.** The container draws
  all its glass in one layer above the content, so a tinted `Color.clear` glass background covered
  the week strip's numbers. Inside a container, glass goes on the view that carries the content —
  the chips do (`.selectableSurface` applies it to the chip itself), and their grids are wrapped
  in `.glassEffectGroup()` (`View+GlassEffectGroup.swift`, a no-op on 18).
- **A moving selection stays on `matchedGeometryEffect`.** `glassEffectID` in a container was tried
  for a tab-bar-like morph of the selected day and the Fill-month lens and gave a jump instead of a
  slide; it was reverted. A real morph is its own task, checked on a device after each step.
- **Glass never sits on glass.** Glass cannot refract glass: the Fill-month lens on a glass track
  all but vanished on an iOS 26 device (clearer glass than 27's), so the track stays
  `.raisedSurface` and only the lens is glass.
- **Content stays flat.** Cards, rows, input fields and popups keep `.cardSurface`/
  `.raisedSurface`: glass is the control layer, and text on glass reads worse.

User-facing strings never sit as bare literals in a View — they go in
`YOi/YOi/Localizable/Localizable.xcstrings` (String Catalog) under a `feature.kind.name` key
(e.g. `auth.field.email`, `auth.action.signUp`) and get pulled in via `String(localized: "key")`.
Exception: the "YOi" wordmark/brand name — it's not translated, leave it as a literal. Second
exception: the default header and sign-off of the "Надіслати графік" message live in
`MessageLanguage` (Y-70) — the message is in the language picked per send, and the catalog only
answers in the app's language. They are data the master sends, not UI. Add the
key to the catalog in the same change that introduces the string; don't leave it dangling for a
later pass. **Every key carries `uk` (the source), `en` and `pl`** (Y-85) — a key without `pl`
shows English on a Polish iPhone, with no warning. Plural keys carry Polish
`one`/`few`/`many`/`other`. After merging `main` into a branch that touched the catalog, check
every key's `pl` against its `uk`, not just the conflict markers: git merges the JSON as text, and
in Y-85 it silently moved a `pl` block onto a neighbouring key added on `main`.

**New copy has no long dash** (— or –), in any language (user, Y-107): a comma, a colon or a new sentence instead.

**Ukrainian copy addresses the master formally** («Спробуйте ще раз», «Додайте нік або телефон»,
«Або впишіть свою справу»), never «ти». The catalog was checked in Y-57: one string was on «ти»
(`plans.empty.message`) and was brought in line.

**Polish copy uses the informal «ty», written for sense, not word for word** (Y-85): «Spróbuj
ponownie», «Stuknij +», «twój» lowercase mid-sentence, as in Apple's Polish UI, and no gendered
verb forms («Już potwierdzono», never «Potwierdziłam»). The fixed terms: a window is «okienko», a
booking «wizyta», a plan «plan» (not «sprawa», which reads as an official matter), a client
«klient» (gender-neutral, like every language in the app), Розклад «Grafik», and booking is «Umów» — «Zapisz» is already Save.

Text never uses the system font — always go through `Font.elmsSans(_:_:)`
(`YOi/YOi/Assets/UICommons/Extension+ElmsSans.swift`), e.g. `.font(.elmsSans(.bold, 32))`, never
`.font(.system(...))`, `.font(.title)`, `.bold()`, or similar. Pick the closest weight from
`ElmsSans` (`regular`/`medium`/`semiBold`/`bold`, in `YOi/YOi/Assets/UICommons/ElmsSansWeight.swift`;
the mockup's weight 600 is `.semiBold`, 700 is `.bold`)
instead of layering SwiftUI's own `.fontWeight()` on top. The four `.ttf` files sit in
`YOi/YOi/Assets/Font/` and are registered by hand in `Info.plist` under
`UIAppFonts` — adding a new weight means dropping the `.ttf` in that folder *and* adding its
filename to `UIAppFonts`, or `Font.custom` silently falls back to the system font with no warning
or crash.

The one exception is **tab bar labels**: they are drawn by the system `TabView`, which renders them in
the system font; don't try to force ElmsSans onto them through `UITabBarAppearance`.

**Colour scheme and roles.** The app has a light and a dark theme ("Темне вино", the canvas page
"Темний + темне вино"); every colorset carries both appearances. The user picks System / Light /
Dark on the Profile screen (`AppearancePicker` in `Appearance/`); the choice is `AppAppearance` in `@AppStorage("appearance")`,
applied once with `.preferredColorScheme` on `RootView`. There is no light lock any more — don't
reintroduce `INFOPLIST_KEY_UIUserInterfaceStyle`, and don't branch on `colorScheme` in views: a
colour that differs between themes is a colorset, not an `if`. The one exception is a system
control styled by an enum rather than a colour: `SignInWithAppleButton`'s `.black` / `.white`
(`SocialSignInButtons`, Y-80), which also needs `.id(colorScheme)` to follow a theme switch.

Each token has **one role**, because one colour cannot serve two roles in both themes (that is
what broke when `Ink` was text *and* fill *and* shadow):

| Token | Role | Light / dark |
|---|---|---|
| `Ink` | text and glyphs only | `#0A0A0B` / `#FFFFFF` |
| `PrimaryFill` / `OnPrimary` | primary button and every selected fill / text on it | `#0A0A0B` / `#6B3442`; white |
| `Raised` | `.raisedSurface` fill | `#FFFFFF` / `#2C252C` |
| `Destructive` / `DestructiveFill` | destructive text / destructive fill | `#C42F2F`; `#FF6961` / `#D93A3A` |
| `Shadow` | every shadow | `#0A0A0B` / `#000000` |
| `Backdrop` | popup backdrop | ink 22% / black 55% |
| `TourDim` | the onboarding tour's dim around the highlighted control (Y-67; darker than `Backdrop` for focus) | ink 55% / black 80% |
| `Highlight` | surface rim and sheen | clear / white |
| `HeaderFill` | `BookingHeader` block — unused since M-30 removed it | `#0A0A0B` / `#1F1A1F` (card tone) |
| `Warning` / `WarningSoft` | a window too close before a plan (M-37.7): glyph, text and outline; the outline and text of the "Замінити" button (`CapsuleButton`'s `.warning`, Y-63) / the flat fill under the warning line | `#9A5200` / `#FFB340`; `#FFF4E0` / `#33261A` |
| `DestructiveSoft` | the flat fill under a red conflict line (text on it is `Destructive`) | `#FDECEC` / `#3A1F22` |
| `CalendarMark` | the dot under a day with an iPhone calendar event in the month pickers, beside the wine one (Y-103); one colour for every calendar | `#2F6FD6` / `#6AA6FF` |
| `StatusConfirmed` | positive / success: the Stats up-trend and the success toast's check (Y-54); the name predates that role | `#0B7A1A` / `#4CD964` |

Never name a colorset after an existing SwiftUI `Color` member — the generated symbol collides
(`Primary` would be `Color.primary`, hence `PrimaryFill`).

**Accent and tab bar.** `AccentColor` is `#0A0A0B` / `#D7ADB5`; it drives carets, alert buttons,
pickers and the `RoundIconButton` glyph. The selected **tab** is deliberately *not* the accent:
the `TabView` is `.tint(Color.ink)` (black / white, user decision after a device pass — wine
`#6B3442` on the dark glass bar was ~1.7:1), and each tab's content is re-tinted
`.tint(Color.accentColor)` so the tab tint does not leak into carets and pickers. That pair of
`.tint`s is the one sanctioned exception to "no global tint in code"; a local `.tint` on a spinner
or a button (`ListStatusOverlay`, `CapsuleButton`) is fine as before.

**The wine marks are a separate token, not the accent.** `Wine` (`#7D2E3E` / `#D7ADB5`) and
`WineSoft` (`#F6E9EC` / `#2C252C`, the tile under it) are applied *by name* in small doses: the auth
swap link, `IconBadge` (wine glyph on a flat `WineSoft` tile), the expected-revenue amount,
today's ring and number in `WeekDayCell` and `MonthDayCell` (a `Stroke` outline was too faint in both themes). In dark the wine *fill* `#6B3442` is `PrimaryFill`, not `Wine`.
Wine marks; it never replaces ink.
