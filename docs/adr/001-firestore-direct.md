# 001. The app talks to Firestore directly

Status: accepted (2026-07)

**Context.** The app needs sign-in, sync and offline work, and one developer runs it.

**Decision.** The app reads and writes Firestore itself. Security rules are the access control.

**Alternatives.** Our own API in front of a database: full control, but offline and realtime would be
ours to build, and an outage would stop every master.

**Consequences.** Offline and live updates come free. Rules must validate what a server would, and are
part of every data change. Reads are billed per document, so queries are bounded. Moving off Firebase
would rewrite the data layer, which is why it sits behind protocols.
