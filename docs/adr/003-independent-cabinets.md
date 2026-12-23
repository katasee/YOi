# 003. Every account is an independent cabinet

Status: accepted (2026-10), replaces the original two-role app (one master and her clients)

**Context.** The first version was a booking app with a cabinet for the master and one for clients.
Clients write to her in Instagram instead.

**Decision.** Every account is a master with her own data, invisible to everyone else. Clients never
have an account. There are no roles.

**Alternatives.** Keeping the client cabinet, which was removed.

**Consequences.** Access control is one question: is it her data? Any master can start alone. Shared
calendars or staff would need a new data model.
