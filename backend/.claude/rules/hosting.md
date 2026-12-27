---
paths:
  - "package.json"
  - "src/main.ts"
  - "src/configure-app.ts"
  - "src/booking/public/**"
  - "src/push/**"
---
# Hosting

**Railway**, one service in EU West, deployed from GitHub. Its settings are in the Railway UI, not in
the repo (Config as Code is closed to new services):

| Setting | Value |
|---|---|
| Root directory | `/backend` |
| Build / start | `npm run build` / `npm start` |
| Watch paths | `/backend/**` |
| Healthcheck | `/health` |
| Restart | on failure, 10 retries |
| Variables | `FIREBASE_SERVICE_ACCOUNT` (the JSON on one line), `PROXY_SECRET`, `APNS_KEY` (the `.p8` text), `APNS_KEY_ID` |

- Railway sets `PORT`; the domain targets 8080.
- `api.getyoi.app` is `CNAME api` + `TXT _railway-verify.api` in Cloudflare, proxy **off**, so Railway
  issues the certificate. The app knows only this address: old versions stay on phones for months.
- `PROXY_SECRET` is the same value as in the Worker (`worker/CLAUDE.md`); change both together. On
  Railway the server refuses to start without it; elsewhere it then trusts no client-address header.
- The APNs key is not the Sign in with Apple key, and must allow both Sandbox and Production: a build
  from Xcode uses the first. Without both variables pushes are off, with one
  warning at the start; with only one the server does not start, so deploy them together.
