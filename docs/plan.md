# YOi: plan

What is in progress and what is next, 100 lines at most. A finished item moves to the top of "Done"
in `docs/plan-archive.md`, where the details of every item below also are: search it by name.

## In progress

- **Backend stage** (order set by the user): server, account deletion, online booking, SMS,
  subscription. The first two are done.
- **Online booking.** Released in 1.3.2. Left:
  - Shortly before advertising starts, not earlier (few clients yet): the Blaze plan with a budget
    alert (the user, in the console), **then** `DAILY_READS` in `read-budget.ts` from 20 000 to 300 000. Never the other way round: on the free plan
    that lets the pages spend the app's quota. Today's budget is by estimate 2-13 masters who publish a
    month's schedule on the same day.
- **SMS**, after online booking: automatic messages to clients who left a phone, a cancel included.
- **New onboarding with import** of a master's bookings from photos, text and calendars. Opens only with
  `-setupFlow` until Y-155 replaces the tour. Screens up to services and prices are done (Y-141 to Y-145),
  and the catalogue of professions (Y-146). Next: services from the imported bookings (Y-146), then the
  schedule (Y-147).

## Next

1. **Security scan of 2026-12-24.** Next F1, then F7. The checklist is only in the main checkout,
   git-ignored: `CLAUDE-SECURITY-20261224-063533/SUMMARY-UK.md`.
2. **Google Calendar.** Open to everyone in the release after 1.3.3. Next: conflicts with events
   (events block like plans; decisions made).
3. **Tests** against the Firebase emulator: security rules, the main flows end to end, the
   repositories. Later: snapshot tests; performance only if Статистика feels slow.

## Backlog (no order)

- Deleting an account whose email is not verified: the screen offers only sign-out.
- Direct requests to `api.getyoi.app` land in 2-3 throttle buckets: `trust proxy` probably reads a
  Railway hop.
- Public booking pages remember a page for 5 minutes (Y-135), so a window changed in the app shows late.
  Shorten it, or let the server listen to Firestore instead: no delay and probably fewer reads.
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
