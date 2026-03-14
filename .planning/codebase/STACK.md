# Technology Stack

**Analysis Date:** 2026-03-14

## Languages

**Primary:**
- Lean 4 v4.29.0-rc6 — All formal proof source code (35 `.lean` files, ~7,100 lines in `PhysProof/`)
- Bash — Session tooling, build wrappers, deployment scripts (12 scripts in `scripts/`)

**Secondary:**
- Python 3 — Sorry database management, target ranking, journal bridging, blueprint generation (5 scripts in `scripts/`)
- JavaScript (ES modules) — Cloudflare Worker dashboard (`dashboard/src/index.js`, 2,728 lines)

## Runtime

**Environment:**
- Lean 4 v4.29.0-rc6, managed via `elan` (Lean version manager)
- Toolchain pinned in `lean-toolchain`: `leanprover/lean4:v4.29.0-rc6`
- Python 3 (system) — used by scripts; no virtualenv or `requirements.txt`
- Node.js — only for local `wrangler dev` in `dashboard/`; NOT used for deployment

**Package Manager:**
- Lake (Lean 4 build system / package manager)
- Lockfile: `lake-manifest.json` (present, committed)
- npm — `dashboard/` only; `package-lock.json` present
- No Python package manager (scripts use only stdlib)

## Frameworks

**Core:**
- Mathlib v4.29.0-rc6 — The mathematical library for Lean 4. Primary dependency; provides analysis, topology, algebra, measure theory foundations. Downloaded as pre-compiled `.olean` cache (~5GB).

**Testing:**
- No separate test framework. Lean's type checker IS the test framework. Proofs that compile are correct by construction. `#check` and `example` statements serve as lightweight tests inline.

**Build/Dev:**
- Lake — Lean 4 build system. Commands: `lake build`, `lake build PhysProof.Module.Name`, `lake env lean <file>`
- GNU Make — Wrapper for session workflow (`Makefile` at project root)
- Cloudflare Workers — Dashboard hosting (`wrangler` for local dev only; `make deploy` uses direct Cloudflare API)

## Key Dependencies

**Critical (Lean packages via Lake):**
- `mathlib` v4.29.0-rc6 — Core math library; everything depends on it. Source: `leanprover-community/mathlib4`
- `batteries` (inherited from mathlib) — Extended standard library for Lean 4
- `aesop` (inherited) — Automated reasoning tactic
- `Qq` / `quote4` (inherited) — Metaprogramming / quotation library
- `proofwidgets` v0.0.92 (inherited) — Interactive proof widgets for VS Code
- `plausible` (inherited) — Property-based testing for Lean
- `LeanSearchClient` (inherited) — Client for searching Lean/Mathlib lemmas
- `importGraph` (inherited) — Import dependency visualization
- `Cli` v4.29.0-rc6 (inherited) — CLI argument parsing for Lake executables

**Infrastructure (npm, dashboard only):**
- `wrangler` ^4.72.0 (devDependency) — Cloudflare Workers CLI; used only for `wrangler dev` local testing

**System tools used by scripts:**
- `curl` — Cloudflare API calls, dashboard sync
- `dig` — DNS resolution (Cloudflare 1.1.1.1)
- `jq` — JSON processing (optional)
- `op` (1Password CLI) — Secrets retrieval for deployment
- `git` — Version control, SourceHut sync
- `python3` — Sorry scanning, target ranking, journal management

## Configuration

**Lean Project Config:**
- `lakefile.toml` — Project name, version, Mathlib dependency, Lean options
- Key Lean options: `autoImplicit = false`, `relaxedAutoImplicit = false`, `pp.unicode.fun = true`, `maxSynthPendingDepth = 3`
- `lean-toolchain` — Pins Lean version to `v4.29.0-rc6`

**Environment:**
- `.env` file present (git-ignored) — Contains `PHYSPROOF_DASH_URL` and `PHYSPROOF_SYNC_KEY`
- Cloudflare credentials: retrieved at deploy time from 1Password (Global API Key)
- No build-time environment variables for the Lean project itself

**Build:**
- `lakefile.toml` — Primary build config
- `lake-manifest.json` — Dependency lockfile
- `Makefile` — Session workflow commands (build, scan, deploy, session management)
- `wrangler.toml` — Cloudflare Worker config (dashboard subdirectory only)

**Linting:**
- `weak.linter.mathlibStandardSet = true` in `lakefile.toml` — Enforces Mathlib coding standards

## Build Commands

```bash
# Full project build
lake build                                    # Build everything (~8000 jobs with cached Mathlib)

# Single module build (fast iteration)
lake build PhysProof.Analysis.UnboundedOperator.Basic

# Check single file without building deps
lake env lean PhysProof/Analysis/UnboundedOperator/Basic.lean

# Structured build with error categorization
make build                                    # Runs scripts/lean-oracle.sh

# Build single module with error analysis
make check F=Analysis.UnboundedOperator.Basic

# Download Mathlib pre-compiled cache (required after lake update)
lake exe cache get

# Dashboard local dev
cd dashboard && npx wrangler dev              # Local dev server

# Dashboard production deploy (NOT wrangler deploy)
make deploy                                   # Uses Cloudflare API via 1Password
```

## Platform Requirements

**Development:**
- macOS (primary development platform)
- `elan` — Lean version manager (install via `curl https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -sSf | sh`)
- Python 3 (any recent version, stdlib only)
- 1Password CLI (`op`) — for dashboard deployment secrets
- ~6GB disk for Mathlib `.olean` cache
- VS Code with Lean 4 extension (recommended for interactive proof development)

**Production:**
- Cloudflare Workers — Dashboard hosted at `physproof.thisness.us`
- Cloudflare KV namespace `PHYSPROOF` (id: `3997ceb3dec04d4b87bfbaaa20262a23`) — Stores sorry-db, session journals, Lean source files, blueprints, CLAUDE.md
- SourceHut (`git@git.sr.ht:~thisness-us/PhysProof-alpha`) — Public mirror of Lean sources + journals (filtered sync via `scripts/sync-sourcehut.sh`)

**CI/CD:**
- GitHub Actions — Three workflows in `.github/workflows/`:
  - `lean_action_ci.yml` — Build + docgen on push/PR (uses `leanprover/lean-action@v1` + `leanprover-community/docgen-action@v1`)
  - `create-release.yml` — Auto-creates GitHub release when `lean-toolchain` changes
  - `update.yml` — Manual/scheduled Mathlib update via `mathlib-update-action` (creates PRs)

---

*Stack analysis: 2026-03-14*
