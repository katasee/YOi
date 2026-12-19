# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

Build (must succeed before considering any change done):

```bash
cd YOi && xcodebuild -scheme YOi -destination 'generic/platform=iOS Simulator' build
```

When Xcode is open on the project, add `-derivedDataPath <a scratch folder>` to that command:
sharing Xcode's DerivedData makes both builds fail ("database is locked", then Xcode's "invalid
reuse after initialization failure" until Clean Build Folder).

Tests (units on Swift Testing in `YOiTests`, hosted by the app; UI flows on XCUITest in
`YOiUITests`; must pass before a change that touches tested code is done):

```bash
cd YOi && xcodebuild test -scheme YOi -destination 'platform=iOS Simulator,name=iPhone 16 Pro'
```

Use any installed iPhone simulator name. The scheme runs two targets: `YOiTests` (units, seconds)
and `YOiUITests` (XCUITest on fake repositories, ~30 s per flow); `-only-testing:YOiTests` runs
the units alone. During a task, run only the suites it touches
(`-only-testing:YOiTests/<Suite>` or `-only-testing:YOiUITests/<Flow>UITests`, repeatable); run the full suite once, at the end of the PR,
before the code review. For repeated runs within a task, build once with `build-for-testing` and
rerun with `test-without-building` (same flags), so a red/green check does not rebuild. Prefix `TEST_RUNNER_TZ=<zone>` to run in
another time zone — it reaches the host app, and UI tests forward it to the app they launch (`launchedOnFakes()`). There is no linter or formatter configured yet.

Backend (`backend/`, NestJS on Node 24; see `backend.md`):

```bash
cd backend && npm run lint && npm run build && npm test && npm run test:e2e   # after every backend task
cd backend && npm run start:local            # local server on :3000, key from the gitignored .env
```

The check after every task that touches `backend/` (user, Y-109) is all four, the backend's
`xcodebuild build` + tests: `lint` (ESLint with typed rules: a floating promise, a missing
`await`, compiles in TypeScript and loses its error; `--fix` rewrites formatting, so run it before
the commit), `build` (type-checks every file, while tests check only the ones they import), units,
then HTTP tests (no network).

Deploy is a push to `main` that touches `backend/`; Railway builds it and serves
`https://api.getyoi.app`.

## Project

YOi is an iOS calendar for any master who books clients (it started as one for nail masters and
was widened on 2026-10-28, when Manik was rebranded to YOi): each master signs up and gets an independent cabinet
(her data under `users/{uid}/`) with her client base, free windows, bookings and personal plans;
clients never use the app (they write to her in Instagram and she books them). SwiftUI + Firebase
(Auth + Firestore). It was a two-cabinet booking app (one master / clients) until the 2026-10-09
pivot; the code moved over PRs M-30…M-38 (`docs/plan.md`, item 9) — M-30 removed the client
cabinet, M-33.1 made the Schedule a day list of `slots`, and M-38 moved Статистика onto `slots` and
deleted the old `blocks` model. Full product spec —
data model, screen flows, out-of-scope list — lives in
`docs/superpowers/specs/2026-07-15-yoi-mvp-design.md`; keep it in sync with any product decision
that changes scope, not just this file.

**Current implementation status and the ordered next-steps checklist live in `docs/plan.md`.**
Check it at the start of a session to see what's done and what's next, and update it (check off /
add / reorder steps) whenever that changes — it's what lets work resume consistently from any
machine or terminal, not just this conversation.

**Don't edit `docs/plan.md` or a feature's `docs/superpowers/specs/`/`docs/superpowers/plans/`
files after every small back-and-forth while a feature is still being worked on** (e.g. a follow-up
tweak, a rename, a "why do we need this file" question mid-implementation). Batch those doc
sync-ups to once, at the end, when the feature itself is actually settled — editing docs on every
turn multiplies unrelated diff churn and burns time out of proportion to keeping the doc
turn-by-turn current.

**All project documentation is written in English** — `docs/plan.md`, spec and plan files, commit
messages, code comments if any are ever added. This holds regardless of the language the working
session is being held in, which is what caused the drift it replaces: `docs/plan.md`'s "Done"
entries are English through PR10 and Ukrainian from PR11 on, because each was written in whatever
language that day's conversation used, while the structural sections stayed English throughout.
Ukrainian survives only where it is *data* rather than prose — quoted UI strings ("Мої послуги",
"+ Додати вільний час"), which must stay verbatim so they can be grepped against the String
Catalog. Pre-PR11 entries were **not** retro-translated: that would be a thousand-line diff over
history that is read rarely and changed never, and it would blur the record of decisions the file
exists to preserve. So expect to read Ukrainian in older entries; just don't write any new.

