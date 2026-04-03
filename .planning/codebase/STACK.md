# Technology Stack

**Analysis Date:** 2026-04-03

## Languages

**Primary:**
- Lean 4 v4.29.0-rc6 — All mathematical formalization (142 files, ~85,500 lines in `PhysProof/`)
- Toolchain file: `lean-toolchain` (`leanprover/lean4:v4.29.0-rc6`)

**Secondary:**
- Python 3.14.3 — All tooling scripts (44 scripts, ~25,000 lines in `scripts/`)
- JavaScript (ES2022) — Dashboard Cloudflare Worker (~15,500 lines in `dashboard/src/`)
- Bash — Build automation, CI glue, emit scripts (~30 scripts in `scripts/`)

## Runtime

**Lean Environment:**
- Runtime: Lean 4 v4.29.0-rc6 (compiled via `elan 4.2.0`)
- Build system: Lake 5.0.0 (Lean's native package manager)
- Lockfile: `lake-manifest.json` (present, committed)
- Oleans: Pre-built Mathlib oleans fetched via `lake exe cache get` (critical — compiling from source takes hours)

**Node.js Environment:**
- Runtime: Node.js v25.8.1
- Used for: Dashboard build, Puppeteer smoke tests, Claude Code hooks

**Python Environment:**
- Runtime: Python 3.14.3 (system)
- No virtual environment or requirements.txt — scripts use stdlib + `psutil` (for sysmetrics)
- All Python scripts are standalone, loaded via `python3` invocations in Makefile/bash

## Frameworks

**Core:**
- Mathlib v4.29.0-rc6 — Standard Lean4 math library (the foundation for all formalization)
- Lean-QuantumInfo (local fork) — Quantum information theory library, path-linked at `../Lean-QuantumInfo`

**Build/Dev:**
- Lake 5.0.0 — Lean package manager and build system, config in `lakefile.toml`
- esbuild 0.25.12 — Bundles dashboard Worker JS (`dashboard/esbuild.config.mjs`)
- GNU Make — Top-level automation (`Makefile`, ~343 lines, 40+ targets)

**Testing:**
- Puppeteer 23.x — Dashboard smoke tests (`tests/dashboard-smoke.js`)
- No Lean-specific test framework — tests are `#check`, `example`, and `assert_no_sorry` guards in Lean source

**Dashboard:**
- Cloudflare Workers — Serverless JS runtime for the dashboard
- Cloudflare KV — Key-value store for all dashboard state (namespace: `PHYSPROOF`)
- Wrangler 4.80 — Local dev server and deployment tool

## Key Dependencies

**Lean (via Lake):**
- `mathlib` v4.29.0-rc6 — Core math library (analysis, algebra, topology, measure theory)
- `quantumInfo` (local path) — Quantum information (CPTP maps, SSA)
- `batteries` — Lean standard extensions (imported transitively by Mathlib)
- `aesop` — Automated proof search tactic
- `Qq` (quote4) — Quotation/metaprogramming
- `proofwidgets` — Interactive proof widgets (ProofWidgets4)
- `LeanSearchClient` — Lean search integration
- `importGraph` — Import dependency visualization
- `plausible` — Property-based testing
- `Cli` — Command-line interface library

**Node.js (dashboard):**
- `esbuild` ^0.25.12 — JS bundler (devDependency)
- `wrangler` 4.80 — Cloudflare Workers CLI (devDependency)

**Node.js (tests):**
- `puppeteer` ^23.0.0 — Headless Chrome for dashboard smoke tests

**Python (implicit, stdlib-heavy):**
- `psutil` — System metrics collection (`scripts/emit-sysmetrics.py`)
- `json`, `re`, `glob`, `subprocess`, `urllib` — Standard library (all scripts)

**System tools:**
- `op` (1Password CLI) 2.32.1 — Secrets retrieval for Cloudflare deployment
- `curl` — HTTP requests to dashboard API, Cloudflare API, Hypothesis API
- `git` — Version control, worktree management for parallel sessions
- `flock` — Build serialization (`scripts/lake-build.sh`)
- `lean4checker` — Environment replay verification (built from source matching toolchain)

## Configuration

**Lean Project Config (`lakefile.toml`):**
```toml
autoImplicit = false
relaxedAutoImplicit = false
pp.unicode.fun = true
weak.linter.mathlibStandardSet = true
maxSynthPendingDepth = 3
maxHeartbeats = 500000
```

**Environment (`.env` — git-ignored, never read its contents):**
- `.env` file present at project root — contains dashboard sync keys, API tokens
- Required vars (names only): `PHYSPROOF_DASH_URL`, `PHYSPROOF_SYNC_KEY`, `HYPOTHESIS_API_TOKEN`, `CLAUDE_SESSION_KEY`, `CLAUDE_ORG_ID`

**Build Caching:**
- `.build-clean-stamp` — Timestamp marker for build cache (skip rebuild if no `.lean` changes)
- `.lake-build.lock` — Lockfile for concurrent build serialization via `flock`
- `.last-build-output` — Full build log from most recent `lake build`

**Local JSON Databases (committed):**
- `.sorry-db` — Sorry tracking: status, difficulty, dependencies, blocked_by
- `.audit-db` — Integrity audit findings with severity scores
- `.references-db` — Academic references extracted from Lean docstrings
- `.signature-registry` — Type signature snapshots for drift detection
- `.contagion-db` — Axiom contagion graph (sorry'd definitions poisoning downstream)
- `.proof-metrics-db` — Proof term depth/complexity tracking across sessions

**Local JSON Databases (git-ignored):**
- `.narratives-db` — Cached AI-generated narratives per file
- `.papers-db` — Cached AI-generated mathematical papers

**Claude Code Config (`.claude/settings.json`):**
- Session hooks: GSD update check, worktree pruning, briefing ingestion enforcement
- PostToolUse hooks: HTML validation, Lean env check, GSD context monitor
- PreToolUse hooks: sorry-db guard (blocks premature status changes), GSD prompt guard
- Stop hooks: mid-session checkpoint (warns on 2+ hours with 0 commits/emits)

## Platform Requirements

**Development:**
- Linux (x86_64) — primary development platform (CachyOS, kernel 6.19.7)
- elan for Lean toolchain management
- Node.js 25+ for dashboard dev
- Python 3.12+ for tooling scripts
- 1Password CLI (`op`) for deployment secrets
- ~32GB RAM recommended (Lean compilation is memory-intensive)
- btrfs filesystem recommended (near-instant worktree copies via reflink)

**Production (Dashboard):**
- Cloudflare Workers — serverless, globally distributed edge runtime
- Cloudflare KV — distributed key-value storage
- Domain: `physproof.thisness.us` (routed through Cloudflare zone)
- Deployed via Cloudflare REST API (not `wrangler deploy`) using 1Password-retrieved API key

**Mirrors:**
- SourceHut (`git.sr.ht:~thisness-us/PhysProof-alpha`) — filtered mirror (Lean source, journals, config only)

---

*Stack analysis: 2026-04-03*
