# Cloudflare Worker

Puts the booking page on `https://getyoi.app/book/<slug>` by forwarding to `https://api.getyoi.app`.

- It overwrites `x-client-ip` and `x-proxy-secret`, so a client cannot forge its address.
- Railway does not deploy it. A push to `main` that changes it runs the tests and deploys through GitHub
  Actions; the "Deploy Worker" workflow also has a manual run. Check locally with
  `cd worker && node --test`.
- The workflow needs the repository secrets `CLOUDFLARE_API_TOKEN` (template "Edit Cloudflare
  Workers", limited to our account and `getyoi.app`) and `CLOUDFLARE_ACCOUNT_ID`. The repository is
  public: never print them, and never deploy from a pull request.
- `PROXY_SECRET` is set with `npx wrangler secret put PROXY_SECRET` and must equal Railway's. Missing
  here: the Worker answers `503`. **Different: nothing breaks visibly**, but all clients share a few
  addresses in the throttler. Change both together.
