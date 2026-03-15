# Phase 1: Infrastructure Foundation - Context

**Gathered:** 2026-03-14
**Status:** Ready for planning

<domain>
## Phase Boundary

Deploy a fully isolated v2 Cloudflare Worker at gsd.physproof.thisness.us with Durable Objects WebSocket real-time push, its own KV namespace (PHYSPROOF_GSD), its own sorry/proof scanner, its own event emission pipeline, and API token auth for writes. Zero coupling to v1 dashboard code, scripts, or infrastructure. Only shared artifact: Lean source files in `PhysProof/`.

</domain>

<decisions>
## Implementation Decisions

### Deployment approach
- Use `wrangler deploy` (not curl API) — required for Durable Object migrations
- Auth via env vars from 1Password: `CLOUDFLARE_API_KEY` + `CLOUDFLARE_EMAIL` set via `op read` before `wrangler deploy`
- Worker name: `physproof-v2`
- Code lives in `dashboard-v2/` directory (sibling to `dashboard/`, same repo)
- Deploy script auto-seeds KV with current sorry-db + dependency data on first deploy — dashboard works immediately

### Hosting & routing
- Own subdomain: `gsd.physproof.thisness.us` (completely separate from v1's `physproof.thisness.us`)
- Workers route in `wrangler.toml` — standard Cloudflare Workers route pattern
- SPA model — single HTML page with JS handling all views/tabs
- Cloudflare account: `0e9177e2217d7e43ef702b28ef906314` (thisness.us zone)

### Event schema design
- Fine-grained events — individual tactic attempts, each sorry state change, every build line
- Full event taxonomy from day one:
  - Core proof events: `sorry_start`, `tactic_attempt`, `tactic_fail`, `sorry_resolved`, `insight`
  - Session lifecycle: `session_start`, `session_end`, `session_narrative`, `build_start`, `build_complete`
  - Solver control: `queue_updated`, `target_assigned`, `priority_changed`
- Events persisted in KV for catch-up on reconnect (individual keys: `event:{timestamp}`)
- Maximal retention — keep all events, no cap (KV allows millions of keys)
- New emit script at `dashboard-v2/scripts/emit.sh` — separate from v1's emit.sh, POSTs to v2 API

### Sorry scanner design
- Local scan + push pattern — script reads `PhysProof/*.lean` locally, builds data, POSTs to v2 API
- Scanner extracts sorrys AND dependency edges (imports between files) — everything the D3 graph needs
- Scanner also extracts proved theorem bodies for the proof showcase (before/after diffs)
- Runs on demand (manual trigger via API) + automatically on session end
- Completely independent of v1's `sorry-scan.sh` and `.sorry-db`

### KV schema design
- KV namespace: `PHYSPROOF_GSD`
- Single `state` key for sorry-db data (one JSON blob — simple reads, atomic writes)
- Individual keys for events: `event:{timestamp}` (granular, supports targeted reads)
- Separate keys for other data: `solver-queue`, `sessions`, `proofs`

### API token management
- Same token value as v1 (`PHYSPROOF_SYNC_KEY`) — one secret for both dashboards
- Stored in both .env (local dev) and 1Password (source of truth)
- .env gets `PHYSPROOF_V2_URL=https://gsd.physproof.thisness.us` alongside existing vars

### WebSocket reconnection UX
- Subtle status indicator — small dot or text changes color (green→amber→red)
- No intrusive overlay or toast — just visual state change
- Auto-reconnect with exponential backoff
- On reconnect: client sends last-seen timestamp, server sends all events since then (catch-up)

### Initial landing page
- Pre-seeded with current sorry-db data from first deploy — graph visible immediately
- No "waiting for data" empty state — the dashboard always has a snapshot to show

### Claude's Discretion
- Exact Durable Object class structure and hibernation patterns
- WebSocket message format (JSON schema for events)
- Sorry scanner implementation language (Python like v1, or bash/node)
- KV key naming conventions beyond the decisions above
- Error handling and retry logic in the emit script
- wrangler.toml configuration details (compatibility date, etc.)

</decisions>

<specifics>
## Specific Ideas

- v1 deploy script at `scripts/deploy-dashboard.sh` is a useful reference for Cloudflare API patterns, 1Password integration, and Lean file syncing — but v2 should NOT reuse it (wrangler deploy replaces curl API)
- v1's `scripts/sorry-scan.sh` has a mature Python-based Lean parser (regex for declarations, sorry grouping) — v2 scanner can reference its parsing logic but must produce its own output format including dependency edges and proof bodies
- The existing `.env` file has `PHYSPROOF_DASH_URL` and `PHYSPROOF_SYNC_KEY` — v2 adds `PHYSPROOF_V2_URL` to the same file

</specifics>

<code_context>
## Existing Code Insights

### Reusable Assets
- `scripts/sorry-scan.sh`: Python-embedded Lean parser with regex for `theorem|def|lemma|instance|structure|class` declarations. Can reference parsing logic for v2 scanner.
- `scripts/deploy-dashboard.sh`: 1Password integration pattern (`op read`) and Cloudflare account/zone configuration. Reference for auth flow.
- `scripts/emit.sh`: Event emission pattern (curl POST with JSON payload). Reference for v2 emit script structure.
- `dashboard/wrangler.toml`: Existing Worker config with KV binding. Reference for v2 wrangler.toml structure.

### Established Patterns
- Cloudflare Global API Key + email auth (not API tokens) — v2 deploy passes these as env vars to wrangler
- `.env` file for local secrets (git-ignored)
- DNS resolution via Cloudflare 1.1.1.1 in scripts (`dig +short <host> @1.1.1.1`)
- X-Sync-Key header for write endpoint auth

### Integration Points
- `PhysProof/*.lean` files — the ONLY shared artifact. v2 scanner reads these directly.
- `.env` file — v2 adds its URL variable alongside v1's variables
- `Makefile` — may add v2-specific targets (e.g., `make deploy-v2`, `make sync-v2`)
- 1Password OpenClaw vault — same Cloudflare API key used for both v1 and v2

</code_context>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 01-infrastructure-foundation*
*Context gathered: 2026-03-14*
