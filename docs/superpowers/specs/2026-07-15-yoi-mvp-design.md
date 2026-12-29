# YOi — Product Spec

First approved: 2026-07-15 (two cabinets: master + client).
Rewritten: 2026-10-09 for the **master-only pivot** (independent cabinets, one per master). The two-cabinet version lives in git history;
the full pivot design (alternatives, data model detail, open points) is
`docs/superpowers/specs/2026-10-09-master-only-pivot-design.md`. PRs M-30…M-38 (`docs/plan.md`,
item 9) moved the code there: since M-38 every screen reads `slots`, and the old `blocks` are gone.

## Goal

An iOS app for any master who books clients — nails, hair, brows, massage. Each master signs up and gets an independent cabinet: her client base,
her free windows, her bookings and her personal plans in one calendar. It replaces the Notes list she keeps today and the screenshot she posts to
Instagram. Clients never use the app — they write to the master in Instagram (or by phone) and
she books them herself, or they book a free window on her web page (below).

## Scope

- One SwiftUI app; every user is a master. Sign-up and sign-in with Apple, Google, or email +
  password (email verification before the cabinet opens), forgot password, change password (email
  accounts only), delete account with all her data (App Store requires in-app deletion; Apple and
  Google accounts confirm it through their provider, and Apple's token is revoked) — the last two on
  a Profile screen. No roles, no salons.
- Firebase Auth + Cloud Firestore; all of a master's data lives under `users/{uid}/`, readable and
  writable only by her.
  Kept behind repository protocols so it can be swapped for SwiftData + CloudKit later.
- No reminders to clients, no payments, nothing sent automatically to Instagram. The master gets
  her own local daily digest (Y-107): today's bookings and plans at a time she picks in Кабінет, per
  device, no server.
- With online booking on, Розклад says when there is no internet. A change of hers that a client's
  online booking overtook is not saved, and an alert names the window (Y-127).
- She is told about each online booking by a bell in Розклад with a list of the last 30 days and a
  banner; a tap opens its day with the booking highlighted (Y-129). With YOi closed she gets a push,
  if she turned it on for this phone (Y-132).
- Light and dark themes (System / Light / Dark, per device), chosen on the Profile screen, which
  the round person button next to the "Кабінет" title opens.
- One currency per cabinet (Y-72): `PLN`, `UAH`, `USD` or `EUR`, chosen on the Profile screen and
  stored on the account; a new account starts from the iPhone's region (Ukraine → `UAH`, else
  `PLN`). Switching relabels every price; nothing converts.
- An onboarding tour, once, for new accounts only (Y-67/Y-68): welcome → a service → a client →
  free windows → send the schedule → a booking → «Все готово!». Each step waits for its data,
  steps already done are skipped, and it resumes where it stopped on any device. No way to replay
  it. The welcome card also shows the cabinet currency (the regional guess) and changes it
  (Y-84).
- Her iPhone calendar in Розклад (Y-102): connected from Кабінет → «Календарі» with the system
  permission, she picks calendars and their events show in the day list beside windows and plans,
  as cells in the Month table, and as a blue dot under the day in Fill month, My plan and Jump to
  date (Y-103).
  Read only, on the device, never stored or sent. Google Calendar directly (Y-104 connect,
  Y-105 events in the day list, refreshed every 5 minutes while Розклад is open) is built and
  stays hidden until Google verifies the app (`docs/plan.md` item 35,
  `2026-12-06-google-calendar-design.md`).
- A public booking page, `getyoi.app/book/<slug>` (Y-110…Y-116), served by our own server
  (`backend/`): the client picks a service, a day and a time, leaves a name and one contact, and
  the window is booked in the master's cabinet; no account, no payment. In Ukrainian, Polish and
  English. The page is live. The app has its settings screen, Кабінет → «Онлайн-запис» (Y-117).
- The interface in Ukrainian, Polish (Y-85) and English, following the iPhone's language; any
  other language falls back to English.

## Data model (Firestore)

