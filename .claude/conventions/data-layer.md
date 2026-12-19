# Data layer

- `Slot.date`/`time` are plain `String`
  (`yyyy-MM-dd`/`HH:mm`) but must never be produced by an inline `DateFormatter` — always go
  through `YOi/YOi/Utilities/DateFormat.swift`.
  That file splits into three kinds: **storage** formatters (`DateFormat.date`/`DateFormat.time`) pin
  `en_US_POSIX` locale so the string written to Firestore can't be corrupted by device
  locale/calendar; **display** formatters (`DateFormat.dayNumber`/`weekdayLetter`/`monthYear`) use
  `Locale.current` so on-screen dates follow the app's language — the app is multilingual via the
  String Catalog, so display formatters must never hardcode a locale; **message** formatters
  (`DateFormat.messageDay`/`messageTime`, `d.MM`/`H:mm`, M-35.2) pin `en_US_POSIX` like storage
  ones, because the "Надіслати графік" text is the master's own fixed format (`1.10-9:00/11:00`)
  and must not follow the device locale either — but it is never stored, hence its own name. Its
  date *words* (Y-70: `messageWeekday(_:)`, `messageWeekdayDayMonth(_:)`) take the locale of the
  message language the master picked, never `Locale.current` — they are functions, not `static
  let`s, because that locale changes per send. All
  three use the device's zone, `DateFormat.timeZone` (`.autoupdatingCurrent`, Y-74; `Europe/Warsaw`
  was pinned before). The zone is `private`; the rest of the app reaches it only through
  `DateFormat.calendar` and the formatters. `.current` would be captured once by
  these `static let`s and miss a zone change until a relaunch. Stored strings carry no zone, so a
  change moves nothing stored, only what counts as today and past. `firestore.rules` regex-validates the storage format server-side
  (`hasValidSlotFormat(_:)`) as defense in depth. Times shown on screen must go through
  `DateFormat.displayTime(_:)` rather than printing the stored `HH:mm` string (`SlotItem.timeText`
  does) — it uses `setLocalizedDateFormatFromTemplate("jmm")`, so an English device gets
  "9:00 AM". Use the `"jmm"` template, not `"j"`: the latter silently drops minutes.
  **Any display formatter that combines more than one field must go through
  `templateFormatter(_:)`, never a fixed `dateFormat` string.** A fixed pattern pins the *order* of
  the fields and lets the locale change only the words: `"d MMMM"` gives the correct "12 серпня" in
  Ukrainian and the wrong "12 August" in English, where the convention is "August 12". The template
  (`"dMMMM"`) states which fields are wanted and lets the locale order them. The one deliberate
  exception is `monthYear`, which keeps the fixed `"LLLL y"`: `LLLL` is the *standalone* month form
  ("Серпень 2026"), while a template would produce the genitive "серпня 2026" — wrong for a bare
  month header. Don't "fix" that one.
- **A phone number goes through `YOi/YOi/Utilities/PhoneFormat.swift`, never a raw string.**
  Same storage/display split as `DateFormat`: Firestore holds one canonical form per country
  (`PhoneCountry`, Y-73: `+48` or `+380` + exactly 9 digits, e.g. `+48600123456`), the screen shows
  `+48 600 123 456` / `+380 50 123 45 67`, and the edit field holds the spaced text while the view
  model derives the digits from it. A stored phone's country is read from its prefix
  (`PhoneFormat.parsed(_:)`); nothing else records it. `display(_:)` returns
  anything it cannot parse **verbatim** rather than mangling it, which is what keeps values written
  before the format existed (or by hand in the Console) readable. A new country is one more
  `PhoneCountry` case (code, length, groups, trunk prefix); the form's `PhoneCountryMenu` lists
  `allCases`, and a new client's default is the newest client's country, else the region. `firestore.rules` does **not** regex-validate this, unlike `hasValidSlotFormat(_:)` —
  a malformed phone breaks nothing server-side.