**A feature's `docs/superpowers/plans/` and `docs/superpowers/specs/` files are throwaway working
artifacts — delete them once that feature is finished (implemented and merged).** They exist to
plan and design a feature before the code does; after the code lands, the code is the source of
truth and these files are just stale duplication. Two files are the exception and must stay:
`docs/superpowers/specs/2026-07-15-yoi-mvp-design.md` (the product-wide MVP spec, referenced
above) and `docs/plan.md` (the living status checklist, which is not a superpowers artifact).

## Feature workflow

Every new feature (or PR from `docs/plan.md`) goes through the same pipeline without the user
having to ask for it:

1. `superpowers:brainstorming` — agree on the design, unless the feature's spec already settles it.
2. `superpowers:writing-plans` — write the plan to `docs/superpowers/plans/`.
3. `swiftui-pro` — review the Swift code in the plan, and fold the accepted fixes into the plan
   before any implementation starts. A plan with no Swift code (backend only) skips this step.
4. Implementation — **Claude writes the code, the user reads** (user decision, M-33.1, replacing
   M-32.5's "the user writes, Claude coaches": writing every gap with dosed hints was slow and
   still did not stick). Claude implements the plan task by task and runs its check (a throwaway
   `swiftc` script in the scratchpad, or the build). After each task Claude explains the one or two
   decisions in it worth remembering — briefly, not a lesson — commits the task itself and goes on
   to the next one (user, Y-107; see "Git"). No questions after a task (user, Y-86: removed for
   good).
   **New or changed logic ships with its tests in the same PR** (user, Y-93): a view model, a pure
   type, a calculation — each gets a `YOiTests` suite (or new cases in its existing one), written
   in the task that adds the logic and shown red first (`code-style.md`). SwiftUI views
   themselves are not unit-tested; they are checked on the simulator. A UI PR tests the logic it
   adds (selection, counts); its logic PR tests the writes through the fakes, conflicts and
   notices.
5. Code review — after the last task and before the PR description, review the **branch diff**
   against `main`, not the whole codebase:
   1. The same skills as step 3, run again because the code drifts from the plan during
      implementation: `swiftui-pro` when the diff has SwiftUI views or view models,
      `swift-concurrency-pro` when it has async code, streams, tasks, actors or a timer, both when
      it touches both.
      **The `backend/` part of the diff gets `/code-review` on a fresh agent instead** (user,
      Y-109): the Swift skills do not apply to TypeScript, and a reviewer without this
      conversation's context does not share the implementer's assumptions. Claude starts a
      subagent that runs `/code-review` over the branch diff of `backend/` against `main`, then
      checks each finding against the code before fixing it. A PR that touches both gets both.
   2. A SOLID and clean-code pass: one responsibility per type; dependencies through protocols,
      not concrete repositories; no type that has to change for a reason that is not its own;
      small functions at one level of abstraction; names that say what the code does; no
      duplication and no dead code; every rule in `.claude/conventions/` (`architecture.md`,
      `code-style.md`, and `backend.md` for `backend/`) followed.

   Fix everything the review finds, then write the PR description.

## Git

**Claude commits each finished task itself** (user, Y-107): one commit per task, in order,
`Y-NN <imperative summary>`, no co-author line, then straight on to the next task. Never
`git commit --amend`. The user creates branches and merges them; Claude runs `git push`, a merge or
a cherry-pick into `main` only when the user asks for it. Read-only git (`status`, `diff`, `log`)
is always fine.

**At the end of every PR, give the user a short PR description, entirely in English** — including
screen and button names ("Reschedule", "Send schedule", "Schedule"), which are translated here
rather than quoted in Ukrainian as in `docs/plan.md`: the description is read on GitHub, not
grepped against the String Catalog. A Markdown block ready to paste: a one-line title, what the
user gets, the key changes as bullets, how it was verified. No attribution line.

## Conventions

Detailed conventions live in topic files — all still load at launch:

- @.claude/conventions/architecture.md — MVVM + Repository, DI, `@Observable`, feature-folder layout
- @.claude/conventions/data-layer.md — `Slot` model, `DateFormat`, Firestore encoding, realtime, security rules
- @.claude/conventions/code-style.md — argument formatting, localization, fonts
- @.claude/conventions/firebase.md — Firebase SDK package, `GoogleService-Info.plist`
- @.claude/conventions/backend.md — NestJS server, auth guard, secrets, Railway, `api.getyoi.app`
