# External Integrations

**Analysis Date:** 2026-04-03

## APIs & External Services

**Cloudflare (Dashboard Infrastructure):**
- Cloudflare Workers — Hosts the live dashboard at `physproof.thisness.us`
  - Worker: `physproof-dash` (account `0e9177e2217d7e43ef702b28ef906314`)
  - Entry point: `dashboard/src/index.js` (bundled to `dashboard/dist/index.js`)
  - Config: `dashboard/wrangler.toml`
  - Deploy script: `scripts/deploy-dashboard.sh`
  - Auth: Cloudflare Global API Key (retrieved at deploy time from 1Password)
- Cloudflare KV — Persistent key-value storage for all dashboard state
  - Namespace ID: `3997ceb3dec04d4b87bfbaaa20262a23`
  - Binding name: `PHYSPROOF`
  - Stores: sorry-db state, audit data, session journals, events, narratives, papers, Lean source files, blueprints, sysmetrics, universe metrics, Mathlib imports

**Anthropic (AI Content Generation):**
- Claude CLI (`claude -p`) — Used for AI-generated narratives and mathematical papers
  - Narratives: `scripts/generate-narratives.py` (calls `claude` CLI with `--model opus`)
  - Papers: `scripts/generate-papers.py` (calls `claude` CLI with `--model opus`)
  - Auth: OAuth session token (managed by `claude` CLI, not an API key)
  - No direct `api.anthropic.com` calls from Python — all through CLI subprocess
- Claude.ai Cookie API — Usage stats monitoring
  - Endpoint: `https://claude.ai/api/organizations/{orgId}/usage`
  - Script: `scripts/usage-stats.sh`
  - Auth: `CLAUDE_SESSION_KEY` (browser session cookie) + `CLAUDE_ORG_ID`
- Anthropic OAuth API — Fallback usage stats
  - Endpoint: `https://api.anthropic.com/api/oauth/usage`
  - Script: `scripts/usage-stats.sh`
  - Auth: OAuth token from `~/.claude/.credentials.json`

**Hypothesis (Annotation Service):**
- hypothes.is API — Fetches web annotations tagged `phys` for session briefings
  - Base URL: `https://api.hypothes.is/api`
  - Fetch script: `scripts/fetch-hypothesis.py`
  - Docs fetch: `scripts/fetch-hypothesis-docs.py`
  - Auth: `HYPOTHESIS_API_TOKEN` (env var)
  - Workflow: Fetch annotations tagged `phys` -> ingest into briefing -> retag as `phys-ingested`
  - Local ledger: `.hypothesis-ingested-ids` (prevents re-ingestion)
  - Local inbox: `.hypothesis-inbox.json` (raw annotation data, git-ignored)

**Academic Search APIs (Research Reports):**
- arXiv API — Paper search and lookup
  - Endpoint: `http://export.arxiv.org/api/query`
  - Script: `scripts/scholarly-search.py`
  - Auth: None (public API)
- Semantic Scholar API — Citation graphs, paper search, recommendations
  - Endpoint: `https://api.semanticscholar.org/graph/v1/`
  - Script: `scripts/scholarly-search.py`
  - Auth: None (public API, rate-limited)
- OpenAlex API — Open scholarly metadata
  - Endpoint: `https://api.openalex.org/works`
  - Script: `scripts/scholarly-search.py`
  - Auth: None (mailto: `mischa@thisness.us` for polite pool)
- Crossref API — DOI resolution and metadata
  - Endpoint: `https://api.crossref.org/works`
  - Script: `scripts/scholarly-search.py`
  - Auth: None (mailto: `mischa@thisness.us` for polite pool)

## Data Storage

**Databases:**
- Cloudflare KV — Remote key-value store for dashboard (see above)
  - Connection: HTTPS via `curl` to `${PHYSPROOF_DASH_URL}/api/sync`
  - Client: Raw HTTP requests in bash (`scripts/push-dashboard.sh`, `scripts/emit.sh`)
- Local JSON files — Flat-file databases in project root
  - `.sorry-db` — Sorry tracking (status, difficulty, blocks/blocked_by, attempts)
  - `.audit-db` — Integrity audit findings with severity
  - `.references-db` — Academic references per Lean file
  - `.signature-registry` — Type signature snapshots for drift detection
  - `.contagion-db` — Axiom contagion chains
  - `.proof-metrics-db` — Proof term complexity metrics
  - `.narratives-db` — AI-generated file narratives (git-ignored)
  - `.papers-db` — AI-generated mathematical papers (git-ignored)

**File Storage:**
- Local filesystem only
- No cloud object storage
- Dashboard fonts bundled as binary in JS (`dashboard/src/fonts/fonts.js`)
- Lean source synced to KV during `make deploy` (individual files keyed as `lean:{path}`)

**Caching:**
- Build cache: `.build-clean-stamp` timestamp marker (skip `lake build` if no changes)
- Build lock: `.lake-build.lock` (flock-based serialization)
- Usage stats: `/tmp/.physproof-usage-cache.json` (60s TTL)
- Emit cooldown: `/tmp/.physproof-stats-cooldown` (60s between stat emissions)
- Narrative/paper cache: Hash-based in `.narratives-db` / `.papers-db` (regenerate only when inputs change)
- Mathlib oleans: `.lake/packages/mathlib/.lake/` (fetched via `lake exe cache get`)

## Authentication & Identity

**Dashboard Sync Auth:**
- Custom: Shared secret key (`PHYSPROOF_SYNC_KEY`)
- Implementation: `X-Sync-Key` header checked in `dashboard/src/api/cors.js` (`checkAuth()`)
- Used by: `scripts/emit.sh`, `scripts/push-dashboard.sh`, `scripts/emit-stats.sh`