- Firestore's Codable convenience methods — `setData(from:)`, `addDocument(from:)` — have **no
  `async` overload** in this SDK version, only `throws` with an optional completion closure.
  Writing `try await someRef.setData(from: model)` compiles but silently resolves to the sync
  overload (Swift warns "No 'async' operations occur..."), so the write becomes fire-and-forget —
  errors never surface. Always encode manually with `Firestore.Encoder().encode(_:)` and call the
  raw dictionary method instead (`setData(_:)` / `addDocument(data:)`), which Swift auto-bridges
  from the underlying ObjC `completion: (NSError?) -> Void` overload into a real `async throws`.
  The compiler warning **"No 'async' operations occur within 'await' expression"** is the tell —
  treat it as a real, actionable bug report, not noise. That's different from the stale SourceKit
  "No such module"/"Cannot find type" errors that show up after almost every file write and clear
  themselves once indexing catches up (verify those against an actual `xcodebuild` run, not at
  face value) — the async-operations warning is a genuine compiler diagnostic about the code as
  written and won't go away on its own.
- **The deliberate fire-and-forget writes are `FirestoreClientRepository`'s `add`, `update` and
  `delete`, `FirestoreServiceRepository`'s `add` and `reorder(ids:)`, `FirestoreSlotRepository`'s `add`, `book`, `addBooked`, `clearBooking` and `delete`,
  `FirestoreEventTemplateRepository`'s `add`, `update` and `delete`, and
  `FirestoreEventRepository`'s `add`, `update` and `delete`, and
  `FirestoreMonthlySummaryRepository`'s `add` and `delete(ids:)`, and
  `FirestoreOnboardingRepository`'s `save`, and `FirestoreMessageTemplateRepository`'s `save`, and `FirestoreCurrencyRepository`'s `save`** (user decisions: `add` in
  M-32.4, `update`/`delete` in M-32.5, slots in M-33.2, booking in M-34.1, `addBooked` in Y-53, templates in M-37.2,
  plans in M-37.4 and their `update` in M-37.6, the month archive in M-38.1 and its `delete(ids:)` in Y-61, a service's `add` in Y-58, the service order in Y-60, the tour's step in Y-68, the message template in Y-71, the currency in Y-72,
  where the protocol itself declares them plain `throws`). Awaiting a write waits
  for the *server* acknowledgement, so offline the client popups spun forever with Cancel disabled,
  although the change was already in the local cache and on screen. They now pass
  `completion: nil`: the write lands locally at once and Firestore syncs it later. The cost is that a
  server rejection goes unseen — acceptable because `hasValidClientFormat()` checks what
  `ClientFormViewModel` already enforces, and a delete validates nothing. Encoding and
  "not signed in" errors still throw. `update` and `delete` are declared `throws` without `async`
  (a sync method satisfies the protocol's `async throws`): calling a completion-handler API inside
  an `async` function raises "consider using asynchronous alternative function". Every other
  write still awaits; don't copy this without the same reasoning (a service's `update` and
  `delete` still spin offline in "Мої послуги", not yet changed).
  `ClientRepository.add` and `ServiceRepository.add` return the new document id: `addDocument`
  builds the reference — and its auto id — on the device before anything is sent, so a client or
  service created from the booking popup can be picked at once, offline too. Booking writes are `setData(merge: true)` on the slot document;
  a cleared field is `FieldValue.delete()`, never `null`. "Заповнити місяць" merges only `date` and
  `time`, which is what keeps a booking alive when a filled month covers it — don't turn either
  write into a plain `setData`, it would replace the whole document. A new booked window
  (`addBooked`, Y-53 quick add; a `WriteBatch` of several since Y-94's regular booking, so they
  land together or not at all) is one merged write of the booking fields together with `date`
  and `time` — never `add` then `book`: `book` alone creates a document without them, which the
  bounded `slots` query never reads. A plan's `update` (M-37.6)
  is `updateData` with all six fields: a plan deleted while its popup was open fails the write
  instead of being recreated, which both `setData` forms would do. A template's `update` is `updateData`
  for the same reason (Y-66). `templateId` is optional (a
  one-off plan has none, Y-58), and `Firestore.Encoder` omits a `nil`, so `update` writes
  `FieldValue.delete()` for it — otherwise a plan changed to one-off would keep its old id.
  The message template (Y-71, `users/{uid}/settings/sendSchedule`) is the one plain `setData`
  without `merge`: the model is the whole document, and «Скинути» removes a language's key from
  `headers`/`footers` — a merge never deletes a map key it was not given, so the old text would
  stay on the server. A missing or undecodable document reads as `MessageTemplate()`.
