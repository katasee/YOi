# Backend

Our own server next to Firebase (Y-108), for what the phone cannot do: public pages, jobs that
run without the master's phone, deletion of all her data. Firestore with its rules stays the
backend for everything the app does itself; **the app never waits on the server** for anything
but account deletion, so an outage never locks a master out.

- **Stack**: `backend/` at the repo root, NestJS 11 on Node 24 LTS (`.nvmrc`, `engines`),
  TypeScript `strict`, npm, Jest + `supertest`. Same layering as the app: a Nest module per
  feature (`src/<feature>/`), thin controllers, dependencies through constructor injection
  behind an interface with a `Symbol` token, so tests swap in a fake (`TOKEN_VERIFIER` plays the
  part `AppRepositories.fake()` plays in the app).
- **Every route needs a Firebase ID token** unless it is marked `@Public()` (only `/health`).
  `FirebaseAuthGuard` is the global `APP_GUARD`: `Authorization: Bearer <token>`, scheme
  case-insensitive, `verifyIdToken(token, true)` (revoked tokens refused) and `email_verified`,
  the same gate as `isVerifiedOwner` in `firestore.rules`. Anything wrong is `401`, never `500`,
  including Google failing to answer. A controller reads the caller with `@CurrentUser()`
  (`uid`, `email`, `authTime`). `GET /me` is the cheapest "am I signed in to the server" probe.
- **Google auth is reached only through `TokenVerifier`** (`FirebaseTokenVerifier` on
  `firebase-admin`). `FirebaseModule` is `@Global()` and provides `FIREBASE_APP`, built once
  from `FIREBASE_SERVICE_ACCOUNT` (the whole service-account JSON on one line); without it, or
  with something that is not JSON, the server refuses to start with a message naming the
  variable. The Admin SDK bypasses `firestore.rules`: the guard is the only access check, so a
  route acts on the caller's `uid` only.
- **No secrets in git, no secrets in logs.** The key lives in `~/Secrets/` and, as one line, in
  the gitignored `backend/.env` locally and in Railway's Variables. Logs carry a `uid` or an
  error code (`Token rejected: auth/id-token-expired`), never a token, an email or client data.
- **Tests** (`cd backend`): `npm test` runs the units beside the code (`*.spec.ts`),
  `npm run test:e2e` the HTTP tests in `test/` on `createTestApp()`, which overrides
  `FIREBASE_APP` and `TOKEN_VERIFIER`, so no test calls Google. `jose` (inside `firebase-admin`)
  is ESM-only, which Jest cannot `require`: both Jest configs compile through
  `tsconfig.jest.json` (CommonJS, `allowJs`) and transform `jose`. Node 24 loads it natively, so
  the server itself needs neither.
- **Local run**: `npm run start:local` (builds, then `node --env-file=.env dist/main`, port
  3000). A real ID token for `curl` is not a plain REST sign-in: the API key is limited to the
  iOS app (send `X-Ios-Bundle-Identifier: app.yoi.kate`) and Auth has App Check enforced, so the
  request also needs `X-Firebase-AppCheck` from `exchangeDebugToken`, with a debug token made in
  the Console for that check and deleted right after it. In zsh write
  `${APP}:exchangeDebugToken`: `$APP:e…` is a history modifier and mangles the URL.
- **Hosting**: Railway, one service in region EU West, deployed from GitHub on a push that
  touches `backend/`. Its settings live in the Railway UI, not in the repo (Config as Code is
  deprecated and closed to new services): root directory `/backend`, build `npm run build`,
  start `npm start` (`node dist/main`), watch paths `/backend/**`, healthcheck `/health`,
  restart on failure (10 retries), variable `FIREBASE_SERVICE_ACCOUNT`. Railway sets `PORT`
  and the domain targets 8080; the code reads `process.env.PORT`.
- **Address**: `https://api.getyoi.app`, a Railway custom domain: `CNAME api` and
  `TXT _railway-verify.api` in the `getyoi.app` Cloudflare zone, proxy off (DNS only), so
  Railway issues the Let's Encrypt certificate. The app only ever knows this address: old app
  versions stay on phones for months, and a change of host must not break them.
