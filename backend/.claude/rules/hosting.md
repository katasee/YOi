---
paths:
  - "package.json"
  - "src/main.ts"
  - "src/configure-app.ts"
  - "src/booking/public/**"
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
| Variables | `FIREBASE_SERVICE_ACCOUNT` (the JSON on one line), `PROXY_SECRET` |

- Railway sets `PORT`; the domain targets 8080.
- `api.getyoi.app` is `CNAME api` + `TXT _railway-verify.api` in Cloudflare, proxy **off**, so Railway
  issues the certificate. The app knows only this address: old versions stay on phones for months.
- `PROXY_SECRET` is the same value as in the Worker (`worker/CLAUDE.md`); change both together. On
  Railway the server refuses to start without it; elsewhere it then trusts no client-address header.
