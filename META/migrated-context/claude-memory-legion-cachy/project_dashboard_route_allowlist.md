---
name: project_dashboard_route_allowlist
description: Dashboard worker — new top-level (non-/api/) routes must be added to the index.js dispatch allowlist or they 404 even with a routes.js handler
metadata: 
  node_type: memory
  type: project
  originSessionId: 583b1f0d-3d43-4743-826d-ab696bf73c77
---

**s576** — The dashboard Cloudflare worker gates which paths reach the
`routes.js` handler. `dashboard/src/index.js` (~line 63) has:
`if (path.startsWith('/api/') || path === '/feed.xml' || path === '/atom.xml' || path === '/heartbeats.xml') return handleApiRequest(...)`.

**Adding a new top-level route (e.g. an RSS/atom feed, anything not under
`/api/`) requires TWO edits:** (1) the handler block in `routes.js`, AND
(2) an entry in that `index.js` allowlist. Without (2) the request falls
through to the catch-all `return new Response("Not found", {status:404})`
at the bottom of `index.js` — so the route 404s with plain-text "Not found"
even though the `routes.js` handler exists and the built bundle contains it.

**How this bites:** adding `/heartbeats.xml` (RSS feed peer to `/feed.xml`,
mirroring the journal frame's RSS link) 404'd twice in smoke tests before I
found the gate — `/feed.xml` worked only because it was already allowlisted.
Symptom of the trap: handler present in `dist/index.js` (grep finds it, e.g.
minified as `if(n==="/heartbeats.xml")`), `/feed.xml` returns 200, but the
new route 404s.

Also advertise new feeds in the `<head>` `rel="alternate"` autodiscovery
(`shell.js` ~line 28) and the plain-text route listing (`index.js` ~line 529)
for parity. See [[feedback_deploy_vs_push]] — code changes need `make deploy`.

## Former index line (preserved verbatim at the s646 trim)

- [project_dashboard_route_allowlist.md](project_dashboard_route_allowlist.md) — **s576** — New top-level (non-/api/) dashboard routes (RSS/atom feeds) need BOTH a routes.js handler AND an entry in the index.js dispatch allowlist (~L63), else they 404 despite the handler existing. Added /heartbeats.xml.
