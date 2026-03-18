# Technology Stack

**Analysis Date:** 2026-03-17

## Languages

**Primary:**
- Lean 4 v4.29.0-rc6 — all formalization and proof code in `PhysProof/`

**Secondary:**
- Python 3.14.3 — session tooling, sorry scanner, dashboard data pipeline (`scripts/*.py`)
- JavaScript (ES module) — Cloudflare Worker dashboard backend (`dashboard/src/index.js`)
- Bash — session lifecycle scripts, build wrappers, deploy automation (`scripts/*.sh`)

## Runtime

**Environment:**
- Linux (x86_64, CachyOS kernel 6.19.7)
- Lean runtime managed by **elan** (Lean version manager), installed at `~/.elan/bin/`

**Package Manager:**
- Lake v5.0.0 (bundled with Lean 4.29.0-rc6) — Lean build tool and package manager
- npm (Node.js v25.7.0) — dashboard devDependencies only
- Lockfile: `lake-manifest.json` (pinned Lean packages), `dashboard/package-lock.json` (npm)

## Frameworks

**Core:**
- Lean 4 — dependently-typed proof assistant and programming language
- Mathlib v4.29.0-rc6 (rev `5c8398d`) — primary math library; the single most important dependency

**Dashboard:**
- Cloudflare Workers (runtime `2025-12-01`) — serverless edge runtime for dashboard
- Wrangler v4.72.0 (devDependency) — local dev server for dashboard (`npx wrangler dev`)

**Build/Dev:**
- `lake` — builds Lean, downloads precompiled oleans from Mathlib cache
- `make` — orchestrates all project workflows via `Makefile`
- Python stdlib only — no third-party Python packages required

## Key Dependencies

**Critical:**
- `mathlib` v4.29.0-rc6 (leanprover-community) — analysis, topology, algebra, functional calculus; the foundation for all PhysProof proofs
- `batteries` (leanprover-community, pinned to `bd58e35`) — extended Lean standard library utilities
- `aesop` (leanprover-community, pinned to `c336170`) — automated proof search tactic

**Lean Ecosystem (transitive via Mathlib):**
- `plausible` (leanprover-community) — random testing / property-based testing for Lean
- `LeanSearchClient` (leanprover-community) — Mathlib search integration
- `importGraph` (leanprover-community) — import dependency analysis
- `proofwidgets` v0.0.92 (leanprover-community) — interactive proof widgets in VS Code
- `Qq` / quote4 (leanprover-community) — typed metaprogramming quotation
- `Cli` v4.29.0-rc6 (leanprover) — command-line argument parsing

## Configuration

**Lean Build Options (`lakefile.toml`):**
- `autoImplicit = false` — no implicit variables introduced automatically
- `relaxedAutoImplicit = false` — strict mode
- `maxHeartbeats = 500000` — raised timeout for complex proofs (10× default)
- `maxSynthPendingDepth = 3` — typeclass resolution depth limit
- `pp.unicode.fun = true` — pretty-print `fun a ↦ b`
- `weak.linter.mathlibStandardSet = true` — Mathlib linting standards

**Environment (`.env` file — git-ignored, required for dashboard sync):**
- `PHYSPROOF_DASH_URL` — dashboard URL (e.g., `https://physproof.thisness.us`)
- `PHYSPROOF_SYNC_KEY` — bearer key for dashboard API write endpoints
- `HYPOTHESIS_API_TOKEN` — hypothes.is API token for annotation ingestion

**Build:**
- `lakefile.toml` — Lake project config, dependency declarations
- `lean-toolchain` — pins exact Lean version (`leanprover/lean4:v4.29.0-rc6`)
- `lake-manifest.json` — locked dependency revisions
- `dashboard/wrangler.toml` — Cloudflare Worker config; KV namespace binding

## Platform Requirements

**Development:**
- elan installed (manages Lean/Lake versions)
- `lake exe cache get` required before first build (downloads precompiled Mathlib oleans; compiling from source takes hours)
- Python 3 (stdlib only) required for session tooling
- Node.js + npm required only for dashboard local development (`npx wrangler dev`)
- 1Password CLI (`op`) required for dashboard deployment (fetches Cloudflare Global API Key)
- `dig` utility required for DNS resolution in `emit.sh` and `push-dashboard.sh`

**Production:**
- Dashboard: Cloudflare Workers (account `0e9177e2217d7e43ef906314`, zone `thisness.us`)
- Live at: `https://physproof.thisness.us/`
- KV storage: Cloudflare KV namespace `3997ceb3dec04d4b87bfbaaa20262a23` (binding: `PHYSPROOF`)
- Source hosting: Forgejo (`git@forgejo:mischa/PhysProof.git`) + SourceHut mirror (`git@git.sr.ht:~thisness-us/PhysProof-alpha`)

---

*Stack analysis: 2026-03-17*
