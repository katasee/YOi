# CLAUDE.md

YOi is an iPhone calendar for any master who books clients. Each master has an independent cabinet
with her clients, free windows, bookings and plans; clients never use the app, but can book on a public
web page. SwiftUI + Firebase, plus a small server of ours. It is live on the App Store.

## Read the rules of the part you touch

They load by themselves once a file they cover is opened. **When planning, reviewing, or editing
through the shell, open them yourself first.** Do not read the ones the task does not need.

| Working on | Read |
|---|---|
| Any Swift | `YOi/CLAUDE.md` |
| A screen: layout, colour, gestures, popups | `YOi/.claude/rules/ui.md` |
| Models, Firestore, dates, money | `YOi/.claude/rules/data.md` |
| Text in the app | `YOi/.claude/rules/copy.md` |
| App tests | `YOi/.claude/rules/testing.md` |
| Sign-in, App Check, Firebase setup | `YOi/.claude/rules/firebase.md` |
| `firestore.rules` | `.claude/rules/firestore-rules.md` |
| The server | `backend/CLAUDE.md` |
| Server tests, calling the API by hand | `backend/.claude/rules/testing.md` |
| Railway, domains, variables | `backend/.claude/rules/hosting.md` |
| The public booking page | `backend/web/CLAUDE.md` |
| The Cloudflare Worker | `worker/CLAUDE.md` |

Other documents, opened only when needed:
- `docs/plan.md`: what is in progress and next. Read it when choosing or finishing work.
- `docs/plan-archive.md`: history. Search it, never read it whole.
- `docs/adr/`: why the system is built this way. Read before changing one of those decisions.
- `docs/superpowers/specs/2026-07-15-yoi-mvp-design.md`: the product spec; update it when scope changes.

## Workflow

Every feature goes through this without being asked:

1. `superpowers:brainstorming`, unless a spec already settles the design.
2. `superpowers:writing-plans`, into `docs/superpowers/plans/`.
3. `swiftui-pro` reviews the Swift in the plan; fold the accepted fixes in first.
4. **Claude writes the code, the user reads.** Task by task: implement, check, explain the one or two
   decisions worth remembering, commit, go on. No questions after a task. New or changed logic
   ships with its tests in the same PR. In the app, a task is checked by a build only; the tests are
   written with the code but not run yet.
5. Before the PR description, a **fresh subagent** reviews the **branch diff** against `main`: the author
   does not see his own mistakes. Check each finding against the code, then fix the real ones. It looks at:
   - Bugs first. SwiftUI: `swiftui-pro`. Async code, streams, actors: `swift-concurrency-pro`.
     `backend/`: `/code-review`.
   - SOLID and clean code: one responsibility per type, dependencies through protocols, small
     functions, honest names, no dead code, and the rules of the parts touched.
   - KISS, YAGNI, DRY: the simplest thing that works, nothing for a need that may come, no duplicated
     logic. When DRY and YAGNI disagree, a small repeat beats a shared helper made in advance.
   - **The rules themselves**: reread those of the parts the diff touches; fix or delete what the
     change made untrue.
6. **App tests run last, once**: after the review, its fixes and, for UI work, the user's approval of
   the design. Every earlier run is thrown away by the next change. This overrides the skills that
   ask for a test run per task. How: `YOi/.claude/rules/testing.md`.

Specs and plans of a feature are throwaway: delete them once it is merged. Update documents once, when
the feature is settled, not on every turn.

## Git

- One commit per finished task, `Y-NN <imperative summary>`, no co-author line, never `--amend`.
- The user creates branches and merges. `git push`, a merge or a cherry-pick into `main` only when
  asked.
- At the end of a PR give a short description in English, screen names translated, as a Markdown block:
  title, what the user gets, key changes, how it was verified, and a line **`Rules:`** with the rules
  files updated or "nothing to update". No attribution line.

## Writing documentation

- In English, whatever language the chat is in. Ukrainian only as quoted UI strings.
- **Add a rule only if the code cannot show it**: why, a trap, an agreement, a setting outside the repo.
  Never describe how a feature works. If removing a line would not lead anyone to break something,
  remove it.
- One rule, one place, the shortest form that keeps the reason. No PR history: that is the archive.
- An ADR is for a high-level decision about how the system is built, not for a rule or a feature.
- `.claude/hooks/check-docs.sh` runs before each of Claude's commits and refuses a rule that names a
  missing file, a rules file over 200 lines, or one absent from the table above.
