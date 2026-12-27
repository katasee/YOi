# YOi: plan

What is in progress and what is next, 100 lines at most. A finished item moves to the top of "Done"
in `docs/plan-archive.md`, where the details of every item below also are: search it by name.

## In progress

- **Backend stage** (order set by the user): server, account deletion, online booking, SMS,
  subscription. The first two are done.
- **Online booking.** The server, the page, the Worker and the app are done (Y-132 shows it in
  releases).
  - **Before the release:** the privacy policy covers the phone's push address and a client's name going
    through Apple; the App Store privacy answers get "Device ID", linked, for app functionality, as in
    `PrivacyInfo.xcprivacy`.
  - Check live: "Додати в календар" inside Instagram.
  - Check live after the Y-126 deploy, on the test account: deleting it holds the address, the page is
    "not found", and the address is refused to another account.
  - Before clients get links: the Blaze plan with a budget alert (the user, in the console), **then**
    `DAILY_READS` in `read-budget.ts` from 20 000 to 300 000. Never the other way round: on the free plan
    that lets the pages spend the app's quota. Today's budget is by estimate 2-13 masters who publish a
    month's schedule on the same day.
  - Before clients get links: a section for them in the privacy policy, and that a deleted master's
    address is kept for at least 14 days, without her data.
- **SMS**, after online booking: automatic messages to clients who left a phone, a cancel included.

## Next

1. **Google Calendar.** Verification submitted on 2026-12-17, under review. Meanwhile: conflicts with
   events (events block like plans; design paused, decisions made). Once verified, drop `#if DEBUG`.
2. **Tests** against the Firebase emulator: security rules, the main flows end to end, the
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