- Realtime data uses **async/await + `AsyncThrowingStream`**, not Combine. Each Firestore
  `addSnapshotListener` callback yields the full current array for that query;
  `continuation.onTermination` removes the listener. **A failed listener is never shown as empty
  data** (Y-79): a swallowed error yields `[]`, and an empty client base or day after a failed
  listener reads as lost data. Every consumer catches the error, clears what it owned (a listener
  can fail after a good snapshot, when access is revoked mid-session) and shows its screen's
  load-failed state — `ListStatusOverlay` with the screen's "loadFailed" keys and `hasFailed: true`,
  which adds a `Destructive` `wifi.exclamationmark` above the title so it does not read as an
  empty list (Мої послуги, Мої плани, Клієнти, Розклад, Статистика, and since Y-92 the client
  card and plan history). Розклад counts a failure of **any** of
  its six listeners as a schedule failure and shows no day at all: a day without its plans invites
  a double booking. Each listener there owns one entry of a `Set`, so a listener that re-attaches
  on a tab return clears only its own failure, on its first snapshot (Y-95). The client card and plan history do the same with
  one flag per listener (Y-92): a failed visits or events listener hides the whole screen, not
  just its section. They hide the client or template while failed instead of clearing it: the
  loaded value is how a re-attached listener's `nil` snapshot is read as "deleted on another
  device", and a cleared one left the screen spinning. A list clears `hasFailed` on its first snapshot, not when it re-attaches, so
  it never reads as an empty base while it reloads. Клієнти's "+" waits for a loaded list:
  without it the form knows no taken handles. `observeClients()` builds the stream with
  `makeStream(of:bufferingPolicy: .bufferingNewest(1))` — every snapshot is the full list, so
  only the latest one matters — and the fakes' `FakeCollection` (Y-92) keeps its state in a
  `Mutex` so `onTermination` can drop a finished continuation without a data race.
  `observeClient(id:)` (M-32.5) listens to one document and yields `nil` when it does not exist
  (`try? snapshot.data(as:)`). Every throwing stream goes through
  `AsyncThrowingStream.listening(_:read:)` (`Services/Firestore/AsyncThrowingStream+Listener.swift`,
  moved out of `FirestoreClientRepository` in M-33.2 when `slots` became the second user): the
  caller says what to listen to and how to read a snapshot, the helper owns the stream, the error
  and `onTermination`. The fakes keep their own observer dictionary (`observe(_:)` in
  `FakeCollection`).
- **A listener reads its whole result again** whenever it re-attaches more than ~30 minutes after
  the last one, and a tab's `.task` re-attaches on every return to the tab. So a collection that
  only grows (`slots`, and `events` since M-37.4) is queried with a lower bound
  (`Slot.historyStart(now:)`, 3 months, on `date`), not
  read whole; reads are billed per document across all masters. The same bound limits how far back
  Розклад's "Перейти до дати" calendar pages (`Slot.historyStartDate(now:)`, the `Date` that
  `historyStart` formats), so it never offers months whose windows were not read. The client
  card's bookings (M-34.3) reuse the same bounded query and filter by `clientId`; a full
  per-client history would need its own `clientId ==` query, read whole on every card open.
- **Services have the master's own order** (Y-60): `Service.position: Int?`, read everywhere
  through `sortedByOrder()` (`Models/Service/Service+Order.swift`) — services without a position
  first, alphabetically, then by position — so data from before Y-60 stays alphabetical until the
  first drag. A new service is created with `nextPosition` (`max + 1`, or `0`), which lands it
  last in both states; the edit form and the star toggle carry `position` over, because `update`
  writes the model whole. A drop rewrites every position at once: `reorder(ids:)` is one
  `WriteBatch` of `updateData(["position": i])`, fire-and-forget. It is always the full list,
  inactive services included, so a move in a popup that only shows offered ones goes through
  `moving(_:to:)` on the full list and keeps the inactive ones in place. Accepted risk: if one
  service was deleted meanwhile (another device), the server rejects the whole batch unseen —
  `setData(merge:)` is no fix, it would create a document `hasValidServiceFormat()` rejects.
  Plans still sort with `sortedByName()`.
- **A new field added to a model whose collection already has documents must be optional.** Swift's
  synthesized `init(from:)` does **not** fall back to a property's default value — a missing key
  throws `keyNotFound`, so `var isActive = true` would break decoding for every pre-existing
  document and render the whole list empty. Declare `var isActive: Bool?` and hide the optional
  behind a computed accessor (`var isOffered: Bool { isActive ?? true }`) that the rest of the code
  reads instead. Write the field explicitly on create so only legacy documents rely on the fallback.
  Optional `var`s also keep the memberwise initializer source-compatible (they default to `nil`),
  so existing call sites don't need touching.
