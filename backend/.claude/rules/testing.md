---
paths:
  - "test/**"
  - "src/**/*.spec.ts"
  - "web/spec/**"
  - "tsconfig.jest.json"
---
# Backend tests

- Units sit beside the code (`*.spec.ts`), HTTP tests in `backend/test/` on `createTestApp()`, which
  replaces everything that calls Google and fixes the clock at `TEST_NOW`. No test uses the network.
- New tests are seen red first, all of a task's at once.
- `jose` (inside `firebase-admin`) is ESM-only and Jest cannot `require` it, so Jest compiles through
  `tsconfig.jest.json`. Node loads it natively; the server needs neither.

**A real ID token for `curl`** is not a plain REST sign-in. The API key is limited to the iOS app
(send `X-Ios-Bundle-Identifier: app.yoi.kate`) and Auth enforces App Check (send
`X-Firebase-AppCheck` from `exchangeDebugToken`, with a debug token made in the Console for this and
deleted right after). In zsh write `${APP}:exchangeDebugToken`: `$APP:e…` is a history modifier.
`GET /me` is the cheapest "am I signed in" probe.
