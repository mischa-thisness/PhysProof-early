# External Integrations

**Analysis Date:** 2026-04-04

## APIs & External Services

**AI / LLM:**
- Claude (Anthropic) - Narrative generation, paper generation, research reports
  - SDK/Client: `claude` CLI invoked via `subprocess.run()` (NOT the Python SDK directly)
  - Model: `opus` (Claude Opus 4.6)
  - Auth: OAuth session token managed by `claude` CLI
  - Used in: `scripts/generate-narratives.py`, `scripts/generate-papers.py`
  - Pattern: `claude -p --model opus --output-format json --system-prompt "..." --no-session-persistence`
- Claude.ai Cookie API - Usage statistics (5-hour and 7-day rate limits)
  - Endpoint: `https://claude.ai/api/organizations/{orgId}/usage`
  - Auth: `CLAUDE_SESSION_KEY_{suffix}` + `CLAUDE_ORG_ID_{suffix}` from `.env`
  - Used in: `scripts/usage-stats.sh`
- Anthropic OAuth API - Fallback usage statistics
  - Endpoint: `https://api.anthropic.com/api/oauth/usage`
  - Auth: OAuth token from `~/.claude/.credentials.json`
  - Used in: `scripts/usage-stats.sh`

**Academic Search:**
- arXiv API - Paper search and metadata lookup
  - Endpoint: `http://export.arxiv.org/api/query`
  - Auth: None (public API, 3s rate limit)
  - Used in: `scripts/scholarly-search.py`
- Semantic Scholar API - Paper search, citation graphs, recommendations
  - Endpoint: `https://api.semanticscholar.org/graph/v1/`
  - Auth: None (public pool, 1 req/s)
  - Used in: `scripts/scholarly-search.py`
- OpenAlex API - Paper search and DOI lookup
  - Endpoint: `https://api.openalex.org/works`
  - Auth: None (polite pool via `mailto=mischa@thisness.us`)
  - Used in: `scripts/scholarly-search.py`
- Crossref API - Paper search and DOI metadata
  - Endpoint: `https://api.crossref.org/works`
  - Auth: None (polite pool via `mailto=mischa@thisness.us`)
  - Used in: `scripts/scholarly-search.py`

**Annotation:**
- Hypothesis API - Web annotation retrieval and tagging
  - Endpoint: `https://api.hypothes.is/api`
  - Auth: `HYPOTHESIS_API_TOKEN` (Bearer token from `.env`)
  - Used in: `scripts/fetch-hypothesis-docs.py`, `scripts/fetch-hypothesis.py`
  - Tags: `phys-docs` (pending), `phys-docs-ingested` (processed), `phys-ingested` (consumed)
  - Data flow: Fetch annotations -> `.hypothesis-docs-inbox.json` -> research reports -> dashboard

**Physics Data (Dashboard):**
- PDG (Particle Data Group) - Particle physics measurements
  - Endpoint: `https://pdg.lbl.gov/` (referenced, data bundled in `dashboard/src/lib/bundled-data.js`)
  - Data: Strong coupling, W/Z/Higgs masses, proton mass, top quark mass
  - Cache TTL: 30 days
- CODATA (NIST) - Physical constants
  - Data: Fine-structure constant, Planck constant, speed of light
  - Cache TTL: 90 days

## Data Storage

**Databases:**
- Cloudflare KV (namespace: `PHYSPROOF`, ID: `3997ceb3dec04d4b87bfbaaa20262a23`)
  - Connection: Worker binding `env.PHYSPROOF` in `dashboard/src/`
  - Client: Cloudflare Workers KV API (`env.PHYSPROOF.get()`, `.put()`)
  - Keys: `current-state`, `sessions`, `history`, `events`, `sysmetrics`, `context-usage`, `usage-limits`, `universe-metrics`, `session-vitals`, `mathlib-imports`, `analytics-cache-*`, `lean:*` (all Lean source files), `doc:*` (reference docs), `claude-md`
  - 25MB value limit; payloads gated at 5MB safety net
- Local JSON files (`.sorry-db`, `.audit-db`, `.contagion-db`, `.references-db`, `.narratives-db`, `.papers-db`, `.paradigm-data.json`)
  - Atomic writes via temp-file + rename pattern
  - Synced to dashboard KV via `scripts/push-dashboard.sh`

**File Storage:**
- Local filesystem only (Lean source, journals, generated HTML papers in `Papers/`)
- Papers synced to KV as `lean:PhysProof/...` keys during deploy