**Cloudflare Deploy Auth:**
- Cloudflare Global API Key + email
- Retrieved at deploy time: `op item get buzlgp6tlch7m26crxckb6kjcq --fields label="Global API Key" --reveal`
- Email: `cloudflare+mischa@thisness.us`
- Script: `scripts/deploy-dashboard.sh`

**Hypothesis API Auth:**
- Bearer token: `HYPOTHESIS_API_TOKEN` (from `.env`)
- Used for annotation fetch and retag operations

**SourceHut Push Auth:**
- SSH key authentication to `git@git.sr.ht:~thisness-us/PhysProof-alpha`
- Non-blocking: SSH failures are logged but never halt pipelines

## Monitoring & Observability

**Live Dashboard:**
- URL: `https://physproof.thisness.us/`
- Two views: Graph (`/`), Live feed (`/live`)
- System metrics: CPU, memory, load, disk I/O, RAPL energy (via `psutil`)
- Emitted by: `scripts/emit-sysmetrics.py` (continuous monitoring mode)
- Session vitals: context usage, usage limits, proof counts

**Error Tracking:**
- No external error tracking service (Sentry, Datadog, etc.)
- Errors logged to `JOURNAL/activity.log` (local, append-only)
- Build errors captured in `.last-build-output`
- Dashboard build errors visible via `wrangler dev` stderr

**Logs:**
- `JOURNAL/activity.log` — Timestamped event log from `emit.sh`
- `JOURNAL/session-NNN.md` — Per-session narrative journals (141 sessions)
- `.last-build-output` — Full output from most recent `lake build`
- No centralized logging service

**Integrity Monitoring:**
- 21-dimension integrity system run via `make integrity` / `make session`
- Results written to `.audit-db`, `.contagion-db`, `.signature-registry`, `.proof-metrics-db`
- Dashboard displays per-node integrity scores (proof_integrity, axiom_health)

## CI/CD & Deployment

**Hosting:**
- Cloudflare Workers (dashboard)
- No CI/CD pipeline for Lean compilation (builds run locally via Claude Code sessions)
- No GitHub Actions (`.github/` directory does not exist)

**Dashboard Deploy Pipeline (`make deploy` / `scripts/deploy-dashboard.sh`):**
1. `npm run build` (esbuild bundles `src/index.js` -> `dist/index.js`)
2. Pre-deploy smoke test (local `wrangler dev` + curl health check)
3. Fetch Cloudflare API key from 1Password (`op item get`)
4. Upload worker script via Cloudflare REST API (`PUT /workers/scripts/{name}`)
5. Sync supporting data to KV (CLAUDE.md, Lean files, blueprints, papers)
6. Post-deploy verification (`curl` production URL, check HTML markers)
7. Push sorry-db + audit data via `push-dashboard.sh`

**Data Sync Pipeline (`make end` / `scripts/push-dashboard.sh`):**
1. Build payload: sorry-db + audit-db + references + narratives + CLAUDE.md + README
2. Run automated integrity audits (struct-fields, tautologies, instance-sorrys)
3. POST payload to `${PHYSPROOF_DASH_URL}/api/sync`
4. Push session journals in 15-session chunks to `${PHYSPROOF_DASH_URL}/api/session`
5. Verify latest session is accessible on dashboard

**SourceHut Mirror (`make sync-srht` / `scripts/sync-sourcehut.sh`):**
- Filtered sync: only Lean source, journals, config, papers
- Replays commits individually preserving original authorship
- Remote: `git@git.sr.ht:~thisness-us/PhysProof-alpha`
- Non-blocking: failures logged but do not halt session close

## Environment Configuration

**Required env vars (names only, values in `.env` which is git-ignored):**
- `PHYSPROOF_DASH_URL` — Dashboard base URL (e.g., `https://physproof.thisness.us`)
- `PHYSPROOF_SYNC_KEY` — Shared secret for dashboard API auth

**Optional env vars:**
- `HYPOTHESIS_API_TOKEN` — Hypothesis annotation API token
- `CLAUDE_SESSION_KEY` — Claude.ai browser session cookie (for usage stats)
- `CLAUDE_ORG_ID` — Claude.ai organization ID (for usage stats)

**Secrets location:**
- `.env` (local, git-ignored) — Runtime API tokens and sync keys
- 1Password (OpenClaw vault) — Cloudflare Global API Key (item `buzlgp6tlch7m26crxckb6kjcq`)
- `~/.claude/.credentials.json` — Claude CLI OAuth credentials (managed by `claude` CLI)

## Webhooks & Callbacks

**Incoming (Dashboard API endpoints):**
- `POST /api/sync` — Full state sync (sorry-db, audit, references, narratives)
- `POST /api/event` — Live activity events (strategy, proved, stuck, etc.)
- `POST /api/session` — Bulk session journal upload
- `POST /api/universe-metrics` — Self-referential metrics push
- `POST /api/sysmetrics` — System metrics push
- `POST /api/vitals` — Session vitals push
- `POST /api/data/:key` — Generic KV data upsert
- All authenticated via `X-Sync-Key` header

**Outgoing:**
- No outgoing webhooks
- All external communication is pull-based (scripts query APIs, push to dashboard)

## RSS Feed

**Session Journal Feed:**
- URL: `https://physproof.thisness.us/feed.xml`
- Format: RSS 2.0 with Atom namespace
- Content: Latest session journals with goal summaries
- Generated dynamically by the Cloudflare Worker from KV-stored sessions
- Link in HTML: `<link rel="alternate" type="application/rss+xml" title="PhysProof Session Journal" href="/feed.xml">`

---

*Integration audit: 2026-04-03*