- **Money is `Int`, never `Double`.** `Service.price` is whole units of the cabinet currency (Y-72); `ServiceFormat` renders it with
  `.fractionLength(0)` and the input field uses `.numberPad`. `Double` accumulates rounding error
  once values get summed (the Stats screen does exactly that), and `.numberPad` has no decimal-
  separator key at all, which removes the whole class of locale-parsing bugs — no `FormatStyle`,
  no `.locale(.current)`, just `Int(text)`. If groszy are ever needed, switch to minor units
  (`Int` groszy), not back to floating point. Changing a stored numeric field's type is a data
  migration: a Firestore double decodes into `Int` only when it is whole (`800.0` yes, `450.5` no),
  and one bad document fails the whole query.
- In `firestore.rules`, **`write` means create + update + delete**, and on a delete
  `request.resource` is `null`. Any rule that validates incoming fields must therefore be attached
  to `create, update` with `delete` allowed separately — `allow write: if isOwner(uid) &&
  hasValidServiceFormat()` silently breaks deletion. `services`, `clients`, `slots`,
  `eventTemplates` and `events` are all split this way. `monthlyStats` (M-38.1) has `create` and
  `delete` but no `update`: a month's summary is written once and never rewritten.
- **Every collection's rules list the fields a write may set, and cap string sizes** (Y-76).
  `writesOnly(keys)` checks the whole document on create and only the added and changed keys on
  update — never `affectedKeys()`, which also counts removed keys, so a whole-document rewrite that
  drops a legacy key (an old service field, `role` on a pre-M-30 profile) would be rejected.
  Per-field checks go through `isWritten(key)`, true only when this write sets or changes the
  field, so a legacy value never blocks an unrelated update. Caps are generous on purpose (names
  200, phone 20, ids 128, emoji 16, message texts 1000), because the fire-and-forget writes would
  hide a rejection: the forms have no length limits. **The list is what the model encodes, not
  what the form shows** — `UserProfile` stores `uid` as a field, and leaving it out of the list
  broke every sign-up in production until it was found on a device (the Playground test document
  had been built by hand without it). A new stored property is a rules edit in the same PR. The
  profile's `email` must equal the token's, compared `.lower()` on both sides, whenever it is
  written. The Rules Playground cannot check `clients`: its own timestamp type reads as
  "not a timestamp", so every client create is denied there.
- **Sign-out wipes the Firestore cache** (Y-76): `FirebaseAuthRepository.signOut()` calls
  `terminate()` and `clearPersistence()` after `Auth.signOut()`, so a client base does not stay on
  a phone after sign-out or account deletion (`reset()` runs `signOut()` too). A terminated
  instance is dead, so every repository reaches Firestore through a computed
  `private var db: Firestore { Firestore.firestore() }` — a stored `let` in `RootViewModel`'s
  repository, which outlives the sign-out, would keep the dead one. Unsynced fire-and-forget writes
  are dropped with the cache when the master signs out offline; waiting for them would hang.
