# External Integrations

**Analysis Date:** 2026-03-17

## APIs & External Services

**Dashboard Sync (outbound, from local sessions):**
- `https://physproof.thisness.us/api/sync` — POST sorry-db + build status + CLAUDE.md to dashboard
  - Auth: `X-Sync-Key: ${PHYSPROOF_SYNC_KEY}` header (secret from `.env`)
  - Called by: `scripts/push-dashboard.sh` at session end and after deploy
- `https://physproof.thisness.us/api/session` — POST bulk session journal markdown
  - Auth: same `X-Sync-Key` header
  - Called by: `scripts/push-dashboard.sh` (bulk-pushes all `JOURNAL/session-*.md`)
- `https://physproof.thisness.us/api/event` — POST live activity event (fire-and-forget, max-time 3s)
  - Auth: same `X-Sync-Key` header
  - Called by: `scripts/emit.sh` continuously during sessions
  - Event types: `strategy`, `attempt`, `code`, `error`, `insight`, `proved`, `stuck`, `build`, `milestone`, `session_start`, `session_end`

**Hypothesis Annotation Service (hypothes.is):**
- Service: hypothes.is web annotation API
- SDK/Client: Python `urllib.request` (no third-party package)
- Auth: `Authorization: Bearer ${HYPOTHESIS_API_TOKEN}` (from `.env`)
- Endpoint: `https://api.hypothes.is/api/search?tag=phys&limit=200`
- Usage: fetches annotations tagged `phys` at session start; retags them `phys-ingested` after ingestion
- Called by: `scripts/fetch-hypothesis.py`, invoked from `scripts/start-session.sh`
- Output: markdown injected into `.session-briefing.md`; raw JSON saved to `.hypothesis-inbox.json`

**Cloudflare API (deploy, not runtime):**
- Service: Cloudflare Workers REST API
- Auth: Global API Key fetched from 1Password via `op read "op://OpenClaw/.../Global API Key"`; sent as `X-Auth-Key` + `X-Auth-Email` headers — NOT via wrangler OAuth
- Endpoints used:
  - `PUT /accounts/{id}/workers/scripts/physproof-dash` — deploy Worker script as ES module
  - `PUT /accounts/{id}/storage/kv/namespaces/{ns}/values/{key}` — single KV write (CLAUDE.md)
  - `PUT /accounts/{id}/storage/kv/namespaces/{ns}/bulk` — bulk KV write (Lean files, blueprints)
- Called by: `scripts/deploy-dashboard.sh` (`make deploy`)
- Note: standard `wrangler deploy` does NOT have access to the thisness.us zone account; must use global key path

**Mathlib Cache Server:**
- Service: Mathlib precompiled olean cache (Mathlib4 CI artifacts)
- SDK/Client: `lake exe cache get` command
- Auth: none (public)
- Usage: downloads precompiled `.olean` files for all Mathlib modules to avoid multi-hour local compilation; required once after initial clone or `lake update`

## Data Storage

**Databases:**
- Cloudflare KV — all dashboard persistent state
  - Binding name: `PHYSPROOF`
  - Namespace ID: `3997ceb3dec04d4b87bfbaaa20262a23`
  - Keys stored: `state` (sorry-db JSON), `session:{id}` (journal markdown), `events` (recent event ring buffer), `claude-md` (CLAUDE.md text), `lean-file:{path}` (Lean source files), `blueprint:{path}` (generated HTML blueprints)
  - 25MB KV value limit; code warns at 512KB, errors at 2MB payloads
  - Client: Cloudflare Workers KV API (Workers runtime binding, no SDK)

**File Storage:**
- Local filesystem — primary during development
  - `.sorry-db` — JSON database of all sorry entries with status, difficulty, dependencies
  - `JOURNAL/session-*.md` — session journal markdown files
  - `JOURNAL/activity.log` — timestamped event log
  - `.session-briefing.md` — generated pre-session briefing
  - `.hypothesis-inbox.json` — raw Hypothesis annotation data from last session start
  - `.last-build-output` — most recent raw `lake build` output

**Caching:**
- `~/.elan/` — Lean toolchain binaries (managed by elan)
- `.lake/` — Lake build cache and downloaded packages (`.lake/packages/mathlib/`, etc.)
- `.lake/build/` — compiled Lean object files

## Authentication & Identity

**Auth Provider:**
- 1Password CLI (`op`) — credential management for deployment
  - Vault: `op://OpenClaw` (personal vault)
  - Item: `buzlgp6tlch7m26crxckb6kjcq` — contains Cloudflare Global API Key
  - Required: `op signin` before `make deploy`

