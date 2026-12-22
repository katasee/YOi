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
  the same gate as `isVerifiedOwner` in `firestore.rules`. A refused token is `401`; Google
  failing to answer is `503` (Y-109), so the app never tells a master to sign in again over an
  outage. `FirebaseTokenVerifier` decides which with `isVerifierOutage` and throws our
  `VerifierUnavailableError`; the guard knows only that class. The code alone is not enough:
  a failed public-key fetch arrives as `auth/argument-error`, the same code as a garbage token,
  told apart only by its message (`Error fetching public keys for Google certs:`, `Error
  fetching Json Web Keys:`, `Error while making request:`). So `401` is an allowlist of known
  refusals (`id-token-expired`, `id-token-revoked`, `user-disabled`, `user-not-found`, the other
  `argument-error`s) and anything unknown is `503`. Re-check the list when `firebase-admin` has
  a major update. A controller reads the caller with `@CurrentUser()` (`uid`, `email`,
  `authTime`). `GET /me` is the cheapest "am I signed in to the server" probe.
- **`DELETE /account`** (Y-109, `src/account/`) runs `recursiveDelete` on `users/{uid}` through
  `AccountStore` (`ACCOUNT_STORE`), `204`, and again `204` on an empty account. It also carries
  `RecentSignInGuard`: `auth_time` at most `RECENT_SIGN_IN_SECONDS` (300) old, else `401`, so a
  token stolen hours earlier cannot wipe an account; the app re-authenticates right before.
  It does not delete the Auth user: the app still does that after a `204`. Before the data goes
  it calls `BookingStore.releasePage` (Y-111), which frees `bookingPages/{slug}` if it still
  points at this uid, so a deleted master's link can be claimed again.
