# PhysProof Dashboard

Live at **https://physproof.thisness.us/**

## Architecture

```
Your machine                          Cloudflare Edge
───────────────                       ─────────────────────────
Claude Code session                   Worker (physproof-dash)
  → make end                            ├─ GET  /         → dependency graph
  → push-dashboard.sh                   ├─ GET  /table    → sorry database
    → curl POST ────────────────────►   ├─ GET  /live     → activity feed
  → emit.sh (during session)            ├─ POST /api/sync → receive state
    → curl POST ────────────────────►   ├─ POST /api/event→ receive events
                                        └─ KV store       → persist data
```

## Deploying

```bash
make deploy    # uses Cloudflare API via 1Password
```

This runs `scripts/deploy-dashboard.sh` which:
1. Reads the Global API Key from 1Password
2. Uploads `dashboard/src/index.js` as an ES module to the zone account
3. Binds the PHYSPROOF KV namespace
4. Verifies the deployment

**Do NOT use `npx wrangler deploy`** — the wrangler OAuth token targets a different
Cloudflare account than the one hosting the `thisness.us` zone.

## Cloudflare Config

| Setting | Value |
|---------|-------|
| Account | `0e9177e2217d7e43ef702b28ef906314` (thisness.us zone account) |
| Worker | `physproof-dash` |
| KV namespace | `PHYSPROOF` (`3997ceb3dec04d4b87bfbaaa20262a23`) |
| Domain | `physproof.thisness.us` (CNAME → workers.dev, route on zone) |
| Secret | `SYNC_KEY` (set via API, value in `.env`) |

## Data Sync

State is pushed automatically:
- **`make end`** → `push-dashboard.sh` → POST `/api/sync` (sorry-db, build status, lessons)
- **`emit.sh`** → POST `/api/event` (live activity events during sessions)

Config in `.env` (git-ignored):
```
PHYSPROOF_DASH_URL=https://physproof.thisness.us
PHYSPROOF_SYNC_KEY=<secret>
```

## Local Development

```bash
cd dashboard
npx wrangler dev    # local dev server (uses wrangler.toml, works despite account mismatch)
```

## Security

- Dashboard views are public (anyone with the URL can view)
- Sync/event endpoints require `X-Sync-Key` header
- No source code is transmitted — only sorry metadata, stats, and activity events