- **A month is archived only once it leaves the live window** (Y-61). Розклад books back to
  `Slot.liveMonthsStartDate(now:)` (`Slot+History.swift`, the 1st of the oldest whole month the
  bounded listener reads), and Статистика computes every month from there on live. So
  `syncMonthArchive()` writes a summary only for months before that date — from the newest
  stored one before it, or just the month before it when none is — and deletes any summary stored
  for a month still inside (written by the pre-Y-61 rule, at the month's end). Never archive a
  month that can still be booked: the rules have no `update`, so its summary would stay stale.
- **A write that freezes data reads from the server, not the cache.** The `monthlyStats` archive
  reads ids and slots with `getDocuments(source: .server)`: a listener's first snapshot comes from
  the local cache, which is empty after a fresh install, and a summary written from it would be a
  permanent zero. Offline the read throws and the archive waits for the next launch.
- **A slot is a window, booked or not** (`Models/Slot/`: `date`, `time`, `clientId?` + the
  service snapshot `serviceId?`/`serviceName?`/`servicePrice?` since M-34.1 — no end time, no
  status). It replaced the old `Block` (`available → pending → confirmed`, an end time), which
  M-38 deleted together with `blocks` once Статистика was recomputed from slots. With no end time
  there is no duration, so nothing in the app counts hours. `firestore.rules` is deployed manually
  via Firebase Console — no CLI/CI hookup.
- **A client has one handle, Instagram or Telegram, never both** (Y-101). Read through
  `Client.handle: ClientHandle?` (Instagram first for a legacy document with both); the form's
  `update` writes the whole document, so switching the network drops the other key.
  `Client.messengers` is stored as raw strings and read through `reachableMessengers`, which skips
  a value this build does not know — a `[ClientMessenger]` would fail the decode of the whole list.
- **A booking is a client or a typed note, never both** (Y-89). `Slot.note: String?` holds what
  the master typed in "Хто прийде" ("Аня манік", "мама") when she did not pick a client; read
  through `Slot.guest: SlotGuest?` (`.client(id:)` / `.note(_:)`), and a legacy document with both
  reads as the client. `isBooked` is `guest != nil` — never test `clientId == nil` for "free",
  a text booking would read as an open window. `SlotBooking` carries a `SlotGuest`, and every
  booking write sets one of `clientId`/`note` and `FieldValue.delete()`s the other, so booking a
  client where a note was leaves no note behind. A name on screen goes through
  `ClientDirectory.name(for: SlotGuest)`. Статистика counts distinct guests: a client by id, a
  note lowercased, so "Мама" twice is one client.
- **Independent cabinets, no roles** (since M-30). Every account is a master; sign-up creates
  `users/{uid}` (`name`, `email`), and all her data lives under it: `users/{uid}/services`,
  `users/{uid}/slots`, and every later collection. The Firestore repositories resolve the path with
  `Firestore.userCollection(_:)` from the signed-in user. `firestore.rules` has one gate,
  `isVerifiedOwner(uid)` (owner and `request.auth.token.email_verified`), on the user document and
  everything below it — no `get()` lookups, no role field (old documents may still carry `role`;
  `UserProfile` ignores it). The one exception is `create` of `users/{uid}`, which only needs the
  owner: sign-up writes it before the email is verified. Because the rules read the claim from the
  ID token, the token is force-refreshed right after verification — in `VerifyEmailViewModel.check()`
  on the usual path, or in `RootViewModel.refresh()` when it first sees the flag flip at launch.
  A signed-in user with no `users/{uid}` document gets one recreated by `RootViewModel` (name = the
  email's local part) instead of being signed out, so a half-finished sign-up or account deletion
  never locks the email out.
- **The onboarding step is a string on `users/{uid}`, read through an enum** (Y-68).
  `UserProfile.onboardingStep: String?`, read as `tourStep: OnboardingStep?`: a missing field is
  an account from before the tour (no tour), `finished` is a tour ended or closed, and a value this
  build does not know reads as no tour instead of failing the profile decode — which would lock the
  master out. `writeProfile` writes `welcome` (sign-up and a recreated profile). `firestore.rules`
  pins the value to the seven steps in `hasValidProfile()`, so a new step is a rules edit in the
  same PR. `UserProfile.currency: String?` (Y-72) follows the same rule: read as
  `selectedCurrency`, a missing or unknown code is `PLN`, `writeProfile` stores
  `Currency.regional(Locale.current.region)`, and `hasValidProfile()` pins the four codes.
  Prices carry no currency of their own — `servicePrice` and `monthlyStats` are plain `Int`s in
  whatever the cabinet currency is, so a switch relabels history too.
- **Calendar events are never stored** (Y-102, Google since Y-105). The iPhone calendar's
  events are read from EventKit, Google's from `events.list`, into memory each time; nothing of
  them reaches Firestore, so `firestore.rules` does not change. Only the connection flag (iPhone), the connected Google email
  (`googleCalendar.account`, so a launch offline still knows the account and shows the red line)
  and the selected calendar ids are kept, in `UserDefaults` on the device; disconnecting — which
  YOi sign-out does — removes the email.
- **The morning digest stores nothing in Firestore** (Y-107). Its toggle and time are
  `UserDefaults` on the device (`morningDigest.isEnabled`, `morningDigest.minutes`); the
  notifications themselves live only in iOS's pending queue (ids `digest-yyyy-MM-dd`), with
  their text fixed when scheduled. No rules change.
- **Account data is deleted on the server** (Y-109). "Видалити акаунт" calls
  `DELETE https://api.getyoi.app/account` (`ServerUserDataRepository`), which runs
  `recursiveDelete` on `users/{uid}`: every subcollection goes, whatever its name, so a new
  collection needs no list (the app's `FirestoreUserDataRepository.collections` was deleted).
  Old app versions still delete through their own list, which the rules still allow. A failed
  call deletes nothing else: the Auth user stays, and the master can retry.
