# YOi: plan

What is in progress and what is next, 100 lines at most. A finished item moves to the top of "Done"
in `docs/plan-archive.md`, where the details of every item below also are: search it by name.

## In progress

- **Backend stage** (order set by the user): server, account deletion, online booking, SMS,
  subscription. The first two are done.
- **Online booking.** The server, the page and the Worker are live. The app screen
  (Y-117) is merged but saves nothing yet, so releases hide it. Left:
  1. Publish `firestore.rules` before a build with the service emoji (Y-118) reaches a phone.
  2. App logic: save the settings through `YOiAPI`, server errors per field, the real check for an
     offered service, `Slot.bookedOnline` cleared on the knowing edits, then remove `#if DEBUG` around
     the Profile row. The rule refuses only a slot that is **still booked** and `bookedOnline`.
  3. Check live: a real booking on a phone reaching Розклад; "Додати в календар" inside Instagram.
  4. Before clients get links: a section for them in the privacy policy.

## Next

1. **Google Calendar.** Verification submitted on 2026-12-17, under review. Meanwhile: conflicts with
   events (events block like plans; design paused, decisions made). Once verified, drop `#if DEBUG`.
2. **Tests** against the Firebase emulator: security rules, the main flows end to end, the
   repositories. Later: snapshot tests; performance only if Статистика feels slow.

## Backlog (no order)

- Deleting an account whose email is not verified: the screen offers only sign-out.
- Direct requests to `api.getyoi.app` land in 2-3 throttle buckets: `trust proxy` probably reads a
  Railway hop.
- Reminders for tomorrow's clients: the app reminds the master, she sends each in one tap.
- Editor for the texts sent to clients.
- "Надіслати прайс": the price list as text.
- Stories image of the free windows.
- Drag to reorder "Мої плани".
- Currency conversion for display.
- Changing the email address.
- Dynamic Type: one line, then a pass over every fixed-height layout.
- Popup scrim blur on every popup.
- Swift 6 language mode: make the models `Sendable`.
- `SendScheduleViewModel` does too much: move template editing out.
- The first language pick in "Надіслати графік" stalls for seconds (seen with the debugger only).
- Editing and deleting a service still spin offline.
- Try AI testers on simulators.

## Declined, do not raise again

- Splitting `MyServicesView`'s computed `some View` properties into structs.
- An in-flight guard on `MyServicesViewModel.toggleActive`.
- `.accessibilityAddTraits(.isHeader)` on popup titles.
- Dropping the explicit OK button from alerts.
