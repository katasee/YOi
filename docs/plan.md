# YOi: plan

What is in progress and what is next, 100 lines at most. A finished item moves to the top of "Done"
in `docs/plan-archive.md`, where the details of every item below also are: search it by name.

## In progress

- **Backend stage** (order set by the user): server, account deletion, online booking, SMS,
  subscription. The first two are done.
- **Online booking.** The server, the page and the Worker are live. The app screen
  saves its settings (Y-121), but releases hide it until Y-132. Mockup of the notifications:
  https://claude.ai/artifact/MQA5UkSAnyXjnwz6YEc6Ag
  - **Y-125 push, server:** done; the APNs key is still to be put on Railway.
  - **Y-132 push, app:** a switch on the «Онлайн-запис» screen. Then remove `#if DEBUG` around the
    Profile row, the bell in Розклад and the notifications listener: a master must not get bookings
    she is not told about. Before the release, check that the privacy policy and the App Store privacy
    answers cover the phone's push address and a client's name going through Apple.
  - Check live: "Додати в календар" inside Instagram.
  - Check live after the Y-126 deploy, on the test account: deleting it holds the address, the page is
    "not found", and the address is refused to another account.
  - Before clients get links: a section for them in the privacy policy, and that a deleted master's
    address is kept for at least 14 days, without her data.
- **SMS**, after online booking: automatic messages to clients who left a phone, a cancel included.

## Next

1. **Y-131 A tap on a service is lost right after picking a client.** `BookWindowUITests` fails at its last
   step on `main` too (3 of 3 finished runs, 2026-12-27): the booking is saved with no service and no
   price. The recording shows the popup moving as the keyboard hides; that the tap lands in that
   movement is a guess. First try it by hand on a phone: if a quick tap is lost there, fix the popup,
   otherwise the test's wait.
2. **Google Calendar.** Verification submitted on 2026-12-17, under review. Meanwhile: conflicts with
   events (events block like plans; design paused, decisions made). Once verified, drop `#if DEBUG`.
3. **Tests** against the Firebase emulator: security rules, the main flows end to end, the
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
