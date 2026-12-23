# Cloudflare Worker

Puts the booking page on `https://getyoi.app/book/<slug>` by forwarding to `https://api.getyoi.app`.

- It overwrites `x-client-ip` and `x-proxy-secret`, so a client cannot forge its address.
- Railway does not deploy it: `cd worker && node --test`, then `npx wrangler deploy` by hand
  (`npx wrangler login` once per machine).
- `PROXY_SECRET` is set with `npx wrangler secret put PROXY_SECRET` and must equal Railway's. Missing
  here: the Worker answers `503`. **Different: nothing breaks visibly**, but all clients share a few
  addresses in the throttler. Change both together.