**Dashboard API Auth:**
- Custom shared-secret scheme: `X-Sync-Key` header for all write endpoints (`/api/sync`, `/api/session`, `/api/event`)
- Read endpoints (`/api/state`, `/api/events`, `/api/history`, `/api/claude-md`, `/api/fun100`) are public (no auth)
- Key stored in `.env` as `PHYSPROOF_SYNC_KEY`; never committed to git

## Monitoring & Observability

**Error Tracking:**
- None (no Sentry, Datadog, etc.)

**Logs:**
- Local: `JOURNAL/activity.log` — append-only timestamped log of all `emit.sh` calls
- Local: `.sorry-scan-errors`, `.hypothesis-errors` — transient error capture during session start
- Dashboard: event ring buffer in Cloudflare KV (`events` key) — accessible via `GET /api/events`; live feed at `https://physproof.thisness.us/live`

**Build Status:**
- Determined by running `lake build` and checking for `error:` lines in output
- Pushed to dashboard as `build_status: "clean" | "broken" | "unknown"` via `/api/sync`
- Exposed publicly via `GET /api/state`

## CI/CD & Deployment

**Hosting:**
- Cloudflare Workers — dashboard (`physproof-dash` worker, account `0e9177e2217d7e43ef906314`)
- Domain: `physproof.thisness.us` (thisness.us zone)
- Note: `workers_dev = false` — not deployed to `*.workers.dev`, only to custom domain

**CI Pipeline:**
- None currently active (no `.github/workflows/` directory, no CI service configured)
- SourceHut mirror at `git@git.sr.ht:~thisness-us/PhysProof-alpha` maintained via `scripts/sync-sourcehut.sh` (`make sync-srht`)
- Forgejo is the primary git remote: `git@forgejo:mischa/PhysProof.git`

**Deploy Process (`make deploy`):**
1. Fetch Cloudflare API key from 1Password (`op read`)
2. Deploy Worker JS via Cloudflare API (`PUT` with multipart form)
3. Sync `CLAUDE.md` to KV
4. Sync all `.lean` source files to KV (bulk write, base64-encoded)
5. Generate and sync HTML blueprints to KV
6. Verify deployment by checking `<title>` of live URL
7. Run `push-dashboard.sh` to sync sorry-db and journals

**Session End Process (`make end`):**
1. `sorry-scan.sh` — rescan all `.lean` files, update `.sorry-db`
2. `next-target.py` — recompute ready targets
3. `update-sorry.py` — apply any manual status changes
4. `bridge-journals.py` — convert `.claude/sessions/` entries to `JOURNAL/` format
5. Git commit and push to Forgejo
6. `push-dashboard.sh` — POST sorry-db + sessions to dashboard API
7. `deploy-dashboard.sh` (if code changed) — redeploy Worker
8. `sync-sourcehut.sh` — replay filtered commits to SourceHut mirror

## Webhooks & Callbacks

**Incoming:**
- None (no webhooks received by the local project)

**Outgoing:**
- `POST /api/event` on `physproof.thisness.us` — emitted during sessions by `scripts/emit.sh` (fire-and-forget, 3s timeout)
- `POST /api/sync` on `physproof.thisness.us` — emitted at session end by `scripts/push-dashboard.sh`
- `POST /api/session` on `physproof.thisness.us` — emitted at session end, bulk journal push

## Environment Configuration

**Required env vars (in `.env` — git-ignored):**
- `PHYSPROOF_DASH_URL` — dashboard base URL (e.g., `https://physproof.thisness.us`)
- `PHYSPROOF_SYNC_KEY` — shared secret for dashboard write API endpoints

**Optional env vars:**
- `HYPOTHESIS_API_TOKEN` — hypothes.is personal API token; session start skips annotation fetch if absent

**Secrets location:**
- `.env` in project root (git-ignored)
- Cloudflare Global API Key: 1Password vault `OpenClaw`, not stored in repo or `.env`
- SSH keys: standard `~/.ssh/` for Forgejo and SourceHut git access

## DNS Resolution

`emit.sh` and `push-dashboard.sh` resolve `physproof.thisness.us` via `dig +short @1.1.1.1` (Cloudflare's public DNS) and pass `--resolve HOST:443:IP` to curl, bypassing any local DNS overrides that could cause stale routing.

---

*Integration audit: 2026-03-17*
