---
paths:
  - "YOi/Master/**"
  - "YOi/Auth/**"
  - "YOi/Root/**"
  - "YOi/Setup/**"
  - "YOi/Assets/**"
  - "YOi/Assets.xcassets/**"
  - "YOi/Appearance/**"
  - "YOi/Calendars/**"
  - "YOi/Currency/**"
  - "YOi/Notifications/**"
---
# Screens

Strings and tone of copy: `copy.md`.

## Navigation

- The router is a system `TabView`. Tabs keep their state across switches, and a tab's `.task` runs
  only while it is on screen: a subscription that must outlive the tab starts in `MasterRootView`.
- Every scrolling tab ends its content with its own bottom padding (24 pt), or the last row sits
  flush against the bar.
- **Only a tab's root hides the navigation bar.** Hiding it also disables the edge swipe back. A
  pushed screen uses `.inlineTitle(_:)` (not `.navigationTitle`) and plain toolbar `Button`s. No
  `UINavigationBar.appearance()`.
- A stack driven by a `path` is pushed only through that `path`; mixing in
  `navigationDestination(item:)` loses a level.
- Another feature's screen is pushed by id, after the popup is gone: store the id, move it into the
  navigation state in the cover's `onDismiss`. A push during a dismissal can be dropped.

## Popups and toasts

- The feature that owns a popup presents it: `.fullScreenCover` + `.presentationBackground(.clear)`
  over `PopupContainer`. For the custom fade wrap the *state change* in a `Transaction` with
  `disablesAnimations`; `.transaction {}` on the modifier kills animations of the whole subtree.
- A screen with several popups holds one optional enum and one cover. Its `onDismiss` runs for every
  popup, so it checks its own pending state first.
- A tap on the backdrop does nothing, so every step needs its own Cancel / Close / Done.
- `PopupContainer` does not scroll: a tall step with text fields puts them in `PopupScrollContent`, or
  ignores the keyboard safe area and keeps them at the top. Single-line, with `.submitLabel(.done)`.
- Every toast goes through the one `ToastCenter`, from the view model that did the write. No `try?`
  on a write the master started and no per-popup failure flags: call `reportSaveFailure()`. One
  action never shows two toasts. A failed follow-up names the step that failed (`.windowsKept`,
  `.plansUncut`), or she repeats the write that did land. Silent on purpose: what retries by itself
  or what she cannot act on.

## Controls and gestures

- **Never put one control inside another** (a link in a link, a `Menu` or `Button` in a link row, a
  `Button` in a `Menu` label). Put them side by side under one `.cardSurface`; draw a menu label
  with a look without a button (`RoundIconLabel`).
- A row inside `SwipeToDelete` is tapped with `.onTapGesture`: a `Button` also fires after a swipe.
- A row's swipe is a UIKit pan that begins only on horizontal velocity: a SwiftUI `DragGesture`
  takes the touch in any direction and the list stops scrolling. No `List` + `.swipeActions`.
- A screen-wide swipe is `.gesture`, not `.simultaneousGesture`, so a row keeps its own; the list
  inside needs `.scrollBounceBehavior(.basedOnSize)`.
- Mask input in `.onChange`, never with `Binding(get:set:)`: when the filtered text equals the old
  value nothing changes and the rejected character stays. The view model, or a field repeated in rows,
  stores the shown text and derives the clean value. One value over several controls is a struct bound by key path
  (`ClockTime`).
- A mask that inserts a character while she is still typing loses a fast digit: insert it only with the
  last one.
- Haptics fire inside the button action, not `.sensoryFeedback`, which stalls the first popup.
- A scroll position that needs a measured width is set by `scrollTo` once the width is known.
- To put a row at the top use `ScrollViewReader`: `ScrollPosition.scrollTo(id:anchor:)` ignored the anchor
  in the month table and only brought the row into view.
- `onGeometryChange` fires only on a change; a view that reports its frame repeats it in `onAppear`.
- System tab items cannot be measured: the tour computes them in `TabBarSlot`. Recheck its numbers on
  iOS 18 and 26 when the tab bar changes.
