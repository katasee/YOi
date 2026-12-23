# 002. Our own small server beside Firebase

Status: accepted (2026-12)

**Context.** Some things a phone cannot do: serve a public page, run while the master's phone is off,
delete all of an account's data reliably.

**Decision.** One NestJS server on Railway for exactly these. Everything the app does itself stays on
Firestore (001).

**Alternatives.** Moving all data behind the server: loses offline work for no gain to the master.

**Consequences.** An outage never locks a master out of her schedule. The server bypasses the security
rules, so its own checks are the only gate. Two codebases write the same data and must agree on its
shape.
