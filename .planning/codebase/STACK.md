# Technology Stack

**Analysis Date:** 2026-04-04

## Languages

**Primary:**
- Lean 4 (v4.29.0-rc6) - All theorem proving, mathematical formalization (142 `.lean` files in `PhysProof/`)
- JavaScript (ES2022) - Dashboard Cloudflare Worker (`dashboard/src/`), 12,643-line SPA shell
- Python 3.14 - 40+ tooling/automation scripts (`scripts/`)
- Bash - Session lifecycle, build wrappers, CI glue (`scripts/*.sh`)

**Secondary:**
- HTML/CSS (inline in JS) - Dashboard UI rendered server-side as string templates in `dashboard/src/html/shell.js`
- SVG - Session visualization art (`scripts/generate-session-svg.py`), mascot, claim icons

## Runtime

**Environment:**
- Lean 4 v4.29.0-rc6 (from `lean-toolchain`)
- Lake v5.0.0 (Lean build system, bundled with Lean toolchain)
- Node.js v25.8.1 (dashboard build + smoke tests)
- Python 3.14.3 (tooling scripts, no virtualenv — system Python)

**Package Manager:**
- Lake (Lean package manager) - `lakefile.toml`, `lake-manifest.json`
- npm (dashboard only) - `dashboard/package.json`, `dashboard/package-lock.json`
- npm (tests only) - `tests/package.json`, `tests/package-lock.json`
- No Python package manager (stdlib + 3 pip packages: `psutil`, `pyyaml`, `anthropic`)

## Frameworks

**Core:**
- Mathlib4 v4.29.0-rc6 - Primary Lean math library (~300K theorems). THE dependency. Pinned to Lean toolchain version.
- Lean-QuantumInfo (local path dep `../Lean-QuantumInfo`) - Quantum information theory library

**Testing:**
- Puppeteer v23+ - Dashboard headless browser smoke tests (`tests/dashboard-smoke.js`)
- Lean `#check` / `example` / `assert_no_sorry` - Inline proof verification (no separate test framework)

**Build/Dev:**
- esbuild v0.25.12 - Dashboard JS bundling (`dashboard/esbuild.config.mjs`)
- Wrangler v4.80 - Cloudflare Workers local dev + deploy (`dashboard/wrangler.toml`)
- GNU Make - Top-level task runner (`Makefile`, 60+ targets)

## Key Dependencies

**Critical (Lean/Lake):**
- `mathlib` (v4.29.0-rc6) - Foundation for all mathematical formalization. Pinned to toolchain.
- `quantumInfo` (local path) - Quantum info theory. Must be co-located at `../Lean-QuantumInfo`.
- `plausible` (inherited from mathlib) - Property-based testing for Lean
- `aesop` (inherited) - Automated proof search tactic
- `Qq` (inherited) - Lean 4 quote/antiquote metaprogramming
- `batteries` (inherited) - Extended standard library
- `proofwidgets` (v0.0.92, inherited) - Interactive proof widgets
- `importGraph` (inherited) - Import dependency visualization
- `LeanSearchClient` (inherited) - Lean search integration

**Dashboard (npm):**
- `esbuild` (^0.25.12) - JS bundler, devDependency
- `wrangler` (4.80) - Cloudflare Workers CLI, devDependency

**Tests (npm):**
- `puppeteer` (^23.0.0) - Headless Chrome for smoke tests

**Python (pip, system-wide):**
- `psutil` (7.2.2) - System metrics collection (`scripts/emit-sysmetrics.py`)
- `pyyaml` (6.0.3) - YAML parsing for paradigm data extraction
- `anthropic` (0.86.0) - Installed but NOT directly imported; Claude is invoked via `claude` CLI subprocess

## Configuration

**Environment:**
- `.env` file in project root (git-ignored) - Contains all secrets
- Required vars (from `.env.example`):
  - `PHYSPROOF_DASH_URL` - Dashboard sync URL (https://physproof.thisness.us)
  - `PHYSPROOF_SYNC_KEY` - Dashboard sync authentication key
  - `HYPOTHESIS_API_TOKEN` - Hypothesis annotation API token
  - `CLAUDE_SESSION_KEY_{GMAIL,THISNESS}` - Claude.ai browser session keys (for usage stats)
  - `CLAUDE_ORG_ID_{GMAIL,THISNESS}` - Claude.ai org IDs (for usage stats)
- 1Password CLI (`op`) used for Cloudflare API key retrieval during deploy

**Build (Lean):**
- `lakefile.toml` - Lake build config: project name, lean options, dependencies
- `lean-toolchain` - Pinned Lean version (`leanprover/lean4:v4.29.0-rc6`)
- `lake-manifest.json` - Resolved dependency lockfile (10 packages)
- Key Lean options: `autoImplicit = false`, `relaxedAutoImplicit = false`, `maxHeartbeats = 500000`, `maxSynthPendingDepth = 3`
- `PhysProof.lean` - Root import file (imports all modules)

**Build (Dashboard):**
- `dashboard/esbuild.config.mjs` - Bundles `src/index.js` to `dist/index.js` (ESM, minified, ASCII charset)
- `dashboard/wrangler.toml` - Worker config: KV namespace binding, account ID, compatibility date

**Linting:**
- `PhysProof/Linter.lean` - 3 custom compile-time linters (`vacuousDecl`, `sorryInDef`, `barePropField`)
- `weak.linter.mathlibStandardSet = true` in `lakefile.toml` - Mathlib standard linter set
- 21 standalone integrity checks via `make integrity` (Python + Bash scripts)
- `scripts/validate-dashboard-js.js` - Pre-deploy JS syntax validation

## Data Files (JSON databases)

- `.sorry-db` - Sorry tracker: all open/done/stuck sorrys with metadata, strategies, dependencies
- `.audit-db` - Audit findings: integrity scores, automated check results, per-file taint
- `.contagion-db` - Axiom contagion graph: sorry'd definitions poisoning downstream code
- `.references-db` - Academic references extracted from Lean REFERENCES blocks
- `.narratives-db` - AI-generated scientific narratives per file (cached, hash-gated)
- `.papers-db` - AI-generated mathematical papers per file (cached, hash-gated)
- `.paradigm-data.json` - Extracted data for /paradigm dashboard page
- `references.json` - Compiled reference index (87 sources, 260 sorry-reference mappings)

## Platform Requirements

**Development:**
- Linux (tested on CachyOS/Arch, kernel 6.19.7)
- Lean 4 v4.29.0-rc6 + Lake v5.0.0 (via elan)
- Node.js 18+ (for dashboard dev)
- Python 3.10+ (stdlib sufficient for most scripts; psutil + pyyaml for some)
- `claude` CLI (for narrative/paper generation, usage stats)
- 1Password CLI `op` (for deploy only)
- ~16GB RAM recommended (Lean + Mathlib compilation is memory-intensive)
- Cached `.lake/` oleans critical for build time (~30min cached vs ~2hr+ clean)

**Production:**
- Cloudflare Workers (dashboard at physproof.thisness.us)
- Cloudflare KV (data storage: state, sessions, events, sysmetrics, Lean files, papers)
- SourceHut mirror (`git@git.sr.ht:~thisness-us/PhysProof-alpha`)

---

*Stack analysis: 2026-04-04*