- No VoiceOver traits or hints in new code (user); an icon-only control still gets a label.

**Reordering by drag** moves our own views (`ServiceReorderList`, `ChoiceChips`), never `.onMove` or
`.onDrag`: those move a grey system snapshot.
- Measure every row: `VStack`, not `LazyVStack`.
- Track the finger in a space that does not move with the row.
- End a drag both in `.onEnded` and on a `@GestureState` reset; a cancelled gesture calls only the
  second. Land once, and ignore other touches while landing.
- A long press lifts on `.second`, not `.first(true)`, which is every tap. Attach the tap before it.
- Reorder the array only after the landing animation is removed, without animation; keep the row's
  `zIndex` until the next drag. Hold back snapshots that arrive mid-drag.

## Surfaces

- Page and card are both white in light, so a bare `.background(Color.card)` is invisible. Use
  `.cardSurface` for cards and boxes, `.raisedSurface` for small controls, `.selectableSurface` for
  a control that can be selected. They also make the depth in dark.
- **Anything the user reads as an object is raised.** Flat on purpose, as markers: a free window,
  today's ring, a conflict line, the dashed "+ Нова послуга" chip. In the day list only a booking is a
  card; plans and calendar events are light rows, so clients stand out (user).
- Several cards repeat themselves: extract the surface, not one configurable card.
- Put a shadow on the background shape, never on content. A horizontal scroll of raised chips needs
  `.scrollClipDisabled()`.

**Liquid Glass** (iOS 26, with today's surface in the `else`) is for controls; cards, rows, fields
and popups stay flat. The one exception is the income bar of the cabinet (user).
- Put it on the view that is touched, with `.plain` button style; a marker may keep it in a
  background.
- Never glass on glass, over text, or in a `.background` inside a `GlassEffectContainer` (the
  container draws it above the content).
- Filled roles are `Glass.primary` / `Glass.destructive`, never an inline `.tint`. Plain black in
  light is accepted.
- Inside a container `.opacity(0)` hides the text but not the glass.
- A moving selection stays on `matchedGeometryEffect`; `glassEffectID` jumped.

## Colour and type

- A colour that differs between themes is a colorset with both appearances, never a branch on
  `colorScheme`. The one exception is `SignInWithAppleButton`.
- One token, one role: `Ink` text only; `PrimaryFill` / `OnPrimary` buttons and selected fills;
  `Destructive` text, `DestructiveFill` fill, `DestructiveSoft` under a conflict; `Warning` /
  `WarningSoft` a window too close to a plan; `StatusConfirmed` success; `CalendarMark` external
  calendar days; `Hairline` dividers, never a fill; `Stroke` dashed outlines; `Shadow`, `Backdrop`,
  `TourDim`, `Highlight` what they say; `RowHighlight` the booking a notification leads to, black and
  white on purpose, not wine (user); `IconTint` / `IconActive` a cabinet icon that is off / on: black
  and bright green in light, where wine and `StatusConfirmed` were too close (user); `IncomeBarStart`
  the pale end of the income bar.
- `Wine` / `WineSoft` mark small things by name and never replace ink; the dark wine *fill* is
  `PrimaryFill`.
- The `TabView` is tinted `Ink` and each tab's content back to `AccentColor`: wine on the dark bar is
  unreadable. No other global tint.
- The new onboarding (`YOi/YOi/Setup/`) is always dark (user), so its own colours are constants in
  `SetupPalette`, not colorsets, and its main button keeps the wine gradient instead of glass.
- Never name a colorset after a `Color` member (`Primary`): the symbols collide.
- Text is always `Font.elmsSans(_:_:)`, never `.system`, `.bold()` or `.fontWeight()`. Tab labels are
  the exception. A new weight also goes into `UIAppFonts` in `Info.plist`, or it silently falls back.
- The launch screen and `LaunchView` draw one picture. Its asset is a baked PDF: regenerate it when
  the wordmark or `Wine` changes.

## Previews

One `#Preview` per view, in its richest state. In a feature folder wrap it in `#if DEBUG` (fixtures
are debug-only); in `UICommons/` do not.
