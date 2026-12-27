---
paths:
  - "YOi/Models/**"
  - "YOi/Services/**"
  - "YOi/Utilities/**"
---
# Data

Everything a master owns lives under `users/{uid}/`; repositories reach it through
`Firestore.userCollection(_:)`, never a hard-coded path. A stored field is also a change in
`firestore.rules` in the same PR (root `.claude/rules/firestore-rules.md`).

## Formats

- Dates and times go through `DateFormat.swift`, never an inline `DateFormatter`. **Storage** and
  **message** formatters pin `en_US_POSIX`; **display** ones follow the device. Message *words* take
  the language picked for the message.
- A display format with several fields goes through `templateFormatter(_:)`: a fixed pattern pins the
  order ("12 August" in English). `monthYear` is the exception: a template gives a genitive month.
  Times use `"jmm"`; `"j"` drops minutes.
- Stored strings carry no zone. The zone is the device's `.autoupdatingCurrent`: `.current` in a
  `static let` misses a zone change.
- A phone goes through `PhoneFormat.swift`: one canonical form stored, spaced text shown, and
  anything unparsable shown verbatim. A new country is one more `PhoneCountry` case.
- **Money is `Int`**, whole units of the cabinet currency, never `Double`. If minor units are ever
  needed, store them as `Int`. Prices carry no currency, so switching it relabels history.

## Models

- **A new field on an existing collection is optional**, with a computed accessor for the default:
  the synthesized decoder throws on a missing key, and one bad document empties the whole list.
- A stored enum is a raw string read through an accessor, so a value this build does not know never
  fails the decode.
- `Slot` is a window, booked or not, with **no end time**: nothing counts hours. Read who comes
  through `Slot.guest` (a client **or** a typed note); never test `clientId == nil` for "free".
- A client has one handle, read through `Client.handle`; messengers through `reachableMessengers`.
- Services keep the master's own order: read through `sortedByOrder()`, and carry `position` over
  in every edit, because `update` writes the whole model.
- `BookingSlug.swift` repeats the server's `backend/src/booking/slug.ts`: change both together.

## Writes

- **Never `setData(from:)` or `addDocument(from:)`**: they have no `async` form, so `await` compiles
  and errors vanish. Encode with `Firestore.Encoder()`, then call the dictionary method.
- **Most writes the master makes are fire-and-forget on purpose** (`completion: nil`): awaiting waits
  for the server, and offline the popup spun forever. The cost: a server rejection is never seen,
  except on a slot: there every write that can meet an online booking passes `reporting(_:)`, or she
  believes a change that did not happen. The refusal alone does not prove a client booked (App Check
  refuses with the same code), so the window is read from the server before she is told. A refused `clearBooking` stays silent: offline it only follows
  her own refused booking.
  Only copy this where the form already enforces what the rules check. Editing and deleting a
  service still await.
- Clear a field with `FieldValue.delete()`: the encoder omits `nil`, so the old value would stay.
- Booking writes merge, and set one of `clientId` / `note` while deleting the other. A new booked
  window is one write with `date` and `time`: without them the bounded query never reads it.
  "Заповнити місяць" merges only `date` and `time`, which keeps an existing booking.
- Only a write that **saw the online booking** may remove `bookedOnline`; the rules refuse the rest. What
  she saw is the row or popup she confirmed (`ShownWindow`), never the latest snapshot, and "booked" is
  not enough: offline it may be her own booking, made over an online one she has not received yet.
- Until a queued write is answered, a local slot mixes its fields with the server's: her own guest can
  carry someone else's `bookedOnline`. So the flag counts only without `hasPendingWrites`, and the
  listener needs `includeMetadataChanges` to learn when the write is settled.
- "Постійний запис" writes window by window: in a batch one refusal would drop every booking.
- An edit of something that may have been deleted meanwhile uses `updateData`, which fails instead
  of recreating it.
- Seen notifications are updated one by one, not in a batch: the server deletes old ones, and one missing
  document refuses the whole batch.
- The message template is the one whole `setData`: a merge never removes a map key.
- `reorder(ids:)` always sends the full list, stopped services included. If one was deleted
  meanwhile the whole batch is refused: accepted; a merge would create a broken document.
- **The booking page is read from Firestore but written only through our server** (`YOiAPI`): it owns
  the slug index, so a direct write would leave the public link pointing at the wrong page.

## Reads

- Realtime is `AsyncThrowingStream` through `AsyncThrowingStream.listening`, not Combine.
- **A failed listener is never shown as empty data**: it reads as lost data. Catch it and show the
  load-failed state. Розклад fails as a whole if any listener fails: a day without its plans invites
  a double booking. Clear the failure on the first snapshot, not on re-attach. A detail screen hides
  its loaded value rather than clearing it, or a `nil` snapshot is no longer read as "deleted".
- **A missing document is "nothing stored" only once the server confirms it.** Offline the cache
  answers "missing" too, and an empty form over a live page would wipe it on save: listen with
  `includeMetadataChanges` and skip an absence from the cache.
- Reads are billed and a listener re-reads everything when it re-attaches, so a growing collection
  is queried from `Slot.historyStart(now:)`.
- **Never tell her something is gone from what a screen's listeners hold**: they stop on another tab and
  under a pushed screen, so the data can be older than the notification she tapped. Ask the server.
- `BookingNotification.keptDays` repeats the server's `backend/src/booking/public/booking-notification.ts`:
  change both together.
- **A write that freezes data reads from the server**, not the cache: after a reinstall the cache is
  empty and the archive would store a permanent zero.
- Archive a month only once it can no longer be booked (`Slot.liveMonthsStartDate(now:)`): a stored
  summary cannot be updated.
- Reach Firestore through a computed `db`, never a stored one: sign-out terminates the instance and
  wipes the cache, so a client base does not stay on the phone.

## Outside Firestore

- Events of the iPhone and Google calendars are never stored. Calendar choices and the morning digest
  are device settings in `UserDefaults`.
- Google has no change notification: it is refreshed only while Розклад is open and when the app
  becomes active.
- Account data is deleted by the server (`UserDataRepository`), so a new collection needs no list.
  If that call fails nothing else is deleted and she can retry. The app waits on our server for
  nothing else she already had.
