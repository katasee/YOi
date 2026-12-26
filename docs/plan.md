# YOi: plan

What is in progress and what is next, 100 lines at most. A finished item moves to the top of "Done"
in `docs/plan-archive.md`, where the details of every item below also are: search it by name.

## In progress

- **Backend stage** (order set by the user): server, account deletion, online booking, SMS,
  subscription. The first two are done.
- **Online booking.** The server, the page and the Worker are live. The app screen
  saves its settings (Y-121), but releases hide it until step 4. Mockup of the notifications:
  https://claude.ai/artifact/MQA5UkSAnyXjnwz6YEc6Ag
  1. **Y-127 offline, told to the master:** the rules refuse a change made over an online booking she
     has not seen (Y-122), but silently, so she thinks the window is deleted. Nothing is blocked
     offline. Only with online booking on:
     - a yellow strip in Розклад without internet: new online bookings are not visible, some changes
       may not be saved. Mockup: https://claude.ai/artifact/FSNW41q87SVoP3JcLLLVi4
     - when the server refuses a change, a message naming the window and why. It is lost if the app
       is closed before the connection returns; the notifications below cover that.
  2. **Y-124 notifications, logic:** the server writes one with each booking and keeps what she has
     seen; a tap opens the booking. Remove `-sampleNotifications` (Y-123).
  3. **Y-126 old links:** after a change the old link leads to her page, and nobody else can take it
     for 30 days; the app warns her. After account deletion: "not found", held for 14 days. Now it is
     freed at once, and clients could reach another master.
  4. **Y-125 push,** by a switch on the «Онлайн-запис» screen; may be split. Then remove `#if DEBUG`
     around the Profile row and the bell in Розклад: a master must not get bookings she is not told about.
  - Check live: "Додати в календар" inside Instagram.
  - Before clients get links: a section for them in the privacy policy, and the 14 days of Y-126.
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