- **Online booking** (Y-110, `src/booking/`): `page/` holds what the master saves, `public/`
  what a client's page reads; the handle, phone and slug rules and the store are shared at the
  module root. `BookingStore` (`BOOKING_STORE`) is the only code that reads Firestore there.
  - `PUT /booking-page` validates the whole body in `parseBookingPage` (`400 {code: 'invalid',
    field}`) and writes `users/{uid}/settings/bookingPage` whole (no merge, so a removed social
    disappears) together with the public index `bookingPages/{slug}` → `{uid}` in one
    transaction, freeing the old slug. Both documents are written only by the server.
  - `GET /book/:slug/data` is `@Public()` and returns only what the page shows: the profile,
    offered services (`isActive !== false`, the app's `sortedByOrder`) and free windows at least
    `LEAD_MINUTES` (120) ahead, both "today" and the lead in the page's saved `timeZone`. A
    closed page or one with no offered service returns the profile only; a slug that is not the
    page's current one is `404`, so a leftover index entry never serves a page.
  - Free windows cannot be queried: a free slot has no `clientId`/`note` field, and Firestore
    matches no missing field (`== null` matches only an explicit `null`). Slots are read from
    today and filtered in code.
  - `POST /book/:slug/bookings` (Y-111, `@Public()`): `parseBookingRequest` (field checks
    shared with the page in `booking/input.ts`; ids also refuse `.`, `..` and `__x__`, which
    Firestore reserves), then `BookingStore.book`, one transaction: read the slot, the service
    and the client (`instagram`/`telegram` = normalized handle, or `phone` = canonical), call the
    `check` it is given (`checkBooking`: the window rule of `GET /data`, the service still
    offered), reuse or create the client in the shape `hasValidClientFormat()` checks, and book
    the slot like the app's `bookingFields` plus `bookedOnline: true`. The store takes the rule
    as a function so the fake runs the same one. A conflicting write makes Firestore retry the
    transaction, and the retry refuses `taken`. `201` summary with `startsAt` (the
    start in UTC, `zonedInstant`, for the page's one-hour `.ics`), `400 invalid`, `404`,
    `409 {code: 'closed' | 'taken' | 'service-gone'}`. No daily cap (user).
  - **Throttling** (`@nestjs/throttler`, in-memory, one Railway instance) guards only
    `PublicBookingController`: 60 requests/min per address, `BOOKING_LIMIT` 30 posts per 10 min.
    The address is `clientIp`: `x-client-ip` only when `x-proxy-secret` equals `PROXY_SECRET`
    (`timingSafeEqual`; the Cloudflare Worker sends both, Y-116), else Express `req.ip`, which
    `configureApp` reads through `trust proxy` 1 (Railway's edge). On Railway
    (`RAILWAY_ENVIRONMENT_NAME` is set) `proxySecret` refuses to start with no secret; elsewhere
    the server then trusts no header a client could forge.
  - Time comes from `CLOCK`; tests override it with `TEST_NOW` in `createTestApp()`, beside
    `BOOKING_STORE`. `GET /data` sends `today` in the page's zone, so the page never reads the
    browser clock.
  - **The public page** (Y-112, Y-113): `GET /book/:slug` renders `web/page.html` (`PAGE_TEMPLATE`, read
    once at start) with the master's name and specialty as escaped Open Graph tags, through
    `pageMeta` and `renderPage`; an unknown slug is a `404` page titled "YOi", a failed lookup a
    `200` page without her, never JSON. Everything else on the page comes from `/data` in the
    browser. `configureApp` (shared by `main.ts` and `createTestApp()`) serves `web/assets/` under
    `/book/_/` (no index, no redirect: a slug cannot start with `_`); the files bypass the guard
    and the throttler. `WEB_ROOT` resolves from `__dirname`, so `src/` and `dist/` find the same
    folder; `tsconfig.build.json` compiles only `src`.
  - Those files are served under `/book/_/<version>/` (Y-114), cached `immutable` for a year:
    `asset-version.ts` hashes `web/assets/` at start, so any change gives new URLs and the local
    server needs a restart to show it. Another version still gets the file, but `no-store`: during
    a deploy the old instance must not fill the new version's URL with an old file.
  - What an answer to a booking changes is `settled` in `session.js`, pure and tested; `main.js`
    only holds the state and draws, `api.js` does the requests. Typing never calls `render()`
    (it replaces the fields and loses the focus), only `redrawProgress()`.
    No `container-type` on this page: Safari lays the container out empty first, so a redraw makes
    the page short for a moment and the scroll position is lost.
    Check page changes in WebKit too, not only in Chrome.
    `body` turns scroll anchoring off (`overflow-anchor: none`): Safari 27 anchors to the replaced
    content and threw the page to the bottom on every date. A `WKWebView` script on an older macOS
    and the iOS 26 simulator have no anchoring and miss it, so check in Safari 27 itself.
    Picking a service or a time moves to the next step in one View Transition (`moveTo`): the
    redraw and the instant scroll happen together inside it, and the browser moves every card
    (`view-transition-name`) from its old place to the new one. Never animate the cards' heights
    and the scroll separately: on iOS they fall out of step and the page jumps. Without support
    or with reduced motion the change is instant. Everything that
    stays on its step (a date, a month, the contact way, "Change") is a plain `render()`: iOS does
    not paint under the status bar during a transition, so there the card above would blink.
    Step 2 keeps one height until a time is picked: `timesPanel` stacks every date's times,
    hidden, in one grid cell and `.days` reserves the longest month's weeks. Without it a date
    with fewer times shortens the page and the screen jumps.
  - The page's JS is plain ES modules, no build step; master data reaches the DOM only through
    `textContent`. Pure logic (`calendar`, `times`, `format`, `strings`, `links`, `summary`, `form`,
    `ics`, `outcome`, `session`) is
    unit-tested from `web/spec/` (outside `assets/`, so specs are never served), dates formatted
    in UTC from the stored strings; `npm run lint` also runs `tsc -p web/tsconfig.json`
    (`checkJs`).
- **The Worker** (`worker/`, Y-116) puts the booking page on `https://getyoi.app/book/<slug>`:
  the Cloudflare route `getyoi.app/book/*` forwards path, query, method and body to
  `https://api.getyoi.app` and sets `x-client-ip` (from `cf-connecting-ip`) and `x-proxy-secret`,
  overwriting whatever the client sent. No `workers.dev` address. Railway does not deploy it:
  `cd worker && node --test`, then `npx wrangler deploy` by hand after a change there (`npx wrangler login` once per
  machine). `PROXY_SECRET` is the same value in Railway's Variables and in
  `npx wrangler secret put PROXY_SECRET`; without it the Worker answers `503`, and when the two
  differ nothing breaks visibly, but every client shares the Worker's few addresses in the
  throttler. Change both together.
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
  `FIREBASE_APP`, `TOKEN_VERIFIER`, `ACCOUNT_STORE`, `BOOKING_STORE` and `CLOCK`, so no test calls Google. `jose` (inside `firebase-admin`)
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
  restart on failure (10 retries), variables `FIREBASE_SERVICE_ACCOUNT` and, from Y-116,
  `PROXY_SECRET`. Railway sets `PORT`
  and the domain targets 8080; the code reads `process.env.PORT`.
- **Address**: `https://api.getyoi.app`, a Railway custom domain: `CNAME api` and
  `TXT _railway-verify.api` in the `getyoi.app` Cloudflare zone, proxy off (DNS only), so
  Railway issues the Let's Encrypt certificate. The app only ever knows this address: old app
  versions stay on phones for months, and a change of host must not break them.