**Caching:**
- Cloudflare KV for dashboard state (no TTL, overwritten on each sync)
- Hash-based caching for AI-generated content (narratives, papers) - skip regeneration if source hash unchanged
- Build cache: `.build-clean-stamp` file tracks last clean build; skip rebuild if no `.lean` files changed
- Lake build cache: `.lake/` directory with compiled oleans (critical for ~30min vs ~2hr build time)

## Authentication & Identity

**Dashboard Sync Auth:**
- Custom symmetric key authentication
  - Implementation: `X-Sync-Key` HTTP header checked against `env.SYNC_KEY` secret in Worker
  - Key generated via `openssl rand -hex 32`
  - Stored in `.env` as `PHYSPROOF_SYNC_KEY`
  - HTTPS enforced (script rejects non-HTTPS URLs)

**Cloudflare Deploy Auth:**
- Cloudflare Global API Key
  - Retrieved from 1Password: `op item get buzlgp6tlch7m26crxckb6kjcq --fields label="Global API Key" --reveal`
  - Passed via temp file (not CLI args) to avoid exposure in `ps aux`
  - Email: `cloudflare+mischa@thisness.us`
  - Used in: `scripts/deploy-dashboard.sh`

**Cloudflare Analytics Auth:**
- CF Analytics Token (Worker-side)
  - Stored as Worker secret `env.CF_ANALYTICS_TOKEN`
  - Used for: Cloudflare GraphQL Analytics API (`api.cloudflare.com/client/v4/graphql`)
  - Used in: `dashboard/src/api/routes.js` (`/api/analytics` endpoint)

**Claude Auth:**
- OAuth via `claude` CLI (automatic, no manual token management)
- Cookie-based for usage stats (session keys from `.env`)

## Monitoring & Observability

**Error Tracking:**
- None (no Sentry, Datadog, etc.)
- Build errors analyzed by `scripts/lean-oracle.sh` (categorizes errors, saves to `.last-build-output`)
- Dashboard deploy has 3-layer post-deploy verification (HTML structure, JS syntax, Puppeteer)

**Logs:**
- Console output from scripts (no structured logging framework)
- Session journals in `JOURNAL/session-NNN.md` (153 sessions, manual + auto-bridged from `.claude/sessions/`)
- Dashboard live feed: real-time events pushed via `/api/event` endpoint (types: `attempt`, `error`, `insight`, `proved`, `stuck`, `code`, `strategy`, `milestone`, `build`, `context`, `session_start`, `session_end`, `pivot`, `discovery`, `translation`, `counterexample`, `dependency`, `difficulty_revision`, `axiom_alarm`, `pattern`)

**System Metrics:**
- `scripts/emit-sysmetrics.py` - CPU, memory, disk I/O, RAPL energy, Lean process stats, Claude agent count
  - Uses `psutil` library
  - Pushes to dashboard `/api/event` as `sysmetrics` type
  - Tracks: `cpu_pct`, `ram_pct`, `lean_procs`, `lean_rss_gb`, `claude_agents`, `claude_rss_gb`, `disk_read_MBps`, `disk_write_MBps`, `energy_watts`