```
users/{uid}              name, email, onboardingStep? (missing = no tour),
                         currency? (PLN/UAH/USD/EUR, missing = PLN)  — created at sign-up
… and under it:
clients/{autoId}         name?, instagram? or telegram? (lowercased, no "@"),
                         phone? (+48 or +380 + 9 digits), messengers? (whatsapp/viber/telegram),
                         createdAt, lastBookedAt?          — name or a handle required
slots/{yyyy-MM-dd_HHmm}  date, time, clientId? or note?, serviceId?, serviceName?, servicePrice?
                         — neither = free window; id from date+time, so no duplicates
events/{autoId}          date, startTime, endTime, templateId? + emoji/name snapshot
                         (no templateId = a one-off plan, typed in place, Y-58)
                         (weekdays[] + fromDate, skippedDates[] with the weekly repeat)
eventTemplates/{autoId}  emoji, name                                      — "Мої справи"
services/{autoId}        name, price (whole units of the cabinet currency), isActive? (offered to clients),
                         position? (her own order), emoji? (Мої послуги and the booking page only)
settings/bookingPage     the public page's settings                — written only by the server
bookingNotifications/{autoId}
                         date, time, clientId, clientName, serviceName, createdAt, expiresAt, isSeen?
                         — written by the server with each online booking; the app only sets isSeen
```

Slots booked on the public page also carry `bookedOnline: true`. Outside `users/`, the server
keeps the page index and the phones that want pushes:

```
bookingPages/{slug}      uid, or heldUntil for 14 days after account deletion
devices/{token}          uid, environment, language — one phone, one owner
```

A slot is a **date + start time**; visits have no duration. Booking sets `clientId` or a typed `note` (Y-89) and a snapshot
of the service; cancelling clears them (the window is free again); rescheduling moves the booking
to another date/time in one batch and frees the old window.

## Navigation

Three tabs: **Розклад / Клієнти / Кабінет**. Кабінет (Y-136/Y-137) shows what the app can do and what is
already on: this month's income, whose card opens Статистика; online booking with its link; and tiles
for "Мої послуги", "Мої справи" (also from the personal-plan sheet), "Календарі" and "Графік дня". The
profile keeps the theme, the currency, the account and the app's info.

## Flows

1. **Clients** — add a client by an Instagram or Telegram handle (a menu on the field's prefix,
   Y-101) and/or name (+ optional phone, which "Пише в" chips mark as reachable in WhatsApp, Viber
   or Telegram). Search by name, handle or phone. The card opens the client's profile
   (`https://instagram.com/<handle>` or `https://t.me/<username>`), the chosen messengers by phone,
   and/or calls / texts the phone, and lists her bookings: "Заплановано" (nearest first) and
   "Історія записів" (newest first, or "Ще немає записів") — from the slots already read, i.e. the
   last 3 months and everything ahead, not a separate per-client query.
2. **Free windows** — the calendar button → "Вільні вікна на місяць": select several days on a month grid, pick
   hours, add them all at once. Repeat for days with other hours. The month in the Розклад
   header opens a month calendar to jump straight to any day (back to the 3 months of history that
   are read, forward without limit).
