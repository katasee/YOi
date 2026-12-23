# 004. Clients book on a plain web page

Status: accepted (2026-12)

**Context.** A client opens the master's link, often inside Instagram's browser. She has no account
(003).

**Decision.** One public web page without a framework or a build step, served by our server (002) and
shown on the main domain through a Cloudflare Worker.

**Alternatives.** A framework site with its own hosting: more to build and deploy for one screen.

**Consequences.** It deploys with the server. State and drawing are written by hand; if the page grows
into a site, revisit this.