**Integrity Monitoring:**
- 21 standalone integrity checks (`make integrity`):
  - `audit` - Scan `@audit` tags in source
  - `contagion` - Axiom contagion graph (sorry'd defs poisoning downstream)
  - `deps` - Dependency validation
  - `sig-drift` - Signature registry drift detection
  - `sorry-docs` - Sorry documentation completeness
  - `csimp` - csimp lemma scan
  - `imports` - Import hygiene
  - `axioms` - Axiom audit
  - `envcheck` - Environment validation
  - `proof-metrics` - Proof quality metrics
  - `noncomputable` - Noncomputable declaration audit
  - `struct-fields` - Structure field audit (True placeholders)
  - `tautologies` - Tautology detection
  - `instance-sorrys` - Instance sorry audit
  - `vacuous-axioms` - Vacuous axiom audit
  - `citation-lint` - Citation format linting
  - `dashboard-yaml-lint` - Dashboard YAML linting
  - `proof-chain-lint` - Proof chain validation
  - `nolint-audit` - nolint annotation audit
  - `validate-statements` - Theorem statement plausibility
  - `mathlib-gaps` - Mathlib feature gap tracking
- 3 compile-time Lean linters (`PhysProof/Linter.lean`): `vacuousDecl`, `sorryInDef`, `barePropField`

## CI/CD & Deployment

**Hosting:**
- Cloudflare Workers (dashboard)
  - Domain: `physproof.thisness.us`
  - Account: `0e9177e2217d7e43ef702b28ef906314`
  - Worker name: `physproof-dash`
- Cloudflare Pages (papers/static assets, currently unused artifact)
  - Worker name: `hys-roof` (from `wrangler.papers.jsonc`)
  - Assets directory: `Papers/`
  - NOTE: renamed from `wrangler.jsonc` → `wrangler.papers.jsonc` on 2026-04-24
    because wrangler 4.x walks up the tree and was auto-discovering it from
    `dashboard/`, shadowing `dashboard/wrangler.toml`. Invoke explicitly via
    `wrangler --config wrangler.papers.jsonc` if ever re-enabled.

**CI Pipeline:**
- No automated CI (no `.github/workflows/` directory)
- Manual deployment via `make deploy` (`scripts/deploy-dashboard.sh`)
- Deploy pipeline:
  1. Build dashboard (`npm run build` in `dashboard/`)
  2. Pre-deploy JS validation (`scripts/validate-dashboard-js.js`)
  3. Pre-deploy Worker startup test (wrangler dev + curl check)
  4. Fetch Cloudflare API key from 1Password
  5. Deploy via Cloudflare API (multipart upload)
  6. Sync KV: CLAUDE.md, reference docs, all Lean files, papers
  7. Post-deploy 3-layer verification: HTML structure, JS syntax extraction + V8 check, Puppeteer smoke test
  8. Sync sorry-db + audit data via `push-dashboard.sh`

**Mirror:**
- SourceHut (`git@git.sr.ht:~thisness-us/PhysProof-alpha`)
  - Sync via `make sync-srht` / `scripts/sync-sourcehut.sh`
  - Full repo mirror (secrets and `.claude/` are gitignored, never committed)
  - Force-push to keep mirror in sync with main

## Environment Configuration

**Required env vars (in `.env`):**
- `PHYSPROOF_DASH_URL` - Dashboard base URL (e.g., `https://physproof.thisness.us`)
- `PHYSPROOF_SYNC_KEY` - Symmetric key for dashboard API authentication

**Optional env vars (in `.env`):**
- `HYPOTHESIS_API_TOKEN` - For Hypothesis annotation fetching
- `CLAUDE_SESSION_KEY_GMAIL` / `CLAUDE_ORG_ID_GMAIL` - Claude.ai usage stats (Gmail account)
- `CLAUDE_SESSION_KEY_THISNESS` / `CLAUDE_ORG_ID_THISNESS` - Claude.ai usage stats (Thisness account)

**Secrets location:**
- `.env` file in project root (git-ignored)
- 1Password vault "OpenClaw" (Cloudflare API key, item `buzlgp6tlch7m26crxckb6kjcq`)
- Cloudflare Worker secrets (e.g., `CF_ANALYTICS_TOKEN`, `SYNC_KEY`) - set via wrangler/API

## Webhooks & Callbacks

**Incoming (Dashboard Worker API):**
- `POST /api/sync` - Full state sync (sorry-db, audit, build status, git hash, docs, references, narratives)
- `POST /api/event` - Live activity events (15-25 per session, rate-limited 30/min)
- `POST /api/session` - Bulk session journal push (chunked, 15 sessions per chunk)
- `POST /api/sysmetrics` - System metrics push
- `POST /api/universe-metrics` - Computational universe metrics push
- `POST /api/context` - Context window usage push
- `POST /api/search-index` - Semantic search index chunks
- `POST /api/session-vitals` - Session health vitals
- `GET /api/state` - Full state retrieval (supports `?include=sessions,events,sysmetrics`)
- `GET /api/session/:id` - Individual session journal retrieval
- `GET /api/data/:dataset` - Physics data (pdg, codata, hepdata, cern, ligo, neutrino)
- `GET /api/analytics` - Cloudflare analytics (proxied GraphQL)
- `GET /feed.xml` - RSS feed of session journals

**Outgoing:**
- `scripts/push-dashboard.sh` -> `POST /api/sync` (end of each session)
- `scripts/emit.sh` -> `POST /api/event` (during sessions, 20+ event types)
- `scripts/emit-sysmetrics.py` -> `POST /api/event` (continuous system monitoring)
- `scripts/emit-stats.sh` -> `POST /api/event` (context + usage limit gauges)
- `scripts/push-annotations.sh` -> dashboard KV (Hypothesis annotations)

---

*Integration audit: 2026-04-04*
