# Backend

Our own server beside Firebase, for what a phone cannot do (`docs/adr/002-own-server.md`). NestJS 11
on Node 24, TypeScript `strict`, npm. It serves `https://api.getyoi.app`.

```bash
cd backend && npm run lint && npm run build && npm test && npm run test:e2e   # after every task
cd backend && npm run start:local                                            # local server on :3000
```

All four, because each catches something else: `lint` a floating promise (`--fix` rewrites
formatting, so run it before the commit), `build` files no test imports. **A push to `main` that
touches `backend/` deploys.**

## Structure

- A Nest module per feature, thin controllers, dependencies behind an interface with a `Symbol`
  token, so tests swap in a fake.
- One store per feature is the only code that reads Firestore. Google auth is reached only through
  `TokenVerifier`. Time comes from `CLOCK`.
- A business rule is a function passed to the store, so the fake runs the same one.

## Access and keys

- **Every route needs a Firebase ID token** with a verified email unless it is `@Public()`. The Admin
  SDK bypasses `firestore.rules`, so the guard is the only check: act on the caller's `uid` only.
- `401` is an allowlist of known refusals; anything unknown is `503`, so an outage never tells a
  master to sign in again. A failed public-key fetch has the **same code** as a garbage token and
  differs only by message: recheck `backend/src/firebase/verifier-outage.ts` on a major
  `firebase-admin` update.
- Account deletion also needs a sign-in at most 5 minutes old, so a stolen token cannot wipe an
  account. It forgets the phones too; the Auth user is deleted by the app afterwards.
- A booking address never changes and is held for 14 days after account deletion, for the same person
  too: old links must not lead to another master. The hold stores no uid.
- No keys in git or logs. Log a `uid` or an error code, never a token, an email or client data. The
  service-account key is kept outside the repo and in the gitignored local environment file; the
  agent never reads either, and a hook blocks commands that name them.

## Firestore from the server

- Free windows cannot be queried: a missing field matches nothing, not even `== null`. Read from
  today and filter in code.
- Settings and the public slug index are written in one transaction, only by the server. Settings are
  written whole, so a removed field disappears.
- A booking is one transaction: on a conflict Firestore retries it, and the retry finds the window
  taken. Ids from a client must refuse `.`, `..` and `__x__`, which Firestore reserves.
- A client or booking written here must have the shape the app writes and `firestore.rules` checks.
- Expired documents are deleted by a later write, not by a Firestore TTL policy: TTL needs billing, and
  the project is on the free plan. Notifications go with the master's next booking, address holds with
  the next page save or account deletion of any master.
- A public response returns only what the page shows. "Today" and the lead time are in the page's
  saved zone.
- The slug rules exist in the app too: change both together.
- `devices/{token}` is top-level so that a phone has one owner: a sign-in to another account takes it
  over. Under `users/{uid}` the previous master's bookings would still reach it.
- **Public routes reach Firestore only through `PublicPages`**, which keeps a page for 5 minutes and stops
  at a daily read budget: the free plan's 50 000 reads are shared with the app, so anonymous visitors
  must not spend them all. A new public read is counted there too; only the push after a booking reads
  the phones outside it. Both are in memory: a deploy starts the count again.
- A refused booking drops the kept windows only if they would have allowed it. Dropped on every
  refusal, made-up bookings would make the server read everything again and spend the budget.
- Public routes are throttled per client address, in memory: correct for one instance only. An IPv6
  client is its /64 network, since one connection owns all of it: a custom `getTracker` in the options
  skips the library's masking.

## Push

- Straight to Apple, without Firebase Cloud Messaging (user, Y-125).
- **A push never affects a booking**: it goes after the transaction, the response does not wait for it,
  and `BookingPush.notify` never rejects.
- Apple refuses a provider token renewed more often than every 20 minutes or older than an hour.
