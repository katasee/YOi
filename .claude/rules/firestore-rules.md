---
paths:
  - "firestore.rules"
---
# Firestore security rules

Deployed **by hand** in Firebase Console → Firestore → Rules. Publish them before a build that needs
them reaches a phone: most writes are fire-and-forget, so a refusal is never seen.

- One gate, `isVerifiedOwner(uid)`. The exception is `create` of `users/{uid}`: sign-up writes it
  before the email is verified. No roles.
- `write` includes delete, where `request.resource` is `null`. Validation goes on
  `create, update`, with `delete` allowed separately.
- `monthlyStats` has no `update` on purpose: a summary is written once.
- `writesOnly(keys)` lists what the **model encodes**, not what the form shows: leaving `uid` out broke
  every sign-up in production. Never `affectedKeys()`: it counts removed keys and refuses a rewrite
  that drops a legacy field.
- Check a field with `isWritten(key)`, so a legacy value never blocks an unrelated update.
- `bookedOnline` on a slot is set only by the server, so it is left out of `writesOnly` on purpose. The app
  may only remove it: that is how a write says the master saw the online booking she is changing. A
  build from before Y-122 never does, so it cannot cancel an online booking, and fails silently.
- String caps are generous on purpose: the forms have no limits.
- A new onboarding step, currency or stored property is an edit here in the same PR.
- The Rules Playground cannot check `clients`: its timestamp type fails there. Its `update` merges the
  fields into the stored document, so it cannot show a write that **removes** one: check that live.
- `bookingNotifications` are deleted by a TTL policy on `expiresAt`, set in Google Cloud Console → Firestore →
  Time-to-live, not in this file. Without it client names stay forever.
