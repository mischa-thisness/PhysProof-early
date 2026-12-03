# PhysProof Dashboard

Live at **https://physproof.thisness.us/**

A Cloudflare Worker that serves the single-page dashboard (`/`, `/live`,
`/sorrys`, `/papers` and the other SPA routes), standalone pages and papers,
the WebGL Proof Atlas (`/atlas`), the Argon 3D client (`/argon`) and the
`/api/*` routes. [docs/DASHBOARD-GUIDE.md](../docs/DASHBOARD-GUIDE.md) is the
full reference; [DESIGN.md](DESIGN.md) is the design contract.

## Architecture

```
Your machine                           Cloudflare edge
───────────────                        ─────────────────────────────────
make deploy (named integrator)         Worker physproof-dash (dist/index.js)
  → scripts/deploy-dashboard.sh  ───►    Workers API upload; KV writes for
                                         Lean source, decl index, papers, Atlas
make sync / session start and end
  → scripts/push-dashboard.sh    ───►    POST /api/sync   → KV state
scripts/emit.sh (during sessions) ──►    POST /api/event  → live feed
                                         KV namespace PHYSPROOF
```

`dashboard/esbuild.config.mjs` bundles `src/` into `dist/index.js`
(gitignored). `src/index.js` routes requests; `src/api/` serves `/api/*`;
`src/lib/http.js` holds the ETag, hashing, escaping and security-header
helpers both share.

The unbuilt Rust/Leptos studio prototype was removed on 2026-10-31; its last
committed tree is listed by
`git show 2d86159fa:dashboard/.planning/physproof-studio`.

## Deploying

```bash
make deploy    # named integrator only
```

`scripts/deploy-dashboard.sh` builds, runs the pre-deploy gates, publishes the
Atlas data, uploads `dist/index.js` through the Cloudflare API and verifies the
live site. It prefers a scoped `CF_API_TOKEN`; the Global API Key is a
deprecated fallback. The guide's "Deploy Pipeline" and credential sections
give the details.

Never deploy with `wrangler deploy`: it skips every gate, and the wrangler
OAuth token targets a different Cloudflare account than the one hosting the
`thisness.us` zone.

## Cloudflare config

| Setting | Value |
|---------|-------|
| Account | `account_id` in `wrangler.toml` (thisness.us zone account); `CF_ACCOUNT_ID` overrides it for `make deploy` |
| Worker | `physproof-dash` |
| KV namespace | `PHYSPROOF` (`[[kv_namespaces]] id` in `wrangler.toml`; `CF_KV_NAMESPACE_ID` overrides it) |
| Domain | `physproof.thisness.us` (route on the zone) |

Worker secrets: `SYNC_KEYS` holds the per-writer write keys (the client side
is `PHYSPROOF_SYNC_KEY` in each writer's `.env`). It is JSON mapping a key id
to its secret and scopes:

```json
{"seat-a": {"key": "<openssl rand -hex 32>", "scopes": ["*"]},
 "sysmetrics-daemon": {"key": "<...>", "scopes": ["metrics"]},
 "reports-bot": {"key": "<...>", "scopes": ["reports", "diagrams"]}}
```

Scopes are the write routes (`sync`, `event`, `session`, `heartbeats`,
`reports`, `diagrams`, `search-index`, `annotations`, `claude-nature`,
`universe-metrics`), `metrics` (gauge events on `/api/event` only),
`telemetry:read` (private telemetry and `/api/briefing`), `*` (all of those)
and `sync:force`, which `*` does not include and which alone lets `/api/sync`
honour `force: true`. Keys under 16 characters are ignored. Every accepted
write logs `{"write": <scope>, "key_id": <id>}` (`wrangler tail`); revoke a
writer by removing its entry. The older single `SYNC_KEY` secret still works
as key id `legacy` with scope `*`; once every writer has its own key, delete
it (`wrangler secret delete SYNC_KEY`) and rotate any key that was shared.
`PUBLIC_TELEMETRY` (optional, `coarse`) controls what anonymous readers see
of the host gauges (docs/DASHBOARD-GUIDE.md, **Private telemetry**). `CF_ANALYTICS_TOKEN` is bound by the deploy
when it resolves one; `CF_ACCOUNT_TAG` and `CF_SITE_TAG` are set separately
with `wrangler secret put`. `/api/analytics` needs all three. The optional
`CF_WORKER_NAME` (default `physproof-dash`) names the Worker for the
analytics service view.

## Data

- `push-dashboard.sh` sends sorry-db, audit, intelligence, references,
  heartbeats, progress and docs to `/api/sync`, and the session journals that
  changed since this checkout last uploaded them (plus the newest) to
  `/api/session`.
- `emit.sh` sends live activity events to `/api/event`.
- `make deploy` also writes the Lean source files, the declaration index,
  papers and the Proof Atlas to KV. The Lean source is public: `/api/file`
  serves it.

Client config in `.env` (git-ignored):

```
PHYSPROOF_DASH_URL=https://physproof.thisness.us
PHYSPROOF_SYNC_KEY=<secret>
```

## Local development

```bash
cd dashboard
npm run dev    # builds dist/index.js, then runs wrangler dev --config ./wrangler.toml
```

The build's prebuild regenerates tracked files (for example
`src/html/glossary.js` and the generated glossary markdown), so review
`git status` before committing. `wrangler dev` alone serves whatever
`dist/index.js` already exists. `node ../scripts/validate-dashboard-js.js`
checks the source in about a second without a build.

## Security

- Dashboard views are public.
- Write endpoints require the `X-Sync-Key` header. All but
  `POST /api/universe-metrics` are rate-limited, per Worker isolate.