3. **Send the schedule** — "Надіслати графік" on Розклад: the free windows of a month (the
   current one from now on, later ones whole; arrows like a calendar) as text built from the
   master's template (Y-70): a header, one line per day in one of four formats (`1.10 — 9:00,
   11:00`, with the weekday, as a list, or the compact `1.10-9:00/11:00`) and a sign-off, in
   Українська, Polski or English, picked per send from a globe menu; header and sign-off are her
   own text per language («Налаштувати» → «Вигляд повідомлення»). "Скопіювати"
   copies it; "Надіслати" picks a client by search, copies it and opens her Instagram profile or
   an SMS with the text filled in. The stories image and the price list are out of scope for now.
4. **Book** — tap a free window (past ones too) → one popup: the "Хто прийде" field focused —
   whatever is typed is booked as a plain note on the slot (Y-88/Y-89; it never becomes a client),
   and matching clients under "Є в базі" can be picked instead, which replaces the field with a
   plate (✕ returns to the text); optionally a service — only starred ones are offered — then
   "Записати". "+ Новий клієнт" is always there and opens the client form over the popup;
   "+ Нова послуга", the last service chip (dashed), opens the "Мої послуги" form the same way and
   selects the new service — so a new master can book before filling "Мої послуги" (Y-57/Y-58).
   "+ Швидко додати" under a day books a client at a typed time without a window first; it works
   on past days too, back to the 1st of the oldest month the 3-month query loads in full, so a
   master who starts mid-month can enter the visits she already had (Y-61). On a past day it
   offers booking only — plans and free windows are for today and later.
   "Регулярний запис" (Y-93/Y-94), a row under "+ Новий клієнт" once a guest is chosen, books the
   same guest and service on several days × hours in one go: Fill month's calendar and hour
   chips, from today on (today's passed hours too). A free window at a chosen time is booked in
   place; a time that is already booked is named in a red line, and "Замінити" overwrites those
   bookings after a confirm step; plans follow Fill month's rules. There is no stored repeat
   rule — the master plans month by month.
5. **Booking actions** — tap a booked slot → Написати, Змінити послугу (always offered, with
   "+ Нова послуга" among the chips), Перенести, Картка
   клієнта (opens inside Розклад), Скасувати запис (asks first). Перенести (past bookings too):
   a scroller of days from today, that day's free windows or own time; same client and service,
   the old window becomes free, Розклад jumps to the new day. A deleted client keeps only the
   actions on the window; so does a text booking, which also skips the "tell the client" step
   after Перенести. Скасувати запис, or a swipe delete of a booked window, offers the same step with
   a reminder that the client does not know yet; not for a past booking, nor for a client without a
   contact that can carry a message. Where the recipient is known,
   "Надіслати @нік" copies the message and opens her chat; the master pastes and sends.
6. **Personal plans** — "Своя справа" (boxing, gym): a "Мої справи" template (emoji + name), or a
   one-off plan typed in place (an emoji tile that opens the emoji grid + a name; not saved as a
   template; a typed name and a template chip exclude each other), start–end, on one or several picked days (the "Мої справи" tab of Розклад's calendar button) or weekly on
   chosen days; shown in the day list as a light row, not a card like a booking (Y-138), tap → change (always offered: another template or a one-off name) / move / delete. A free window that overlaps a plan (assuming
   a 60-minute visit) is flagged and left out of what is published; it is not deleted. Adding
   something that overlaps on **one** day offers "Замінити" after a confirmation listing what
   changes: a plan deletes the windows under it (booked ones too); a booking or window trims the
   plan to end at it, or deletes the plan when it starts there. Over several days an overlap still
   blocks the add. A template has no on/off (Y-66): one no longer needed is deleted. Tapping a
   template opens its screen with the plan's upcoming and past events (within the bounded
   `events` window) and "Змінити".
7. **Month table** — Розклад switches between "Тиждень" (week strip + day list) and "Місяць"
   (Y-86/Y-87): the month as the master's Notes table, one row per day (empty days too, a band
   before each week), the day's windows and plans as cells in the day list's order, no column cap.
   Months page by arrows beside the switch or by the calendar behind the month in the header, back to
   the 3 months that are read. A cell opens the same popup as its row in the
   day list; a date opens that day in "Тиждень". No swipe-to-delete there. The table
   opens at the selected day, with the day before it at the top.

## Statistics (calendar month, navigable back)

- **Revenue** — sum of `servicePrice` over booked slots that already happened.
- **Expected** — the same over all booked slots of the month, past and future; hidden for a
  finished month.
- **Visits** — booked slots that already happened. **Clients** — distinct guests among them: a
  client by id, a typed note case-insensitively.
- **Free windows** — in the current month the ones still ahead; in a past month the unbooked ones.
- **Occupancy** — booked windows ÷ all windows of the month (past and future), as a percent;
  "—" for a month with no windows; no comparison.
- **Comparison with the previous month** — money (percent) and clients (count), full calendar
  months; hidden when the previous month earned nothing or is not fully loaded.
- **How far back** — the first month the 3-month slot query loads in full; older months come from
  stored monthly summaries in M-38.1. A month's summary is written only once it leaves that
  window, since until then it can still be booked into (Y-61).
- No "hours worked": visits have no duration.

## Out of scope

Client accounts or a client app; salons or data shared between masters; automatic sending to Instagram or any messenger; push notifications to
clients and reminders to them; payments; service durations; reviews, portfolio; price ranges;
no-show status; per-service statistics; currency
conversion and a currency per service or booking; recurring bookings created by a stored rule
(Регулярний запис books chosen dates once).
