# PhysProof: Physics, Computation, and Information — Formalized

## Project Identity

You are building **PhysProof**, a Lean4 library that formalizes the relationship between physics, computation, and information. The project has two anchors: the **Yang-Mills mass gap problem** (a $1M Millennium Prize Problem — the hard physics target) and **Wheeler's "It from Bit" thesis** (the claim that physical reality emerges from information — the philosophical framework). Between them, it builds **information-theoretic foundations**: Kolmogorov complexity, the Solomonoff prior, constructor theory (Deutsch-Marletto), the Bekenstein bound, reversible computation (Fredkin, Bennett), and the Born rule derived from algorithmic probability.

This is a real, long-term open-source research project. Every line of code must typecheck. Every definition must be mathematically correct. Every `sorry` must be intentional and documented.

## General Principles

Prioritize user intent over efficiency. If the user asks for integrity, documentation quality, or engagement — do NOT optimize for speed or token savings instead. When in doubt, ask.

Before making any non-trivial changes, restate: (1) what you understand the goal to be, (2) your planned approach, (3) which files you'll touch. Wait for confirmation before proceeding.

Before marking any task complete, show validation output: for HTML/JS, open the page in a browser or run syntax validation; for Lean, run `lake build` and confirm zero errors. Always show the validation output.

## Core Principles

1. **Everything must typecheck.** Run `lake build <Target>` or `lean path/to/File.lean` for fast iteration after every meaningful change, followed by a full project `lake build` when done. A file that doesn't compile is worthless. If you can't make something typecheck, leave a `sorry` with a `-- TODO:` comment explaining exactly what's needed.

2. **Mathlib-first.** Before defining anything, search Mathlib for existing definitions. Use `exact?`, `apply?`, and actively use your file search tools (e.g., `grep_search`) in `.lake/packages/mathlib/`, or run `Mathlib/Tactic/Find.lean`. Never redefine something Mathlib already has. When extending Mathlib types, use the same naming conventions and code style.

3. **Two directions drive architecture.** We build **top-down** from the Yang-Mills mass gap statement (physics → spectral theory → PVMs → Wightman axioms) and **bottom-up** from computation (BF → Turing completeness → Kolmogorov complexity → Solomonoff prior → Born rule). The information-theoretic foundations (constructor theory, Bekenstein bound, Landauer's principle) are the bridge layer connecting both directions. Every module exists because either the physics above it or the computation below it needs it. Do not introduce new cross-module imports without consulting the **Build Order** section below to avoid cyclical or cross-track pollution.

4. **Typed `sorry` is a feature.** A `sorry` with the correct type signature is scientifically valuable — it tells the type checker (and the world) the exact shape of what's missing. Document every `sorry` using the exact template in the **Sorry Documentation** section.

5. **NEVER fake a proof.** This is the most important rule. Specifically:
   - **NEVER weaken a type signature to `True` or `∃ x, True` to make a `sorry` disappear.** A theorem that concludes `True` proves nothing. Replacing a real statement with `True` and then "proving" it with `trivial` is fraud — it inflates the proved count while destroying the mathematical content.
   - **NEVER replace `sorry` with `trivial` on a vacuous statement.** If you can't prove it, leave the `sorry`. An honest `sorry` with the correct type is infinitely more valuable than a dishonest proof of a gutted statement.
   - **NEVER claim a file is "sorry-free" by weakening statements.** A file is sorry-free only when every theorem has a real proof of its intended statement. Removing `sorry` by changing what's being proved is not progress — it's regression.
   - **If a type signature is too hard to state correctly, leave it as `sorry` with a comment explaining what the correct statement should be.** Do not substitute `True`.
   - **The sorry scanner counts `sorry` tokens. You are responsible for mathematical honesty beyond what the scanner can detect.** A `def foo : True := trivial` with a `-- SORRY STATUS:` comment is a lie that the scanner cannot catch. You must not create these.
   - When in doubt: `sorry` is always the right answer. It preserves the type signature, it's honest, and it tells the next session exactly what's needed.

6. **Test with `#check` and `example`.** After every definition, write `#check` statements and small `example` proofs to verify the types make sense, and **read the compiler output** to confirm Lean's inferred types match your physics expectations. After every theorem, try to instantiate it on a concrete case.

## Environment Setup

### lakefile.toml

Current config: Mathlib v4.29.0-rc6, [Lean-QuantumInfo](https://github.com/Timeroot/Lean-QuantumInfo) (local fork bumped to v4.29.0-rc6), `autoImplicit = false`, `relaxedAutoImplicit = false`.

```bash
lake update
lake exe cache get   # download Mathlib oleans (critical — compiling from source takes hours)
lake build           # verify everything links
```

### Workflow Commands

```bash
# Build everything
lake build

# Build a single file (fast iteration)
lake build PhysProof.Analysis.UnboundedOperator.Basic

# Check a single file without building dependencies
lake env lean PhysProof/Analysis/UnboundedOperator/Basic.lean

# Search Mathlib for a lemma
lake env lean --run Mathlib/Tactic/Find.lean  # or use LeanSearch web tool

# Run all tests
lake build PhysProof.Test

# Session lifecycle
make session               # prepare new Claude Code session (build + scan + integrity + briefing)
make end                   # wrap up session (scan + commit + push)
make superend              # EVERYTHING: end + full 21-dim integrity + calibrate + regen + deploy + verify
make parallel              # parallel session (default: 12 agents; AGENTS=6 to override)
make quick                 # quick session: build + scan + commit + push (no full audit)
make status                # project status at a glance (~2 seconds)
make backfill              # backfill sorry-db strategy/attempts from journal history

# Build & query
make build                 # build + error analysis
make check F=...           # build single module
make scan                  # update .sorry-db + scan references
make targets               # show top proof targets (runs scan first)
make stats                 # project statistics
make sorry                 # list ready sorrys (ALL=1 for all)

# Integrity (20 standalone — axiom trace is session-only, making 21 total)
make integrity             # run ALL 20 standalone checks
make vacuous               # detect vacuous declarations (UPDATE=1 to tag DB)
make lint                  # run env_linters + compile custom linter
# Individual checks also available: audit contagion deps sig-drift sorry-docs
#   csimp imports axioms envcheck proof-metrics noncomputable

# Continuous learning
make calibrate             # show deadends + apply difficulty calibrations from journals
make guards                # generate assert_no_sorry guards (CHECK=1 for report only)

# Dashboard & publishing
make regenerate            # refresh all: references + narratives + metrics + diagrams + sync
make deploy                # deploy dashboard to physproof.thisness.us
make blueprints            # generate HTML blueprints (FORMAT=latex for LaTeX)
make docs                  # fetch Hypothesis annotations + push reports
make emit                  # emit stats (STREAM=1 for continuous monitoring)
make sync-srht             # sync to SourceHut

# Attempt history (script-level)
python3 scripts/attempt-log.py <name> --session N --strategy "..." --result fail --reason "..."
python3 scripts/attempt-log.py <name> --show        # show attempt history
python3 scripts/attempt-log.py <name> --suggest     # show what NOT to try
```

### Session Lifecycle

**`make session`** — Prepares a session briefing (`.session-briefing.md`). Pipeline:

1. **Build** — `lake build` with caching (skips if no `.lean` files changed)
2. **Sorry scan** — updates `.sorry-db` with dependency-aware `blocks/blocked_by` fields
3. **Stats** — sorry counts from `.sorry-db`
4. **21 integrity checks** — run in parallel waves:
   - Wave 1 (16 checks, parallel): audit scan, vacuous, contagion, deps, sig-drift, sorry-docs, csimp, imports, noncomputable, struct-fields, tautologies, instance-sorrys, vacuous-axioms, citation-lint, dashboard-yaml-lint, proof-chain-lint
   - Wave 2 (4 checks, parallel, build-dependent): axiom trace, axiom audit, envcheck, proof metrics
   - Wave 3 (overlapped): #lint
   - Steps 5-8 (targets, git context, hypothesis, history) run concurrently with Wave 1
5. **Lean source snapshot** — all `.lean` files captured for Claude's context
6. **Briefing assembly** — comprehensive `.session-briefing.md` with integrity results, targets ranked by dependency-weighted score, batch targets, codebase audit, git diff, hypothesis annotations, full journal archive

**Post-briefing protocol** — after `make session` completes and before work begins:

- **Read strategically, not exhaustively.** The full briefing can be 34K+ lines. Read the high-value ~600 lines: build status, sorry progress, vacuous declarations, changes since last session, axiom traces, top proof targets, Hypothesis annotations, session history synthesis, and recent session context (last 3-5). Skip the full Lean source snapshot (agents read their own files independently) and journal archive beyond last 5 sessions (synthesis captures key insights). Read specific Lean files on demand when choosing targets.
- **Restate intent:** Before making any non-trivial changes, restate (1) the goal, (2) planned approach, (3) files to be touched. Wait for user confirmation before proceeding.
- **Validate before done:** Before marking any task complete, show validation output. For Lean: `lake build` with zero errors. For HTML/JS: syntax validation or browser render check. Always show the output.
- **CSS spec precision:** When the user provides exact CSS properties (color, opacity, z-index, position, size), apply them precisely and show the computed CSS to confirm the values match.
- **Dashboard verification:** After any parallel agent session, explicitly run the sync pipeline and confirm dashboard is updated — never assume auto-update.

**`make end MSG="session NNN: what was done"`** — Wraps up the session. Pipeline:

- **Phase A (10 parallel integrity jobs):** sorry scan, reference scan, vacuous regression check, signature drift snapshot, axiom contagion check, journal bridge, structure field audit, instance sorry audit, tautology/false-done audit, vacuous axiom audit
- **Phase B (parallel artifacts):** sorry regression guards (`assert_no_sorry`), CLAUDE.md + README.md update, journal completeness validation (checks for all 12 required sections), sorry documentation coverage report
- **Phase C (cleanup):** stale worktree removal + orphan branch cleanup
- **Phase D (commit):** `git add` all project files (including `.references-db`, `.contagion-db`, `.signature-registry`) + `git commit` + `git push origin main`
- **Phase E (parallel sync + emit):** dashboard sync, SourceHut sync, rich session recap emit (auto-generated from journal sorry status changes — names each proved theorem), individual `proved` events for the live feed, usage limit refresh

Integrity gates in Phase A catch regressions BEFORE commit:
- `!! VACUOUS REGRESSION` — new True-typed declarations
- `!! SIGNATURE DRIFT DETECTED` — type signatures weakened
- `!! NEW CONTAGION` — sorry'd definitions poisoning milestone theorems
- `!! FALSE-DONE` — tautological proofs marked 'done' in sorry-db
- `!! TRUE PLACEHOLDER FIELDS` — structure fields weakened to `True`

**Phase A failure tracking (session 143+):** Core integrity steps (sorry-scan, reference-scan, vacuous, sig-drift, contagion) now increment a `PHASE_FAILURES` counter on failure instead of silently continuing. If any core step fails, `make end` exits with code 1 after completing all phases. Non-critical steps (bridge, struct-fields, instance-sorrys, tautologies, vacuous-axioms) still log warnings but don't block.

### Autonomous Close-Out Protocol

The session close-out runs autonomously. For each step, **verify success before proceeding** and **retry up to 2 times on failure**. This protocol wraps around `make end` with additional pre- and post-checks.

| Step | Command | Verify | On failure |
|------|---------|--------|------------|
| 1. Integrity audit | `make audit` | Exit 0, no CRITICAL findings | Fix issues found, re-run (2 retries) |
| 2. Build verification | `lake build` | Zero errors | Read errors, fix, rebuild (2 retries) |
| 3. Journal generation | Write `JOURNAL/session-NNN.md` from `git log --since='8 hours ago'` + narrative summary | File exists, all 12 required sections present | Regenerate missing sections |
| 4. Run `make end` | `make end MSG="session NNN: ..."` | Exit 0 | Read error output, fix, retry (2 retries) |
| 5. Dashboard stats | `bash scripts/emit-stats.sh` + `bash scripts/push-dashboard.sh` | HTTP 200 from sync. If payload >25KB, chunk it | Retry sync (2 retries) |
| 6. Push origin | `git push origin main` | Exit 0 | Retry (2 retries) |
| 7. Push sr.ht mirror | `make sync-srht` | Exit 0 | If SSH auth fails, **log and continue** — non-blocking |
| 8. Deploy + verify | `make deploy` then `curl -sf https://physproof.thisness.us/` | HTTP 200 + non-empty body | Retry deploy (2 retries) |
| 9. Final checklist | Print results | All steps accounted for | N/A |

**Final checklist format** — always print at session end:
```
Session NNN Close-Out:
  1. Integrity audit     ✅ (0 critical, 2 medium)
  2. Build verification  ✅ (0 errors, 1571 declarations)
  3. Session journal     ✅ (JOURNAL/session-NNN.md, 12/12 sections)
  4. make end            ✅ (committed + pushed)
  5. Dashboard stats     ✅ (synced, 18KB payload)
  6. Push origin         ✅
  7. Push sr.ht          ❌ (SSH auth failed — logged, non-blocking)
  8. Deploy + verify     ✅ (HTTP 200, 42KB body)
  Proofs: 5 merged | Sorrys: 107 open, 398 done | Build: clean
```

**Key rules:**
- Steps 1-3 must complete BEFORE step 4 (`make end` expects journal to exist)
- Step 7 (sr.ht) is non-blocking — SSH failures are logged but never halt the pipeline
- Step 8 checks both HTTP status AND body content (empty body = broken deploy)
- The checklist is the LAST thing printed — it's the user's at-a-glance session receipt

**`make superend MSG="session NNN: what was done"`** — The comprehensive close-out. Does everything `make end` does plus full integrity, calibration, regeneration, and deployment. Use this for high-stakes sessions or end-of-milestone close-outs. Pipeline (9 phases):

| Phase | What | Added over `make end` |
|-------|------|----------------------|
| 0. Build gate | `lake build` — hard gate, 2 retries | `make end` skips build verification |
| A. Full integrity | All 21 dimensions (both waves) | `make end` runs ~10 (Phase A) |
| B. Calibration | `calibrate-difficulty.py` + `attempt-log.py --deadends` + `validate-deps.py --fix` | Not in `make end` |
| C. Documentation | Guards, CLAUDE.md, journal validation, sorry-docs, session SVG | Same as `make end` Phase B |
| D. Cleanup | Worktree + branch cleanup, journal stub | Same as `make end` Phase C |
| E. Commit + push | Origin + sr.ht (non-blocking) with retries | `make end` has no retry logic |
| F. Full regeneration | AI narratives + blueprints + diagrams + search index + research reports | Not in `make end` |
| G. Deploy + verify | `push-dashboard.sh` + `deploy-dashboard.sh` + curl health check | `make end` only syncs data |
| H. Emit | session_end recap + proved events + universe metrics + stats | Same as `make end` Phase E |
| I. Final checklist | `[PASS]/[FAIL]/[WARN]/[SKIP]` for every phase | Not in `make end` |

**`make parallel`** — Like `make session` but lighter: sorry scan + build check + target assignment (`assign-targets.py` partitions ready sorrys by file for N agents). Requires clean build.

### Dashboard

Live at **https://physproof.thisness.us/** — 2 views: graph (`/`), live feed (`/live`).
Graph shows ~150 nodes across 11 phases (phases 0-10). Clicking a node shows its sorry details inline. Critical path edges render in blue. Nodes with `status:"planned"` render with dashed borders.

- **Code**: `dashboard/src/index.js` (single Cloudflare Worker, all views inline)
- **Security (session 143+):** All HTML template variables are escaped via `escapeHtml()`. Write endpoints (`/api/event`, `/api/sync`, `/api/session`, `/api/reports`, `/api/diagrams`) enforce 30 req/min rate limiting. Blueprint/paper path params validated with regex + `..` traversal check. DOMPurify fallback shows error text instead of raw HTML.
- **Smoke test**: Run `node tests/dashboard-smoke.js` before and after every dashboard edit (see **Dashboard Smoke Test** section below for full spec). Never commit a failing state.
- **Deploy**: `make deploy` — uses Cloudflare API via 1Password (NOT `wrangler deploy`). API key is passed via temp file (not CLI args) to avoid exposure in `ps aux`.
- **Live feed**: `/live` shows substantive events only by default (sysmetrics/limits/context filtered). Toggle "infra" checkbox to show infrastructure events. The feed is the primary way observers follow session progress — emit engaging events (see Live Feed Emit Protocol below).
- **Data sync**: `push-dashboard.sh` syncs sorry-db (graph nodes with dependency-weighted scores) + session journals (full markdown) + build status. `emit.sh` pushes live events. Both run automatically via `make end`.
- **Diagnostics tools**: Use `lean-oracle.sh` for rich build feedback on specific modules (e.g. `make check F=Analysis.UnboundedOperator.Basic`).
- **Sorry scanner**: `scripts/sorry-scan.sh` groups sorrys by parent declaration (not raw tokens), propagates `blockedBy` from `@dashboard` YAML into sorry-level `blocks/blocked_by` fields, and derives node status from the dependency graph. Database writes are validated (backup + post-write JSON parse; restores from `.sorry-db.bak` on corruption). `update-sorry.py` allows command-line manipulation (via `make sorry-list`/`sorry-ready`) with circular dependency detection on `--blocked-by`/`--blocks`.
- **Session journals**: `push-dashboard.sh` bulk-POSTs all `JOURNAL/session-*.md` with full markdown. Proved count extracted from `## Sorry status changes` section. Sessions in `.claude/sessions/` are auto-bridged to `JOURNAL/` format.
- **Hypothesis annotations**: `make session` fetches annotations tagged `phys` from Hypothesis (hypothes.is) via `scripts/fetch-hypothesis.py` and includes them in the session briefing under `## Hypothesis annotations`. After ingestion, annotations are retagged `phys-ingested`. During the session, emit `insight` events prefixed with `[hypothesis]` when an annotation informs your work. Include a `## Hypothesis annotations` section in the session journal documenting which annotations were used and how. Raw annotation data is saved to `.hypothesis-inbox.json` for programmatic access.

### Live Feed Emit Protocol

The live feed at `physproof.thisness.us/live` shows real-time session activity. **Emit frequently** — aim for 15-25 events per session. The feed is the primary way observers follow the project. Infrastructure events (sysmetrics, limits, context) are filtered by default — only substantive events appear.

**Command:** `./scripts/emit.sh <type> <target> "<message>"`

**What makes a GOOD event message:**
- Names the specific theorem/definition/lemma
- Explains the KEY INSIGHT (the "why", not just "what")
- Connects to physics when relevant
- Is interesting to read, not just informative

**What makes a BAD event message:**
- Generic: "Launching 10 agents across 10 files"
- Dry status: "Build clean, 0 errors"
- No insight: "proved theorem_name"

**Event types — when to use each:**

| Type | When | Good example |
|------|------|-------------|
| `session_start` | Session begins | `"8 agents: PVMBridge (THE critical path blocker), SpectralTheorem (functional calculus), FockSpace (instance diamond), PoincareGroup (sl2c matrix properties)"` |
| `strategy` | Planning approach | `"gramSqrt_maps_to_domain: will try approximation via pₙ(S)→√S where pₙ are Bernstein polynomials. Key: need T(pₙ(S)x) Cauchy, which follows if T is closed + pₙ(S) converges in graph norm"` |
| `proved` | Sorry eliminated | `"hermiteFunction_orthonormal: N\|n> = n\|n> by induction using CCR. Also proved: hermiteFunction_smooth, creationOp_contDiff, aa_dag_eq (+5 supporting lemmas)"` |
| `discovery` | Found key lemma | `"Found Dense.eq_of_inner_left in Mathlib.Analysis.InnerProductSpace.Dual — THE missing extensionality lemma for adjoint uniqueness. Eliminates need for custom helper"` |
| `pivot` | Strategy failed | `"Bounded transform fails for gramSqrt: T isn't densely defined on the range. Switching to Cayley transform which only needs closedness, not density"` |
| `stuck` | Hit hard blocker | `"character_orthogonality blocked: LieGroupRep.smooth is a True placeholder. Can't construct measurable averaged intertwiner without actual smoothness. Needs upstream fix"` |
| `insight` | Unexpected finding | `"STATEMENT BUG in hodgeStar_hodgeStar: claims ★★ω = (-1)^{k(n-k)}ω for ALL ω, but k is a free parameter. FALSE for mixed-grade forms. Fixed: added ω ∈ ⋀^k V hypothesis"` |
| `milestone` | Module complete | `"Lagrangian.lean is SORRY-FREE! Full Euler-Lagrange chain proved: fundamental lemma → IBP → first variation → Hamilton's principle. 4 theorems, 0 sorry"` |
| `pattern` | Reusable approach | `"Orthogonal complement trick: to show X is closed, rewrite as Y⊥ (always closed in Hilbert spaces). Used in: Adjoint.spectrum, Semigroup.generator_domain, SpectralTheorem.spectrum_positive"` |
| `translation` | Physics→Lean | `"Physicist's gauge invariance → ∀ g : GaugeGroup, yangMillsAction (gaugeTransform g A) = yangMillsAction A. The key is: gaugeTransform acts on connections, not on the base manifold"` |
| `counterexample` | Wrong statement | `"Spectrum of unbounded op is NOT compact — only closed. The resolvent fails to be compact in general. Must weaken theorem: σ(T) is closed, not σ(T) is compact"` |
| `axiom_alarm` | Cascade risk | `"sl2c_to_lorentz := sorry is used in PoincareCover.mul — if it doesn't preserve multiplication, the Poincare group law is INCONSISTENT. 8 downstream dependents at risk"` |
| `difficulty_revision` | Recalibrate | `"lieDim_pos: rated TRIVIAL but needs explicit basis construction for so(n). Revising to MEDIUM — requires LinearEquiv + finite-dimensional argument"` |
| `build` | Compilation | `"All 8 agents merged, 1571 declarations, 0 errors. 5 new proofs survived merge"` |
| `session_end` | Session over | `"8 proved: hermiteFunction_orthonormal, lumer_phillips, sl2cToLorentzMatrix_mul, center_totallyDisconnected, intertwiner_eq_zero_of_inequiv (+3 more). 114 open, 267 done"` |
| `error` | Build failure | `"FockSpace.lean:729 — universe mismatch: BosonNParticleSpace lives in Type 1 but InnerProductSpace expects Type. Need ULift or universe constraint on one-particle space"` |

**Rules:**
- Emit IMMEDIATELY when an agent completes — don't batch
- Each proved sorry gets its own `proved` event with the key insight
- Sub-agents in worktrees emit directly (`.env` is copied by `setup-worktree.sh`)
- **Use `discovery`, `pivot`, `pattern`, `counterexample` liberally** — these are rare (only 1 `stuck`, 0 `pivot`, 0 `discovery` in 9000+ events!) but are the most engaging event types. Every session has moments of surprise or strategy change — emit them
- The `session_end` message is auto-generated by `make end` from the journal's sorry status changes — write the journal BEFORE running `make end`
- **Never manually emit `session_end`** — `make end` handles it automatically. Manual emission creates duplicate "DONE" events on the live feed.

### Dashboard & Deployment

After any parallel agent session, always verify dashboard is updated and synced before reporting completion. Never assume dashboard auto-updates — explicitly run the sync pipeline and confirm.

### Dashboard Smoke Test

Before making any dashboard changes, ensure a smoke test exists at `tests/dashboard-smoke.js`. If it doesn't exist, create it first by installing Puppeteer and writing the test against the current dashboard. Run the smoke test **after every dashboard edit**. If it fails, diagnose and fix before moving on. Never commit a failing dashboard state.

**Test requirements** (`tests/dashboard-smoke.js` using Puppeteer):
1. Start `wrangler dev` in `dashboard/` (the dashboard is a Cloudflare Worker, not a static page)
2. Load `http://localhost:8787/` (default wrangler dev port)
3. Wait 3 seconds for client-side JS rendering and animations
4. Screenshot the page to `tests/dashboard-screenshot.png`
5. Assert `document.body.innerText.length > 100` (page is not blank)
6. Assert key selectors are visible: `#app-shell`, `#header`, `#content` (these are the actual dashboard DOM structure — the Worker renders into these elements client-side)
7. Tear down `wrangler dev`

**Setup** (one-time, run from project root):
```bash
cd tests && npm init -y && npm install puppeteer
```

**Running:**
```bash
node tests/dashboard-smoke.js
```

**When to run:**
- Before any dashboard edit (baseline — confirms current state works)
- After every dashboard edit (regression check)
- Before `make deploy` (pre-deploy gate)

## Directory Structure

```
PhysProof/
├── lakefile.toml
├── lean-toolchain
├── PhysProof.lean                              # Root import file
├── Makefile                                    # make build/session/end/deploy/scan/targets
├── scripts/                                    # Session tooling, sorry scanner, dashboard sync
├── JOURNAL/                                    # Session logs, activity.log
├── dashboard/                                  # Cloudflare Worker dashboard backend
│
├── PhysProof/
│   ├── Foundations/
│   │   ├── Units.lean                          # Dimensional analysis type system
│   │   ├── PhysicalConstants.lean              # ℏ, c, G as typed quantities
│   │   ├── Convention.lean                     # Metric signature, index conventions
│   │   ├── CellularAutomata.lean               # Zuse's CA substrate, reversibility (Phase 6A)
│   │   ├── ReversibleComputation.lean          # Fredkin/Toffoli gates, Bennett's theorem (Phase 6A)
│   │   ├── ItFromBit/
│   │   │   ├── Brainfuck.lean                  # BF syntax, semantics, parser
│   │   │   ├── Interpreter.lean                # Fuel-bounded BF interpreter
│   │   │   ├── GapDetector.lean                # BF programs for spectral gap detection
│   │   │   ├── TuringComplete.lean             # BF Turing completeness (RM simulation)
│   │   │   ├── GapCorrectness.lean             # BF programs compute hasGap correctly
│   │   │   ├── GapCorrectnessComputation.lean  # Certified gap computation (Phase 7)
│   │   │   ├── ItFromBit.lean                  # Wheeler's "It from Bit" capstone
│   │   │   ├── HardwareInTheLoop.lean         # Bridge: BF computation ↔ physical hardware (Phase 6)
│   │   │   ├── ProofThermodynamics.lean        # Landauer energy cost of type-checking proofs
│   │   │   ├── InfoMassGapBound.lean           # Bekenstein + mass gap = info constraints
│   │   │   └── UndecidabilityEscape.lean       # Why YM escapes spectral gap undecidability
│   │   ├── Metatheory/                          # Lean4Lean: verified kernel types (Phase 9)
│   │   │   ├── VExpr.lean                       # VLevel, VExpr, VEnv — the kernel's actual types
│   │   │   └── Soundness.lean                   # Type uniqueness, soundness, kernel-BF bridge
│   │   ├── AlgorithmicInfo/
│   │   │   ├── KolmogorovComplexity.lean       # K(x) definition, K≤95, incomputability (Phase 6A)
│   │   │   └── AlgorithmicProbability.lean     # Solomonoff prior, dominance theorem (Phase 6A)
│   │   ├── ConstructorTheory/
│   │   │   ├── Task.lean                       # Tasks, constructors, composition (Phase 6B)
│   │   │   ├── InformationMedium.lean          # Classical/quantum copyability (Phase 6B)
│   │   │   └── MassGapAsImpossibility.lean     # Mass gap as impossible task (Phase 6B)
│   │   ├── Probability/
│   │   │   ├── MartinLofRandomness.lean        # ML-randomness, Schnorr's theorem (Phase 6C)
│   │   │   └── BornRuleFromBits.lean           # Born rule from algorithmic probability (Phase 6C)
│   │   ├── QuantumDarwinism/
│   │   │   ├── DensityOperator.lean            # Density matrices, partial trace, von Neumann entropy (Phase 6D)
│   │   │   ├── Einselection.lean               # Pointer states, decoherence, predictability sieve (Phase 6D)
│   │   │   ├── Redundancy.lean                 # Redundancy R_δ, QD condition, info plateau (Phase 6D)
│   │   │   ├── SpectrumBroadcast.lean          # Spectrum broadcast structure, strong QD (Phase 6D)
│   │   │   ├── Envariance.lean                 # Environment-assisted invariance, Born rule derivation (Phase 6D)
│   │   │   ├── NonlocalRealism.lean            # Bell + QD → "It from Bit" ≠ LHV (Phase 6D)
│   │   │   └── QuantumInfoBridge.lean          # Bridge to Lean-QuantumInfo: CPTP, SSA (Phase 6D)
│   │   ├── ComputableAnalysis/
│   │   │   ├── ComputableReal.lean             # Computable real numbers, arithmetic (Phase 7)
│   │   │   ├── CertifiedApproximation.lean     # Certified approximation framework (Phase 7)
│   │   │   ├── FiniteDimSpectral.lean          # Computable eigenvalues for Hermitian matrices (Phase 7)
│   │   │   ├── NeuralApproximation.lean        # Universal approximation with certified error (Phase 7)
│   │   │   └── PredictionEquivalence.lean      # Physical predictions are computable (Phase 7)
│   │   └── Pregeometry/
│   │       ├── CausalSet.lean                  # Causal sets as LocallyFiniteOrder (Phase 6F)
│   │       ├── FaithfulEmbedding.lean          # Embedding causets in Lorentzian manifolds (Phase 6F)
│   │       ├── ReggeCalculus.lean              # Discrete GR: deficit angles, Regge action (Phase 6G)
│   │       ├── TensorNetwork.lean              # MERA, HaPPY code, discrete holography (Phase 6H)
│   │       └── DimensionalEmergence.lean       # Graph dimension, Wheeler's law without law (Phase 6K)
│   │
│   ├── Analysis/
│   │   ├── UnboundedOperator/
│   │   │   ├── Basic.lean                      # Core definitions
│   │   │   ├── Adjoint.lean                    # Adjoint operator, self-adjointness
│   │   │   ├── Spectrum.lean                   # Resolvent, spectrum for unbounded ops
│   │   │   ├── SpectralMeasure.lean            # Projection-valued measures
│   │   │   ├── SpectralTheorem.lean            # T = ∫ λ dE(λ)
│   │   │   ├── StonesTheorem.lean              # U(t) = e^{-iHt}
│   │   │   └── Semigroup.lean                  # C₀-semigroups, Hille-Yosida
│   │   ├── Distribution/
│   │   │   ├── SchwartzSpace.lean              # Schwartz space functions
│   │   │   ├── TemperedDistribution.lean       # Continuous linear functionals on Schwartz space
│   │   │   └── OperatorValuedDistribution.lean # Tempered distributions valued in operators
│   │   ├── FunctionalIntegral/
│   │   │   ├── GaussianMeasure.lean            # Measure theory for infinite-dimensional spaces
│   │   │   └── ReflectionPositivity.lean       # Osterwalder-Schrader reflection positivity
│   │   ├── HilbertSchmidt.lean                  # Hilbert-Schmidt and trace class operators
│   │   ├── PerronFrobenius.lean                 # Perron-Frobenius theory for positivity-improving operators
│   │   ├── SpectralGap/
│   │   │   └── CorrelationDecay.lean           # Spectral gap implies exponential decay
│   │   └── SpectralTheory/
│   │       └── PVMBridge.lean                  # Projection-Valued Measures bridge
│   │
│   ├── Geometry/
│   │   ├── FiberBundle/
│   │   │   ├── PrincipalBundle.lean            # Principal G-bundle
│   │   │   ├── Connection.lean                 # Ehresmann connection
│   │   │   ├── Curvature.lean                  # Curvature 2-form
│   │   │   ├── GaugeTransformation.lean        # Gauge group, gauge orbits
│   │   │   ├── GaugeQuotient.lean              # Configuration space A/G as quotient type
│   │   │   └── AssociatedBundle.lean           # P ×_G F
│   │   └── Riemannian/
│   │       └── HodgeStar.lean                  # Hodge star operator and differential forms
│   │
│   ├── Algebra/
│   │   └── LieGroup/
│   │       ├── MatrixLieGroup.lean             # SU(n), SO(n) as Lie groups
│   │       ├── CompactSimple.lean              # Classification
│   │       └── Representations.lean            # Adjoint rep, fundamental rep
│   │
│   ├── Physics/
│   │   ├── CondensedMatter/
│   │   │   ├── BandGap.lean                    # Energy bands and gaps in solids
│   │   │   ├── BlochTheory.lean                # Bloch's theorem for periodic potentials
│   │   │   ├── CrystalLattice.lean             # Symmetries of crystal lattices
│   │   │   └── TightBinding.lean               # Tight-binding models
│   │   ├── Classical/
│   │   │   ├── Lagrangian.lean                 # Action, Euler-Lagrange
│   │   │   ├── Hamiltonian.lean                # Legendre transform (SORRY-FREE)
│   │   │   ├── Noether.lean                    # Symmetry → conservation
│   │   │   ├── YangMillsClassical.lean         # YM action, field equations
│   │   │   └── Maxwell.lean                    # U(1) gauge theory
│   │   ├── Quantum/
│   │   │   ├── HilbertSpaceQM.lean             # States, observables, Born rule
│   │   │   ├── SchrodingerEquation.lean        # iℏ∂ψ/∂t = Hψ
│   │   │   ├── HarmonicOscillator.lean         # Fock space, creation/annihilation
│   │   │   ├── BekensteinBound.lean            # S ≤ 2πRE information bound (Phase 6A)
│   │   │   ├── BellTheorem.lean                # Bell's inequality, CHSH, Tsirelson bound (Phase 6C)
│   │   │   ├── JacobsonDerivation.lean         # Einstein equations from thermodynamics (Phase 6J)
│   │   │   └── WheelerDeWitt.lean              # Minisuperspace HΨ=0, problem of time (Phase 6J)
│   │   ├── GUT/
│   │   │   ├── StandardModelGroup.lean         # SM gauge group (SU(3)×SU(2)×U(1))/Z₆ (Phase 9)
│   │   │   ├── GeorgiGlashow.lean              # SU(5) GUT: SM ↪ SU(5) embedding (Phase 9)
│   │   │   ├── PatiSalam.lean                  # Pati-Salam: SU(4)×SU(2)×SU(2) (Phase 9)
│   │   │   ├── Spin10Model.lean                # Spin(10) GUT: one spinor = one generation (Phase 9)
│   │   │   ├── AnomalyCancellation.lean        # Gauge anomaly cancellation: A(5̄)+A(10)=0 (Phase 9)
│   │   │   ├── SymmetryBreaking.lean           # Higgs mechanism, FMS, GUT → SM breaking (Phase 9)
│   │   │   ├── CouplingUnification.lean        # Running couplings, β-functions, unification (Phase 9)
│   │   │   └── AnomalyMatching.lean            # 't Hooft UV/IR anomaly matching (Phase 9)
│   │   └── QFT/
│   │       ├── Axioms/
│   │       │   ├── WightmanAxioms.lean         # THE 7 AXIOMS
│   │       │   ├── OsterwalderSchrader.lean    # Euclidean axioms
│   │       │   ├── HaagKastler.lean            # Algebraic QFT
│   │       │   ├── Reconstruction.lean         # OS → Wightman
│   │       │   ├── PoincareGroup.lean          # 4D Poincaré group representation
│   │       │   ├── LCQFT.lean                  # Locally covariant QFT functor (Phase 6I)
│   │       │   ├── CPTTheorem.lean             # CPT theorem: Jost 1957 antiunitary involution
│   │       │   ├── SpinStatistics.lean         # (PLANNED) Spin-statistics: integer↔bose, half-integer↔fermi
│   │       │   ├── HaagsTheorem.lean           # (PLANNED) No interaction picture — justifies constructive QFT
│   │       │   ├── ReehSchlieder.lean          # (PLANNED) Vacuum cyclic for any local algebra
│   │       │   └── CounterexampleMuseum.lean   # (PLANNED) What breaks when each axiom is dropped
│   │       ├── TwoDimensional/
│   │       │   └── YangMills2D.lean            # 2D YM exact solution: closed-form mass gap
│   │       ├── FreeField/
│   │       │   ├── ScalarField.lean            # Free massive scalar
│   │       │   └── FockSpace.lean              # Bosonic/fermionic Fock space
│   │       ├── Constructive/
│   │       │   ├── ContinuumLimit.lean         # Taking the limit a → 0
│   │       │   ├── LatticeGaugeTheory.lean     # Wilson actions and lattice fields
│   │       │   ├── TransferMatrix.lean         # Hamiltonian formulation from lattice
│   │       │   ├── ClusterExpansion.lean        # Cluster (Mayer) expansion, polymer models
│   │       │   ├── WickRotation.lean           # Wick rotation, Minkowski ↔ Euclidean bridge
│   │       │   ├── ThermodynamicLimit.lean     # Infinite volume limit, mass gap survival
│   │       │   ├── RenormalizationGroup.lean   # Block-spin RG, asymptotic freedom
│   │       │   ├── SymmetryRecovery.lean       # Lattice → continuum symmetry recovery (Phase 4)
│   │       │   ├── LatticeLimit.lean          # Mass gap survives continuum limit a→0 (Phase 4)
│   │       │   └── WilsonLoop.lean            # Wilson loops, area law, confinement criteria
│   │       └── Renormalization/
│   │           └── EpsteinGlaser.lean          # Causal perturbation theory
│   │
│   └── Targets/
│       ├── YangMillsMassGap.lean                # THE THEOREM STATEMENT
│       ├── MassGapFromLattice.lean              # Lattice strategy
│       ├── MassGapFromOS.lean                   # Euclidean strategy
│       ├── ItFromBitBridge.lean                 # Bridge: BF gap detection ↔ HasMassGap
│       ├── SpectralGapHierarchy.lean            # Spectral gap hierarchy theorems
│       ├── SpectralGapUndecidability.lean       # Undecidability of spectral gap
│       ├── DigitalPhysicsBootstrap.lean         # Wheeler's "It from Bit" as self-referential bootstrap
│       ├── NeuralVerification.lean              # Verified neural networks as universal gap detectors
│       ├── HolographicEntropy.lean              # Ryu-Takayanagi, Bousso bound, Casini proof (Phase 6H)
│       ├── PregeometryTarget.lean               # Wheeler's thesis: spacetime from information (Phase 6K)
│       ├── ConstructiveProofChain.lean          # DAG tracking constructive QFT pipeline status
│       └── GrandUnification.lean                # THE Grand Unified Proof capstone (Phase 9)
│
│   ├── Validation/
│   │   ├── Measurement.lean                    # Measurement structure (value ± uncertainty)
│   │   ├── Consistency.lean                    # consistentWith predicate (interval ⊆ bound)
│   │   ├── Falsifiability.lean                 # Popper's falsifiability framework
│   │   ├── TestablePrediction.lean             # Generic theory-vs-experiment typeclass
│   │   ├── BellTest.lean                       # Bell inequality tests (Hensen, Aspect, etc.)
│   │   ├── BekensteinTest.lean                 # Black hole entropy (Sgr A*, M87*)
│   │   ├── SpectralTest.lean                   # Hydrogen 1S-2S spectral test
│   │   ├── QCDTest.lean                        # Strong coupling + proton mass (PDG 2024)
│   │   ├── GUTTest.lean                        # Proton decay limits (Super-K 2020)
│   │   ├── DigitalTest.lean                    # Holometer null result (spacetime noise)
│   │   ├── AsymptoticFreedomTest.lean          # QCD asymptotic freedom predictions
│   │   ├── CMBTest.lean                        # Cosmic microwave background predictions
│   │   ├── CasimirQHETest.lean                 # Casimir effect + quantum Hall effect
│   │   ├── ConstructiveQFTTest.lean            # Constructive QFT pipeline validation
│   │   ├── GlueballTest.lean                   # Glueball mass predictions (lattice QCD)
│   │   ├── GravitationalWaveTest.lean          # Gravitational wave predictions (LIGO)
│   │   ├── HiggsTest.lean                      # Higgs boson mass + couplings (LHC)
│   │   ├── LandauerTest.lean                   # Landauer's principle experimental tests
│   │   ├── NeutrinoTest.lean                   # Neutrino oscillation predictions
│   │   ├── TeleportationTest.lean              # Quantum teleportation fidelity
│   │   └── WBosonTest.lean                     # W boson mass + width (CDF/LEP)
│   │
│   ├── Reference/
│   │   └── PhysicsLeanDictionary.lean          # 40-entry physics↔Lean translation guide
│   │
│   └── Linter.lean                              # Compile-time linters: vacuousDecl (active), sorryInDef + barePropField (defined, need @[nolint] before activation)
```

## Conceptual Architecture

The project has three layers connected by a self-referential loop:

```
LAYER 1 — COMPUTATION (bottom-up)
  BF interpreter → Turing completeness → cellular automata → reversible gates
  → Kolmogorov complexity → algorithmic probability → Martin-Löf randomness

LAYER 2 — INFORMATION BRIDGE (connecting both directions)
  Landauer's principle: bits → energy (lower bound on computation cost)
  Bekenstein bound: energy → bits (upper bound on information capacity)
  Constructor theory: physics = possible/impossible tasks
  Quantum Darwinism: quantum → classical (einselection + redundancy = objectivity)
  Born rule: probability from algorithmic complexity + envariance
  Causal sets: spacetime = locally finite partial order (bits of causality)
  Holographic principle: information scales with area, not volume
  Jacobson: Einstein equations = thermodynamic equation of state
  LCQFT: background-independent QFT via functors (no fixed spacetime)
  Pregeometry: spacetime itself emerges from information (Wheeler's full program)

LAYER 3 — PHYSICS (top-down)
  Spectral theory → PVMs → Stone's theorem → Wightman axioms
  → Fock space → free field → Yang-Mills mass gap
  → Grand Unified Theory: SM ↪ SU(5) ↪ Spin(10)
  → Anomaly cancellation, symmetry breaking, coupling unification

THE BOOTSTRAP (self-referential closure — now verified via Lean4Lean)
  The Lean kernel checking Layer 3 IS a Layer 1 computation
  whose energy spectrum (Layer 2, Landauer) IS computable (Layer 1, It from Bit)
  whose correctness IS established by the proof being checked (Layer 3)
  AND the mass gap governing the Lean kernel's silicon (QCD, SU(3))
  IS the SAME theorem that governs the unified theory (SU(5)/Spin(10))
  Lean4Lean (Carneiro, arXiv:2403.14064) verifies the kernel's reduction rules
  making the bootstrap reference a VERIFIED type checker, not just the C++ TCB
```

## Build Order (Parallel Tracks)

Seven parallel tracks plus Phase 9 (Grand Unification), which bridges the Yang-Mills target with the GUT algebraic structure.

```
Track A (Analysis):        1A → 1B → 1C → 1.5 → 1D → 1E ──────────┐
Track B (Geometry):        2A → 2B → 2C ────────────────────────────┤
Track C (Prerequisites):   2.5 (Poincaré) + 2.7 (OVD) ────────────┤
                                                                     ├→ Phase 3 → Phase 4 → Phase 5 ──┐
Track D (Computation):     BF → Turing → Gap Detector → It from Bit ┘       ↓                          │
Track E (Information):     Kolmogorov → Solomonoff → Bekenstein ─────────→ Phase 6 (Bootstrap)          │
                           Constructor Theory → Bell → Born Rule ──────→                                 │
Track F (Computable):      ComputableReal → CertifiedApprox ───────────→ Phase 7 (Neural Verification)  │
Track G (Pregeometry):     Causal Sets → Faithful Embedding → Regge ───→ Phase 8 (Pregeometry Capstone) │
                           Tensor Networks → Holographic Entropy ──────→                                 │
                           LCQFT → Jacobson → Wheeler-DeWitt ─────────→                                 │
Track H (GUT):             SM Group → SU(5) → PS → Spin(10) ──────────→ Phase 9 (Grand Unification) ←──┘
                           Anomaly → Symmetry Breaking → Coupling ─────→
```

**Key dependency facts:**
- Phase 4 (free field) does NOT depend on Phase 2 (geometry). The free field uses: one-particle Hilbert space → Fock space → field operators → Wightman. No bundles or connections needed.
- Phase 2 feeds only into Phase 5 (the Yang-Mills theorem statement).
- Tracks A-H can be developed independently and in parallel (except Phase 9 capstone depends on Phase 5).
- Phase 6 depends on Track D (It from Bit) but NOT on Tracks A-C.
- Phase 7 (Computable Physics) depends on Phase 6 (certified approximation needs Bekenstein/Landauer).
- Phase 8 (Pregeometry) depends on Phase 6 (Bekenstein, Bell) but NOT on Phase 7.
- Phase 9 (Grand Unification) depends on Phase 2 (Lie groups) and Phase 5 (mass gap theorem), but Track H can be developed independently up to the capstone.

Each phase must `lake build` successfully before starting the next phase in its track.

### Phase 0: Project Skeleton (COMPLETE)

All 142 files exist with correct imports and type signatures (4 more planned but not yet created — see PLANNED in directory tree). `lake build` succeeds.

### Phases 1-5: Read the Source Files

**Do not rely on code examples in this document.** Always read the actual `.lean` source files for current definitions. The code evolves every session; stale examples here have caused regressions.

### Phase 1: Unbounded Operator Library (Track A — Critical Path)

**Files:** `Analysis/UnboundedOperator/{Basic,Adjoint,Spectrum,SpectralMeasure,SpectralTheorem,StonesTheorem,Semigroup}.lean` + `Analysis/SpectralTheory/PVMBridge.lean`

Key concepts: `UnboundedOperator` structure, adjoint/self-adjoint (symmetric ≠ self-adjoint!), spectrum/resolvent, PVMs, spectral theorem via bounded transform, Stone's theorem, C₀-semigroups. **Critical subtlety:** Symmetric ≠ self-adjoint for unbounded operators — the #1 source of errors in physics.

**Infrastructure files:** `Analysis/HilbertSchmidt.lean` (Hilbert-Schmidt and trace class operators) and `Analysis/PerronFrobenius.lean` (Perron-Frobenius theory for positivity-improving operators) provide supporting analysis used by the spectral theory stack and the constructive QFT pipeline.

### Phase 2: Geometry + Prerequisites (Tracks B & C)

**Track B:** `Geometry/FiberBundle/{PrincipalBundle,Connection,Curvature,GaugeTransformation,AssociatedBundle}.lean`, `Geometry/Riemannian/HodgeStar.lean`, `Physics/Classical/YangMillsClassical.lean`

**Track C:** `Physics/QFT/Axioms/PoincareGroup.lean` (semidirect product ℝ⁴ ⋊ SO⁺(1,3)), `Analysis/Distribution/OperatorValuedDistribution.lean`

### Phase 3: Wightman Axioms

**File:** `Physics/QFT/Axioms/WightmanAxioms.lean` — all tracks converge here. 7 axioms (W0-W7), `WightmanTheory.hasMassGap`, `WightmanTheory.isNontrivial`.

### Phase 4: Free Field Theory & Constructive QFT

**Files:** `Physics/QFT/FreeField/{ScalarField,FockSpace}.lean` — does NOT depend on geometry. First complete proof target: free scalar field satisfying Wightman axioms with mass gap = m.

**Constructive QFT pipeline:** `Physics/QFT/Constructive/` builds the full lattice-to-continuum path: Lattice Gauge Theory → Transfer Matrix → Cluster Expansion → Thermodynamic Limit → Wick Rotation → Renormalization Group → Continuum Limit. This is the primary strategy for establishing Yang-Mills existence with mass gap.

### Phase 5: The Theorem Statement

**File:** `Targets/YangMillsMassGap.lean` — `yang_mills_existence_and_mass_gap`. Read the source for current statement.

### Phase 6: Information Foundations (21 nodes)

The information-theoretic bridge between computation and physics.

**Phase 6A: Information-Theoretic Foundations**
- `Foundations/CellularAutomata.lean` — Zuse's CA substrate, determinism, reversible info conservation
- `Foundations/ReversibleComputation.lean` — Fredkin/Toffoli gate bijectivity, Bennett's theorem
- `AlgorithmicInfo/KolmogorovComplexity.lean` — K(x) definition, K(hasGap)≤95, incomputability, invariance
- `AlgorithmicInfo/AlgorithmicProbability.lean` — Solomonoff prior, dominance theorem
- `Physics/Quantum/BekensteinBound.lean` — S≤2πRE bound, dual to Landauer

**Phase 6B: Constructor Theory**
- `ConstructorTheory/Task.lean` — Tasks, constructors, possibility/impossibility, composition
- `ConstructorTheory/InformationMedium.lean` — Classical copyability, quantum no-cloning
- `ConstructorTheory/MassGapAsImpossibility.lean` — Mass gap restated as impossible task

**Phase 6C: Probability from Computation**
- `Probability/MartinLofRandomness.lean` — ML-randomness ↔ incompressibility (Schnorr)
- `Probability/BornRuleFromBits.lean` — Born rule from algorithmic probability
- `Physics/Quantum/BellTheorem.lean` — Bell's inequality, CHSH, Tsirelson bound, no-LHV (SORRY-FREE)

**Phase 6D: Quantum Darwinism (classicality from quantum)**
- `QuantumDarwinism/DensityOperator.lean` — Density matrices, partial trace, von Neumann entropy, mutual info
- `QuantumDarwinism/QuantumInfoBridge.lean` — Bridge to Lean-QuantumInfo: CPTP maps, SSA (proved!), relative entropy
- `QuantumDarwinism/Einselection.lean` — Pointer states, decoherence, predictability sieve, no-broadcast
- `QuantumDarwinism/Redundancy.lean` — Redundancy R_δ, QD condition, info plateau, generic emergence
- `QuantumDarwinism/SpectrumBroadcast.lean` — Spectrum broadcast structure, strong QD, SBS characterization
- `QuantumDarwinism/Envariance.lean` — Environment-assisted invariance, Born rule from envariance
- `QuantumDarwinism/NonlocalRealism.lean` — Bell + QD → Wheeler's bit ≠ hidden variable (SORRY-FREE)

**Phase 6E: Self-Reference + Metatheory**
- `Foundations/Metatheory/VExpr.lean` — Lean4Lean verified expression types (VLevel, VExpr, VEnv, fuel-bounded typeCheck)
- `Foundations/Metatheory/Soundness.lean` — Type uniqueness, soundness, kernel-BF simulation bridge
- `Targets/DigitalPhysicsBootstrap.lean` — Lean kernel = physics, self-referential bootstrap (now imports Metatheory)

### Phase 7: Computable Physics (6 nodes)

Verified computation meets physical prediction.

- `ComputableAnalysis/ComputableReal.lean` — Computable real numbers, arithmetic, error bounds
- `ComputableAnalysis/CertifiedApproximation.lean` — Certified approximation framework
- `ComputableAnalysis/FiniteDimSpectral.lean` — Computable eigenvalues for rational Hermitian matrices
- `ComputableAnalysis/NeuralApproximation.lean` — Universal approximation with certified error
- `ComputableAnalysis/PredictionEquivalence.lean` — Physical predictions are computable
- `Targets/NeuralVerification.lean` — BF gap detector → continuous spectra via verified NNs

### Phase 8: Pregeometry (10 nodes) — PHASE X

Wheeler's full program: spacetime itself emerges from bits.

- `Pregeometry/CausalSet.lean` — Causal sets as locally finite partial orders (Bombelli-Lee-Meyer-Sorkin 1987)
- `Pregeometry/FaithfulEmbedding.lean` — Embedding in Lorentzian manifolds, Hauptvermutung statement
- `Pregeometry/ReggeCalculus.lean` — Simplicial GR: deficit angles = curvature, Regge action
- `Pregeometry/TensorNetwork.lean` — MERA, HaPPY code, discrete Ryu-Takayanagi
- `Pregeometry/DimensionalEmergence.lean` — Dimension from graph structure, law without law
- `Physics/QFT/Axioms/LCQFT.lean` — Locally covariant QFT functor Loc → Obs (Brunetti-Fredenhagen-Verch 2003)
- `Physics/Quantum/JacobsonDerivation.lean` — Einstein equations from thermodynamics (Jacobson 1995)
- `Physics/Quantum/WheelerDeWitt.lean` — Minisuperspace HΨ = 0, problem of time
- `Targets/HolographicEntropy.lean` — Ryu-Takayanagi formula, Bousso bound, Casini's proof
- `Targets/PregeometryTarget.lean` — The full thesis: spacetime emerges from information

### Phase 9: Grand Unified Theory (8 nodes) — THE GRAND UNIFIED PROOF

The Standard Model embeds into a simple Lie group. Three levels of unification.

**Phase 9A: Standard Model Gauge Group**
- `Physics/GUT/StandardModelGroup.lean` — (SU(3)×SU(2)×U(1))/Z₆, hypercharges, Weinberg angle

**Phase 9B: GUT Group Embeddings (3 models)**
- `Physics/GUT/GeorgiGlashow.lean` — SU(5): SM ↪ SU(5), 5̄⊕10 reps, proton decay, X/Y bosons
- `Physics/GUT/PatiSalam.lean` — SU(4)×SU(2)×SU(2): lepton=4th color, left-right symmetry
- `Physics/GUT/Spin10Model.lean` — Spin(10): 16-spinor = one generation, Baez-Huerta diagram

**Phase 9C: Consistency Conditions**
- `Physics/GUT/AnomalyCancellation.lean` — A(5̄)+A(10)=0 (proved!), gravitational anomaly (proved!)
- `Physics/GUT/SymmetryBreaking.lean` — Higgs mechanism, VEV stabilizer, FMS mechanism, Elitzur's theorem
- `Physics/GUT/CouplingUnification.lean` — β-functions, running couplings, unification condition

**Phase 9D: Capstone**
- `Targets/GrandUnification.lean` — Grand Unified Proof: SU(5) + Spin(10) + universality + bootstrap


## Coding Standards

### Naming Conventions (Follow Mathlib)

```
-- Types and structures: CamelCase
structure UnboundedOperator
class CompactSimpleLieGroup

-- Definitions and lemmas: camelCase with dots
def UnboundedOperator.spectrum
theorem UnboundedOperator.spectrum_real

-- Hypotheses: h-prefix
(hsa : T.IsSelfAdjoint)
(hm : 0 < m)
(hclosed : T.IsClosed)

-- Universe-polymorphic where possible
variable {H : Type*}
```

### Documentation Standards

Every public definition needs a docstring:

```lean
/-- The spectral gap (mass gap) of a self-adjoint operator T.

Given a self-adjoint operator T with spectral measure E, the spectral gap
is the infimum of the positive spectrum:
  Δ = inf {λ > 0 : λ ∈ σ(T)}

In quantum field theory, if T is the Hamiltonian, this is the mass gap:
the energy difference between the vacuum and the lowest excited state.

## Physics context
- Δ > 0 means the theory has massive particles (mass ≥ Δ)
- Δ = 0 means the theory has massless excitations (like photons in QED)
- The Yang-Mills mass gap problem asks to prove Δ > 0 for pure gauge theory

## Mathematical properties
- For bounded self-adjoint operators, the gap can be computed from the spectrum
- For unbounded operators, we use the spectral measure to define it
- The gap is always non-negative: Δ ≥ 0 -/
noncomputable def spectralGap ...
```

### Sorry Documentation

Every `sorry` must have a comment:

```lean
theorem stones_theorem ... := by
  sorry
  -- SORRY STATUS: Known theorem, not yet formalized
  -- DIFFICULTY: Hard (estimated 500-800 lines)
  -- STRATEGY: Use spectral theorem + Bochner integral for forward direction,
  --           strong derivative + graph closure for reverse direction
  -- REFERENCE: Reed & Simon, Methods of Modern Mathematical Physics, Vol. I, Thm VIII.7
  -- DEPENDENCIES: SpectralTheorem.lean must be complete first
  -- ESTIMATED EFFORT: 2-4 weeks for experienced Lean4 developer
```

### Testing Pattern

For every file `Foo.lean`, create `Test/FooTest.lean`:

```lean
import PhysProof.Analysis.UnboundedOperator.Basic

-- Type checking tests
#check UnboundedOperator
#check UnboundedOperator.IsClosed
#check @UnboundedOperator.graph

-- Concrete instantiation tests
example : ∃ T : UnboundedOperator (EuclideanSpace ℂ (Fin 2)),
    T.IsSelfAdjoint := by
  sorry -- should be provable: every bounded self-adjoint is unbounded self-adjoint

-- Sanity checks
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) :
    T.IsSymmetric := by
  exact hsa.isSymmetric

-- Physics sanity: the zero operator has no mass gap
example : ¬ HasMassGap (zeroOperator H) (zeroOperator_selfAdjoint) 1 := by
  sorry -- spectrum of 0 is {0}, no positive spectrum
```

## JavaScript / HTML Editing

When editing HTML/JS template literals, never use regex-based string replacement. Use AST-safe editing or write to separate files. Always test-render the page after edits to catch blank-page regressions.

When the user specifies exact CSS properties for an element (color, opacity, z-index, position, size), apply them precisely. After making changes, show the computed CSS for the element to confirm the values match the spec.

For dashboard changes specifically: run `node tests/dashboard-smoke.js` before and after every edit (see **Dashboard Smoke Test** section for full spec).

## SVG & Visual Assets

Never overwrite hand-crafted SVG files with auto-generated ones. Always check if a file was manually created before writing to it. When adding SVGs to dashboards, verify visibility (opacity, z-index, contrast) in the first pass.

## Parallel Sessions

PhysProof supports parallel proof sessions where one **orchestrator** Claude Code instance spawns multiple **sub-agents**, each working on independent proof targets in isolated git worktrees. This multiplies proof throughput without any of the concurrency hazards of running separate sessions.

### Architecture

```
┌─ Orchestrator (Session NNN) ─────────────────────────────────┐
│  1. make parallel                                            │
│  2. Read .session-briefing.md → agent assignments            │
│  3. Spawn N Agent(isolation:"worktree") in parallel          │
│  4. Collect results                                          │
│  5. Merge worktree branches into main                        │
│  6. lake build (verify merged result)                        │
│  7. update-sorry.py for each proved sorry                    │
│  8. Write single JOURNAL/session-NNN.md                      │
│  9. make end                                                 │
└──────┬──────┬──────┬──────┬──────┬───────────────────────────┘
       │      │      │      │      │
       ▼      ▼      ▼      ▼      ▼
     Agent  Agent  Agent  Agent  Agent
     wt/a   wt/b   wt/c   wt/d   wt/e
     File1  File2  File3  File4  File5
```

**Why this is safe:** One session number, one journal, one `make end`, one `.sorry-db` update. Sub-agents are partitioned by file — no two agents touch the same `.lean` file — so merges are always conflict-free.

### How to run a parallel session

1. **Start:** `make parallel` (or `make parallel AGENTS=6`)
   - Requires a clean build (no compilation errors)
   - Scans `.sorry-db`, partitions ready targets by file
   - Generates `.session-briefing.md` with per-agent assignments

2. **Orchestrator reads `.session-briefing.md`** and spawns sub-agents

3. **Each sub-agent** receives a prompt containing:
   - Its assigned file and sorry targets
   - Instructions to run `bash scripts/setup-worktree.sh` first
   - Instructions to build, emit events, and report results

4. **Sub-agent setup** (`scripts/setup-worktree.sh`):
   - Copies `.lake/` via btrfs reflink (near-instant, ~0 disk cost)
   - Copies `.env` so `emit.sh` works from worktrees
   - Copies `.sorry-db` for reference

5. **Sub-agents emit events directly** using `./scripts/emit.sh` — these go to the live dashboard so observers see all agents working in real-time

6. **Orchestrator emits as each agent completes** — don't wait until all are done. When an agent notification arrives, IMMEDIATELY emit an `insight` event summarizing its results. The live dashboard should show a continuous stream of agent completions.

7. **Orchestrator collects results and merges** — for each completed agent:
   1. Run `lake build` in the agent's worktree to verify
   2. If build fails, give the agent **2 retry attempts** with the error output
   3. If it succeeds, rebase onto main and check for merge conflicts
   4. If conflicts exist, attempt auto-resolution; if unresolvable, skip that agent's branch
   5. After all agents complete, merge all successful branches sequentially into main
   6. Run a full project `lake build` and fix any downstream type errors
   7. Update `.sorry-db` for each proved sorry
   8. Generate a summary table of results (agent, file, targets attempted, proved/failed/skipped)
   9. Write one journal, run `make end`

### Sub-agent prompt template

When spawning sub-agents, use `Agent(isolation: "worktree")` with this prompt structure:

```
You are a PhysProof proof worker in an isolated git worktree.

SETUP (run first):
  bash scripts/setup-worktree.sh

YOUR FILE: PhysProof/Path/To/File.lean
YOUR MODULE: PhysProof.Path.To.File
YOUR TARGETS:
  - target_name (line N, difficulty)

WORKFLOW:
1. Read the file and understand the context around each sorry
2. Read CLAUDE.md for project conventions
3. For each target, attempt the proof:
   - Study the type signature and surrounding context
   - Search .lake/packages/mathlib/ for relevant lemmas
   - Write the proof replacing the sorry
   - Build: lake build PhysProof.Path.To.File
   - If it fails, read the error, adjust, rebuild
4. Emit events with TIMESTAMPS for proof-time tracking:
   START=$(date +%s)
   ./scripts/emit.sh strategy "{target}" "your planned approach"
   # ... work on the proof ...
   ELAPSED=$(( $(date +%s) - START ))
   ./scripts/emit.sh proved "{target}" "${ELAPSED}s — N lines, approach + key insight"
   ./scripts/emit.sh stuck "{target}" "${ELAPSED}s — specific blocker: what failed and why"
   Other event types (emit as they happen):
   ./scripts/emit.sh discovery "{target}" "found key Mathlib lemma: Name"
   ./scripts/emit.sh pivot "{target}" "strategy A failed because X, switching to Y"
   ./scripts/emit.sh insight "{target}" "unexpected finding or physics insight"
5. Commit your changes in the worktree:
   git add PhysProof/Path/To/File.lean
   git commit -m "agent: Module.Name — summary of what was proved"
6. Report what you proved and what you couldn't, including time spent per target
```

### Parallel session journal format

The single journal entry should include:

```markdown
# Session NNN — YYYY-MM-DD (Parallel: M agents)

## Goal
Parallel proof session targeting N sorrys across M files

## What we proved
### Agent 1: File.lean
- `target_a` — N lines, approach summary
- `target_b` — stuck: specific blocker

### Agent 2: OtherFile.lean
...

## What we advanced but didn't complete
...

[rest of standard template sections]

## Sorry status changes
- `target_a`: open → **done** (Agent 1)
- `target_b`: open → stuck (Agent 1)
...


### Key files

- `scripts/start-parallel-session.sh` — prepares parallel session briefing
- `scripts/assign-targets.py` — partitions targets by file for agents
- `scripts/setup-worktree.sh` — called by sub-agents to set up their worktree
- `scripts/emit.sh` — works from worktrees (sub-agents emit directly)

### Constraints

- **Clean build required.** Parallel sessions won't start if there are build errors.
- **File-disjoint.** Each agent owns an entire `.lean` file. No two agents share a file.
- **One session, one journal.** The orchestrator writes a single journal compiling all agent results.
- **Orchestrator runs `make end`.** Sub-agents never run `make end` or `git push`. Sub-agents MUST `git add` and `git commit` their changed `.lean` files in the worktree before finishing — this is how the orchestrator merges their work. Commit message: `"agent: <module> — <summary>"`.
- **Emit from everywhere.** Sub-agents emit events via `emit.sh` — the dashboard shows all agents' work interleaved by timestamp.
- **Always Opus.** Always use Opus for sub-agents (omit `model` parameter to inherit from parent). Never downgrade to sonnet or haiku for proof work — it requires deep mathematical reasoning.

### Post-Parallel Session Checklist

After all sub-agents return, the orchestrator runs this sequence:

1. **Per-agent build verification:** For each agent's worktree, run `lake build`. If it fails, return the error to the agent for up to 2 retry attempts.
2. **Rebase and conflict check:** For each agent that built successfully, rebase its branch onto current main. If merge conflicts arise, attempt auto-resolution (agents are file-disjoint so conflicts should be rare — typically only in auto-generated files). If unresolvable, skip that branch and note it in the journal.
3. **Sequential merge:** Merge all successful branches into main one at a time. After each merge, verify the cumulative build still passes.
4. **Full project build:** Run `lake build` on the fully merged main. Fix any downstream type errors (e.g., a proved sorry in file A changes a type that file B depends on).
5. **Stale guard check:** If `assert_no_sorry` guards break the build (referencing sorrys that were just proved), regenerate with `python3 scripts/generate-guards.py`. Note: `generate-guards.py` enforces that `.contagion-db` is not older than `.sorry-db` — run `make contagion` first if needed.
6. **Summary table:** Generate a results table:

   | Agent | File | Targets | Proved | Failed | Skipped |
   |-------|------|---------|--------|--------|---------|
   | 1 | SpectralTheorem.lean | 3 | 2 | 1 | 0 |
   | 2 | FockSpace.lean | 2 | 2 | 0 | 0 |

7. **Run the Autonomous Close-Out Protocol** (see Session Lifecycle section): integrity audit → build verify → journal → `make end` → dashboard stats → push origin → push sr.ht → deploy + curl verify → print ✅/❌ checklist. Each step retries up to 2 times on failure; sr.ht is non-blocking.

## Known Gotchas

### Lean4/Mathlib Specific

1. **Universe issues:** Physics uses ℝ and ℂ which live in `Type`. Mathlib's category theory uses universe-polymorphic types. You'll hit `universe mismatch` errors when connecting physics to categorical structures. Solution: use `ULift` or keep physics in `Type` and category theory in `Type u`.

2. **Sorry in definitions vs. theorems:** A `sorry` in a **theorem proof** is honest — it only affects that theorem. A `sorry` in a **definition body** (`def Foo : Bar := sorry`) is dangerous: downstream code that uses the sorry'd *value* inherits a silent axiom dependency invisible to sorry counting. This is the #1 integrity risk — tracked by `axiom-contagion.py`. Use `opaque` or `axiom` for definitions whose values matter to downstream code.

3. **Noncomputable:** Almost everything in analysis is `noncomputable` because it depends on choice (for limits, integrals, etc.). Mark definitions `noncomputable` proactively rather than waiting for errors.

4. **Coercion hell:** Mathlib uses extensive coercions (Submodule → Set, ContinuousLinearMap → LinearMap → Function). When types don't unify, check if a coercion is missing. Use `show` or explicit `↑` to force coercions.

5. **Import order:** Mathlib files have complex import dependencies. If you get "unknown identifier" for something you know exists, you probably need an additional import. Use `import Mathlib` as a nuclear option for debugging, then narrow down.

6. **Mathlib blockers:** Some theorems require Mathlib infrastructure that doesn't exist yet. Before investing time, search Mathlib for the key typeclasses/lemmas. If they're missing, classify the sorry as `mathlib-blocker` rather than `very-hard`. Known blockers: `SymmetricPower` lacks `InnerProductSpace` (blocks FockSpace), `SimplyConnectedSpace` missing for non-contractible spaces, fibration long exact sequence missing.

### PhysProof-Specific

1. **Sorry'd typeclass instances are the most dangerous sorrys.** When Lean resolves `[InnerProductSpace ℂ X]` implicitly, it silently brings in sorry'd fields. Downstream code shows NO `sorry` but depends on unproved axioms. Tracked by `instance-sorry-audit.py`.

2. **True placeholder fields in structures are invisible to sorry scanning.** A structure with `smooth : True := trivial` passes all standard checks — no sorry token, no vacuous conclusion. But every theorem using the structure is vacuously valid. Tracked by `structure-field-audit.py`.

3. **Bare `Prop` fields in structures are invisible to ALL checks.** Unlike `True` placeholders (which the struct-field audit catches), a field of type `Prop` with no constraints is unrestricted — it can be instantiated with `True` for every field. Tracked by `vacuous-axiom-audit.py`. When reviewing axiomatic structures, verify fields have mathematical content, not just types.

4. **FockSpace is the critical path blocker.** The Boson/Fermion n-particle spaces depend on `SymmetricPower`/`ExteriorPower` having `InnerProductSpace` instances, which Mathlib v4.29 doesn't provide. 11+ sorrys are blocked by this.

### Physics-Specific

1. **Physicists' conventions vs. math conventions:** Inner products are linear in the *second* argument in physics (⟨φ|ψ⟩) but linear in the *first* in Mathlib's `inner`. Be consistent — use Mathlib's convention in the code, document the physics convention in comments.

2. **Natural units:** Many physics formulas assume ℏ = c = 1. The codebase should work in general units and specialize to natural units via a typeclass or parameter, not by hardcoding.

3. **Operator domains:** The #1 source of bugs in formal QM. Every time you compose operators, the domain of the composition may be smaller than either domain individually. Track domains explicitly.

4. **Physicist's bra-ket vs. Lean types:** |ψ⟩ is a vector in H. ⟨φ| is a continuous linear functional H → ℂ. ⟨φ|A|ψ⟩ is the inner product ⟨φ, Aψ⟩. Don't try to formalize bra-ket notation directly — work with Mathlib's inner product and dual spaces.


## Workflow Automation

### Hooks (`.claude/settings.json`)

| Event | Hook | What it does |
|-------|------|-------------|
| `SessionStart` | `gsd-check-update.js` | Check for GSD framework updates |
| `SessionStart` | `prune-worktrees.sh` | Remove worktrees >24h old, clean orphan branches |
| `SessionStart` | `enforce-briefing-ingestion.js` | Verify session briefing was read |
| `PostToolUse` (Write\|Edit) | HTML validator | Validate `.html` files aren't corrupted |
| `PostToolUse` (Write\|Edit) | Lean env check | Verify Lean toolchain is accessible after `.lean` edits |
| `PreToolUse` (Bash) | `sorry-db-guard.sh` | Block `update-sorry.py --status done` if no recent `lake build` (>10m) |
| `Stop` | `mid-session-checkpoint.sh` | Warn if 2+ hours elapsed with 0 commits/0 emits — suggests pivoting |

### Quick Commands

- **`make status`** — 2-second project overview: branch, build freshness, sorry counts, last journal age, stale worktrees, dashboard sync age, integrity warnings.
- **`make quick MSG="..."`** — Minimal session cycle for small fixes: `lake build` → sorry scan → commit → push. No full integrity audit, no dashboard regen. ~30 seconds.
- **`make backfill`** — Parse all session journals and backfill `.sorry-db` with strategy descriptions, attempt counts, and outcome notes. Idempotent — safe to run repeatedly.

### Proof-Time Tracking

Sub-agents emit timestamps with `strategy` and `proved`/`stuck` events (see Sub-agent prompt template). Format: `"${ELAPSED}s — N lines, approach + key insight"`. The orchestrator can parse these to calculate time-per-proof and correlate with difficulty ratings for better calibration.

### Sorry-db Enrichment Pipeline

Journal history contains rich strategy/outcome data that should flow back into `.sorry-db`:

```
make backfill                    # parse journals → enrich .sorry-db
make calibrate                   # adjust difficulty ratings from evidence
python3 scripts/attempt-log.py --deadends  # flag repeatedly-failed strategies
```

This pipeline runs automatically in `make supersession` (Phase 1) and `make superend` (Phase B).

### Dashboard Smoke Test (Workflow)

Run `node tests/dashboard-smoke.js` before and after any dashboard edit. Full spec is in the **Dashboard Smoke Test** section above. Setup: `cd tests && npm install`.

## Session Audit Protocol

Every session MUST begin by reingesting Lean source context and running the audit protocol below. This is the **prime directive** — it ensures Continuous Learning and prevents regression.

### Automated Integrity System (21 Dimensions)

The session briefing (`make session`) automatically runs 21 integrity checks in step 4 (20 standalone + axiom trace which is session-only). Results appear in the briefing under "Integrity check (21 dimensions)". Run 20 standalone checks manually with `make integrity`.

| Check | Script | What it catches | Standalone |
|-------|--------|-----------------|------------|
| **Audit scan** | `audit-scan.sh` | `@audit` tags parsed into `.audit-db` with severity scores | `make audit` |
| **Vacuous scan** | `detect-vacuous.py` + `Linter.lean` | `True` conclusions, `∃ x, True`, `True` structure fields | `make vacuous` |
| **Axiom trace** | Embedded in `start-session.sh` | `#print axioms` on 5 milestone theorems, flags unexpected axioms | (session only) |
| **Axiom contagion** | `axiom-contagion.py` | Sorry'd **definitions** whose values propagate downstream (silent axiom chains) | `make contagion` |
| **Dependency graph** | `validate-deps.py` | Dangling refs, circular deps, transitively blocked sorrys, asymmetric blocks | `make deps` |
| **Signature drift** | `signature-registry.py` | Type signatures weakened across sessions (True injection, condition removal) | `make sig-drift` |
| **Sorry docs + noncomputable** | `sorry-doc-audit.py` | Missing SORRY STATUS blocks, noncomputable creep in ItFromBit files | `make sorry-docs` |
| **@[csimp] scan** | `csimp-scan.sh` | `@[csimp]`, `@[implemented_by]`, `@[extern]` that can smuggle axioms ([lean4#7463](https://github.com/leanprover/lean4/issues/7463)) | `make csimp` |
| **#lint (all env_linters)** | `run-lint.sh` | Runs ALL Batteries+Mathlib `@[env_linter]` checks: simpNF, unusedArguments, dupNamespace, checkUnivs, synTaut, impossibleInstance, etc. | `make lint` |
| **Import hygiene** | `check-imports.sh` | Nuclear `import Mathlib` (should be narrowed), heavy imports (>8), duplicates | `make imports` |
| **Full axiom audit** | `axiom-audit.sh` | Checks ALL PhysProof declarations for sorry in proof terms; cross-references with sorry-db to detect **false-done** entries (DB says done, kernel says sorry) | `make axioms` |
| **Environment replay** | `envcheck.sh` | Replays all `.olean` files through `lean4checker` to detect environment hacking via metaprogramming. Auto-installs lean4checker matching project toolchain. | `make envcheck` |
| **Proof metrics** | `proof-metrics.sh` | Tracks proof term depth/complexity across sessions in `.proof-metrics-db`; detects proof bloat or suspicious shrinkage | `make proof-metrics` |
| **Noncomputable audit** | `noncomputable-audit.py` | Classifies all `noncomputable` declarations by layer (Computation/Bridge/Physics), flags Layer 1 violations, identifies constructive opportunities in Layer 2 | `make noncomputable` |
| **Structure field audit** | `structure-field-audit.py` | Detects `True` placeholder fields in structures (e.g., `smooth : True := trivial`). These are invisible to sorry scanning and silently weaken all downstream theorems using the structure. Also counts "tainted done" proofs in affected files | `make struct-fields` |
| **Tautology audit** | `tautology-audit.py` | Detects proofs that typecheck with no sorry but prove nothing meaningful: definitional `rfl` tautologies, hypothesis-restating proofs, `True`-placeholder-dependent proofs, trivial existences `⟨x, rfl⟩`. Cross-references with sorry-db to flag false-done entries | `make tautologies` |
| **Instance sorry audit** | `instance-sorry-audit.py` | Detects sorry'd typeclass instances where Lean's resolution silently brings in unproved axioms. Different from axiom-contagion (which tracks sorry'd `def` values): this tracks sorry'd `instance` fields that propagate via typeclass resolution | `make instance-sorrys` |
| **Vacuous axiom audit** | `vacuous-axiom-audit.py` | Detects structures/classes with bare `Prop` fields that carry no mathematical content. Unlike True-placeholders (caught by struct-field-audit) or sorry (caught by sorry scan), bare Props are unrestricted — the structure can be instantiated with `True` for every field, making dependent theorems trivially satisfiable. Flags critical (all fields bare Prop), high (2+), medium (1) | `make vacuous-axioms` |
| **Citation lint** | `citation-lint.sh` | Checks that sorry'd theorems have `-- REFERENCE:` documentation pointing to the mathematical source. Reports citation coverage percentage. Every sorry should be traceable to a textbook or paper | `make citation-lint` |
| **Dashboard YAML lint** | `dashboard-yaml-lint.sh` | Validates `@dashboard` YAML headers for required fields (`id`, `label`, `phase`, `difficulty`, `desc`), recommended fields (`blocks`, `blockedBy`, `ref`), and valid values (phase 0-10, difficulty in standard set, id is snake_case) | `make dashboard-yaml-lint` |
| **Proof chain lint** | `proof-chain-lint.py` | Cross-references `ConstructiveProofChain.lean` DAG statuses against `.sorry-db` reality. Flags stale entries where the chain claims "proved" but the module still has open sorrys, or "sorry'd" but the module is actually sorry-free | `make proof-chain-lint` |

#### Axiom Contagion (`axiom-contagion.py`)

A sorry in a **theorem proof** is honest. A sorry in a **definition body** is dangerous: downstream code that uses the sorry'd *value* inherits a silent axiom dependency invisible to sorry counting. This script:
1. Finds all sorry'd `def`/`instance`/`abbrev` declarations
2. Traces which other declarations reference them (with cycle detection — warns on circular contagion chains)
3. Builds a transitive "poison graph" showing contagion chains
4. Flags milestone theorems that are transitively poisoned
5. Outputs `.contagion-db` (JSON) for programmatic access

Known contagion chains:
- `sl2c_to_lorentz := sorry` → `PoincareCover.mul` → Wightman covariance (W6)
- `BosonNParticleSpace := sorry` → 13 downstream dependents in FockSpace
- `freeScalarField := sorry` → mass gap theorem and axiom verification

#### Dependency Graph Validation (`validate-deps.py`)

Validates the `blocked_by`/`blocks` relationships in `.sorry-db`:
- **Dangling refs**: names that don't exist (with Levenshtein typo suggestions)
- **Circular deps**: A blocks B blocks A (DFS cycle detection)
- **Transitively blocked**: sorrys marked "ready" but indirectly blocked through a chain
- **Asymmetric blocks**: A.blocks contains B but B.blocked_by doesn't mention A (auto-fixable with `--fix`)
- **Untracked def sorrys**: sorry'd definitions with no `blocks[]` entries (invisible cascade risk)

#### Type Signature Drift (`signature-registry.py`)

Prevents the session-051 attack vector: weakening a type signature to make a sorry disappear. Snapshots all type signatures to `.signature-registry` and compares against the previous session. Detection patterns:
- `true_injection` (CRITICAL): `True` appeared where it wasn't before
- `trivial_injection` (HIGH): `trivial` appeared in signature
- `exists_weakened` (HIGH): existential body significantly shortened
- `condition_removed` (MEDIUM): signature lost >50% of its length
- `forall_removed` (MEDIUM): universal quantifiers dropped

#### Sorry Documentation + Noncomputable Audit (`sorry-doc-audit.py`)

Every sorry should have a `-- SORRY STATUS:` block (see Sorry Documentation section). This script reports documentation coverage. Also checks that ItFromBit files remain computable — `noncomputable` declarations in those files violate the project's computability requirement.

#### @[csimp] / Compiler Trust Scan (`csimp-scan.sh`)

The `@[csimp]` attribute can **smuggle axioms into proofs** without `#print axioms` detecting them ([lean4#7463](https://github.com/leanprover/lean4/issues/7463)). A `@[csimp]` theorem depending on `sorry` or a false axiom silently pollutes `native_decide` proofs. This scan also checks `@[implemented_by]` and `@[extern]` (same attack surface) and counts `native_decide` usage. Currently PhysProof has 0 compiler-trust declarations but 71 `native_decide` uses.

#### #lint — All Env Linters (`run-lint.sh`)

Runs `#lint in PhysProof` which invokes ALL registered `@[env_linter]` checks from Batteries and Mathlib:
- **simpNF**: simp LHS simplified by another lemma (loops/redundancy)
- **simpVarHead**: simp lemma with variable as head symbol (never fires)
- **simpComm**: commutativity simp lemmas without proper handling
- **unusedArguments**: arguments never used in the body (skips sorry'd decls)
- **dupNamespace**: `Foo.Foo.bar` double namespaces
- **checkUnivs**: bad `max u v` universe levels
- **defLemma**: wrong declaration kind (def vs theorem)
- **synTaut**: syntactic tautologies (`∀ x, e = e`)
- **unusedHavesSuffices**: dead `have` bindings in proof terms
- **impossibleInstance**: instances with uninferrable arguments
- **docBlame**: missing docstrings
- **structureInType**: structures incorrectly in `Type` instead of `Prop`
- **vacuousDecl**: PhysProof custom linter (True conclusions)
- **checkType**: type-checking validation (Batteries)
- **nonClassInstance**: non-class instance detection (Batteries)
- **deprecatedNoSince**: deprecated items missing since version (Mathlib)
- **tacticDocs**: tactic documentation coverage (Mathlib)

Note: `mathlibStandardSet` in `lakefile.toml` already handles **syntax** linters at build time; `#lint` runs the **semantic** `@[env_linter]` checks which are separate.

#### Import Hygiene (`check-imports.sh`)

Checks for import anti-patterns:
- **Nuclear imports**: `import Mathlib` (imports entire library — should be narrowed to specific submodules)
- **Heavy imports**: files with >8 import statements
- **Duplicate imports**: same import appearing twice in a file

Currently 42 files use `import Mathlib` — these should be progressively narrowed.

#### Full Axiom Audit (`axiom-audit.sh`)

Runs a Lean metaprogram that checks `Expr.hasSorry` on the proof terms of ALL 3500+ PhysProof declarations. This is more reliable than grep-based sorry scanning because it checks the actual elaborated kernel proof terms, not source text. Cross-references with `.sorry-db` to detect **false-done** entries: declarations marked "done" in the DB whose kernel proof terms still contain sorry (typically from axiom contagion — depending on a sorry'd definition upstream).

#### Environment Replay (`envcheck.sh`) — standalone only

Uses [lean4checker](https://github.com/leanprover/lean4checker) to replay the PhysProof environment through a fresh kernel. Detects **environment hacking** — metaprogramming that corrupts the Lean `Environment` object. Builds lean4checker from source matching the project toolchain. Run via `make envcheck`.

**Connection to Lean4Lean:** `lean4checker` IS the executable frontend of Lean4Lean (Carneiro, [arXiv:2403.14064](https://arxiv.org/abs/2403.14064)). The same VExpr types and typing judgment formalized in `Foundations/Metatheory/VExpr.lean` are what `lean4checker` operates on internally. This means `make envcheck` already verifies PhysProof through Lean4Lean's verified kernel — the Metatheory module makes this connection explicit.

#### Proof Metrics (`proof-metrics.sh`) — standalone only

Measures proof term depth/complexity for proved declarations. Tracks metrics across sessions in `.proof-metrics-db`. Useful for detecting:
- **Abnormally small proofs** for complex statements (possible weakening)
- **Proof size regression** (proof getting smaller without explanation)
- **Proof-to-spec ratio** trends

#### Noncomputable Audit (`noncomputable-audit.py`)

Classifies every `noncomputable` declaration by **layer** and **reason**, enforcing the project's "It from Bit" thesis that computation should remain computable:

**Three layers:**
- **Layer 1 (Computation):** `ItFromBit/`, `CellularAutomata.lean`, `ReversibleComputation.lean` — MUST have 0 noncomputable declarations. A Layer 1 violation means the computation track has been polluted with classical analysis.
- **Layer 2 (Information Bridge):** `AlgorithmicInfo/`, `ConstructorTheory/`, `Probability/`, `QuantumDarwinism/`, `BekensteinBound.lean`, bridge targets — SHOULD favor constructive definitions. When analysis types force noncomputable, consider providing a parallel computable approximation.
- **Layer 3 (Physics):** Everything else — expected noncomputable due to analysis on ℝ, ℂ, Hilbert spaces.

**Reason classification:**
- `analysis` — Depends on ℝ, ℂ, norms, integrals (inherent, unavoidable)
- `transitive` — Inherits from noncomputable dependency
- `classical_choice` — Uses `Classical.choice`/`Classical.dec` directly (flag for Layer 2)
- `unnecessary_alias` — Type alias that may not need noncomputable (cleanup candidate)
- `sorry_dep` — Noncomputable due to sorry'd dependency

**Exit code:** Nonzero if any Layer 1 violations detected (blocks session if computation track is polluted).

#### Structure Field Audit (`structure-field-audit.py`)

Detects `True` placeholder fields in Lean structures — the gap discovered in the session-130 deep audit. Unlike `sorry` (which is tracked by sorry-scan) or `True` conclusions (which are tagged with `@[nolint vacuousDecl]`), `True` structure fields are **invisible to all other integrity checks** and silently weaken every theorem that uses the structure.

**What it catches:**
- `smooth : True := trivial` — smoothness conditions on connections, curvature, representations
- `is_horizontal : True := trivial` — geometric constraints reduced to tautology
- `charFunction : ∀ (ξ : H), True` — defining properties weakened to vacuity
- `kraft_inequality : True` — information-theoretic bounds not enforced

**Severity classification:**
- `critical` — smoothness conditions (`smooth`, `is_horizontal`, `is_smooth`), characteristic/defining properties
- `high` — inequality constraints, conservation laws
- `medium` — generic placeholders with limited downstream impact

**Tainted-done tracking:** Cross-references with `.sorry-db` to count how many "done" proofs exist in files containing `True`-field structures. These proofs may be vacuously valid.

**Exit code:** Nonzero if any critical or high findings.

#### Tautology Audit (`tautology-audit.py`)

Detects proofs that typecheck with no `sorry` but prove nothing meaningful. These inflate the "done" count without contributing mathematical progress.

**Four detection patterns:**
1. **`definitional_rfl`** — `def x := val; theorem : x = val := rfl` — unfolds a definition to itself
2. **`tautology`** — Conclusion restates one or more hypotheses (e.g., "if normalized then normalized")
3. **`placeholder_dep`** — Proof closes a `True` placeholder field with `trivial` (e.g., `horizontalLift_exists`)
4. **`trivial_existence`** — `∃ x, x = f(y)` proved by `⟨f(y), rfl⟩` — constructs what was asked for

**False-done detection:** Cross-references findings with `.sorry-db` to identify tautological proofs marked "done". These are the most actionable findings — they should be reclassified or the underlying theorems strengthened.

**Exit code:** Nonzero if any critical or high findings.

#### Instance Sorry Audit (`instance-sorry-audit.py`)

Detects sorry'd typeclass instances — the most dangerous form of axiom contagion. When Lean resolves `[InnerProductSpace ℂ X]` implicitly, it silently brings in sorry'd fields. Downstream code shows NO `sorry` but depends on unproved axioms.

**Different from `axiom-contagion.py`:**
- `axiom-contagion.py` tracks sorry'd `def` **values** that propagate downstream
- `instance-sorry-audit.py` tracks sorry'd `instance` **fields** that propagate via typeclass resolution

**What it catches:**
- `instance : InnerProductSpace ℂ X where inner := sorry; ...` — 6+ sorry'd fields
- `instance : CompleteSpace X := sorry` — entire instance sorry'd
- `instance : CompactSimpleLieGroup G where simple := sorry; ...`

**Severity classification:**
- `critical` — 3+ sorry'd fields, or fundamental typeclasses (InnerProductSpace, NormedAddCommGroup, CompleteSpace, MeasurableSpace)
- `high` — 1-2 sorry'd fields in important typeclasses

**Contagion path example:**
```
BosonNParticleSpace.instInnerProductSpace (inner := sorry, 5 more)
  ↓ [silent typeclass resolution]
BoseFockSpace instances (inferred)
  ↓
creation/annihilation operators (depend on inner product)
  ↓
freeScalarField → all Wightman axiom verifications → mass gap theorem
```

**Exit code:** Nonzero if any critical or high findings.

### Manual Audit Dimensions

Beyond the automated checks, every session should mentally audit:

**1. Translation Problems** — Does the Lean formalization faithfully capture the physics/math?
- Check type signatures against standard references (Reed & Simon, Streater & Wightman, Kobayashi-Nomizu)
- Verify operator domains are correctly tracked (the #1 source of physics bugs)
- Confirm conditions aren't over-simplified (e.g., symmetric vs self-adjoint, bounded vs unbounded)

**2. Simp Attribute Exhaustion** — Is the simplifier healthy?
- Check `@[simp]` lemmas for complex LHS patterns that could cause loops
- Verify no simp lemma has a LHS that matches a subterm of its RHS

**3. Typeclass Resolution Lag** — Are typeclass diamonds causing issues?
- Trace resolution with `set_option trace.Meta.synthInstance true` on slow files
- Watch for `NormedAddCommGroup` + `LieRing` diamond (both provide `AddCommGroup`)

### Known Audit Findings

Run `make integrity` for the full automated suite. Detailed prioritized actions are in `AUDIT-ACTIONS.md` (generated by `make session`).

#### Open Issues

**Axiom contagion (tracked by `axiom-contagion.py`):**
- `sl2c_to_lorentz` sorry poisons PoincareCover group law (PoincareGroup.lean)
- `YMConfigSpace` is sorry'd TYPE with sorry'd MeasurableSpace instance (MassGapFromOS.lean)
- `hasClassicalLimit` is too weak — doesn't connect to actual YM equations
- W6 covariance and W3 spectral condition are `True` placeholders
- `adjoint` definition sorry poisons 34 downstream declarations — single largest contagion source (C1 in AUDIT-ACTIONS.md)
- `freeScalarField` definition sorry → `free_scalar_has_mass_gap` milestone poisoned (C2)

**True placeholder fields (tracked by `structure-field-audit.py`):**
- 3 CRITICAL: `LieGroupRep.smooth`, `LieAlgValued1Form.smooth`, `LieAlgValued2Form.smooth` — smoothness conditions reduced to `True`
- 1 HIGH: `PrefixFreeSet.kraft_inequality` — information-theoretic bound not enforced
- 41 "done" proofs tainted by True-field structures

**Tautological proofs (tracked by `tautology-audit.py`):**
- `gluonRep_dim` — definitional rfl false-done
- `quantum_classical_without_LHV` restates hypotheses as conclusion

**Instance sorry contagion (tracked by `instance-sorry-audit.py`):**
- 5 CRITICAL sorry'd instances: 3 in FockSpace (BosonNParticleSpace.instCompleteSpace, FermionNParticleSpace.instNormedAddCommGroup), 2 in GrandUnification (SU(3), SU(5))
- These poison downstream code via silent typeclass resolution — no `sorry` visible at use sites

**Vacuous axiomatizations (tracked by `vacuous-axiom-audit.py`):**
- 5 structures with all-bare-Prop fields: `QuantumToClassicalChain`, `LocCovQFTTheory`, `LatticeSymmetryStatus`, `WheelerDeWittEquation`, `DigitalPhysicsDefense`
- These can be instantiated with `True` for every field, making dependent theorems trivially satisfiable
- **Lesson**: Sorry scanners catch `sorry`, vacuous scan catches `True`, but bare `Prop` fields with no constraints are invisible to all automated checks. When reviewing axiomatic structures, verify fields have mathematical content, not just types.

**False/deprecated statements (use replacements instead):**
- `haltSimulation` → use `haltSimulation_of_halt` (invalid-PC case where BF loop never terminates)
- `brainfuck_simulates_register_machine` → use `brainfuck_simulates_register_machine_from_zero` (arbitrary s₀ vs. initial)
- `kraft_counting_lemma` → use `kraft_counting_restricted` (cross-length overcounting fixed)
- `martin_lof_random_incompressible` backward direction: MLRandom s is vacuously false for ALL sequences (singletonTest construction)
- `stepApprox_succ`: legacy from integer-grid era, needs reformulation

#### Resolved Issues (historical context)

- **Session 051 — vacuous True attack:** 11 declarations were marked "done" that were actually `True` proofs. Now prevented by `signature-registry.py` drift detector.
- **Session 133 — HorizontalPath.is_horizontal:** upgraded from `True` placeholder to real ODE condition ω(dγ̃/dt) = 0
- **Session 133 — Boson/Fermion instInnerProductSpace:** eliminated via `InnerProductSpace.ofCore` (12 sorry tokens removed)
- **Session 133 — JacobsonAxioms:** restructured from 4 bare `Prop` fields to genuine `SymBilinForm` + `ClausiusOnAllHorizons`
- **Session 133 — horizontalLift_exists:** correctly re-sorry'd after True placeholder fix
- **Session 134 — ym_exponential_decay:** proved (was malformed in session 133, fixed and proved)
- **Session 143 — Full project security audit:** 22 fixes across dashboard (XSS sanitization, rate limiting, path validation, `Promise.all()` for KV writes, responsive modals), scripts (API key exposure in `ps aux`, sorry-db corruption prevention with backup/restore, silent pipeline failure tracking, build cache race condition, stale guard enforcement, circular dep detection, shell injection in `push-dashboard.sh`, targeted env extraction in `emit.sh`), Lean (documented linter activation path for `sorryInDef`/`barePropField`), and infrastructure (`.env.example`, esbuild minification, Makefile `.PHONY` aliases)

### Physical Realism Principle

Always keep in mind: **physical realism vs mathematical abstraction**. A definition that typechecks but doesn't match the physics is worse than a sorry with the right type signature. When in doubt:
- Does a physicist reading this definition recognize their theory?
- Would this definition accept non-physical models? (If yes, add conditions.)
- Is the domain handling correct? (Unbounded operator domains are the #1 failure mode.)

### Continuous Learning

The ancillary purpose of PhysProof is to demonstrate **Continuous Learning** — each session should build on prior sessions, avoid repeating mistakes, and expand the frontier of what's been formally verified. The session journal, sorry-db, and this audit protocol are the institutional memory.

### Session Journal Requirements

Every session MUST produce `JOURNAL/session-NNN.md`. The full template is in `JOURNAL/TEMPLATE.md` (17 sections: 12 required + 5 optional). The **required minimum** (always include these):

1. **Goal** — what was targeted and why
2. **What we proved** — per agent for parallel sessions, with strategy summaries
3. **What we advanced but didn't complete** — partial progress, blockers
4. **Session audit (21 dimensions)** — report ALL integrity check results: audit scan, vacuous, axiom trace, axiom contagion, dependency graph, signature drift, sorry docs, @[csimp] scan, #lint, import hygiene, full axiom audit, environment replay, proof metrics, noncomputable audit, structure field audit, tautology audit, instance sorry audit, vacuous axiom audit, citation lint, dashboard YAML lint, proof chain lint. Include counts and any CRITICAL/WARNING findings.
5. **Sorry status changes** — with scanner count (open/done)
6. **What should happen next** — prioritized, with specific strategies
7. **What worked / what didn't** — approaches that succeeded vs failed, including error patterns
8. **Proof patterns discovered** — reusable strategies, name + when to apply + key lemma
9. **Difficulty calibration** — expected vs actual for each sorry touched
10. **Literature** — citations for each theorem proved/attempted: original source, our proof vs standard, what formalization revealed. Use WebSearch for citations.
11. **Formalization vs. textbook** — what does Lean force us to be more precise about? Dependent-type constraints, hidden hypotheses, false generalizations, definitional gaps
12. **Formalization insights** — what was surprising, counterintuitive, or deeply revealing. The computational/information angle when applicable (Wheeler's "It from Bit")

**When insights allow**, also include: How this connects to the mass gap, Predictions (tracked for calibration), Open questions, Cross-session threads, Decisions not taken. These are especially valuable for narrative (non-parallel) sessions.

<!-- AUTO-GENERATED: Current project state. Updated by scripts/update-claude-context.sh -->
<!-- Last updated: 2026-04-03T11:13:50-06:00 -->

## Current Project State

### Build
Build completed successfully.

### Sorry Stats
- Open: 130
- Done: 507 (genuine proofs)
- Vacuous: 0 (trivial/True — not real proofs)
- Ready: 129
- Blocked: 0
- Stuck: 1

### Recently Proven
- `adjoint.domain_invariant` — session 142
- `instCompactSimpleSU3` — session 142
- `instCompactSimpleSU5` — session 142
- `CPTOperator.preserves_norm` — session 141
- `wick_rotation_wightman_to_schwinger` — session 141
- `geometric_cauchy_bound` — session 141
- `integralLinearMap.map_add'` — session 134
- `integralLinearMap.map_smul'` — session 134
- `cameronMartinDensity_measurable` — session 134
- `ym_exponential_decay` — session 134
- `instCompactSimpleLieGroupSU.simple` — session 131
- `SOSimple.simple` — session 131

### Sessions Completed
       143 sessions

### Next Priority
1. **Activate sorryInDef + barePropField linters**: Add `@[nolint sorryInDef]` to ~21 known sorry'd definitions and `@[nolint barePropField]` to ~5 known bare-Prop structures, then uncomment the `#lint` line in PhysProof.lean
2. **SpectralMeasure top targets**: norm_sq_stepApprox_diff_le, integralDomain_dense, stepApprox_convergence, cauchySeq_truncIntegrals (each unblocks 6)
3. **True smoothness placeholders**: LieGroupRep.smooth, LieAlgValued1Form.smooth, LieAlgValued2Form.smooth
4. **Dashboar

<!-- GSD:project-start source:PROJECT.md -->
## Project

**PhysProof Paradigm Page**

A new dedicated page at `physproof.thisness.us/paradigm` that explains and demonstrates "empirically-certified formal physics" — the research methodology PhysProof pioneers. The page is primarily data-driven: it pulls live data from the codebase (sorry-db, validation files, axiom traces, contagion chains) to show the trust hierarchy, empirical coverage, validation results, and axiom health in an explorable, interactive format. Accessible to curious outsiders but deep enough for researchers to engage seriously.

**Core Value:** Every claim on the page must be backed by live codebase data — the page IS the evidence for the methodology it describes.

### Constraints

- **Tech stack**: Cloudflare Worker (JS), KV store for data, client-side rendering — same as existing dashboard
- **Data freshness**: Updated via `push-dashboard.sh` during `make end` — not real-time, but current as of last session close
- **Page weight**: Must load fast — progressive rendering, lazy-load heavy data sections
- **Accessibility**: Both researchers and curious outsiders must find value — narrative guides the data, data proves the narrative
<!-- GSD:project-end -->

<!-- GSD:stack-start source:codebase/STACK.md -->
## Technology Stack

## Languages
- Lean 4 v4.29.0-rc6 — All mathematical formalization (142 files, ~85,500 lines in `PhysProof/`)
- Toolchain file: `lean-toolchain` (`leanprover/lean4:v4.29.0-rc6`)
- Python 3.14.3 — All tooling scripts (44 scripts, ~25,000 lines in `scripts/`)
- JavaScript (ES2022) — Dashboard Cloudflare Worker (~15,500 lines in `dashboard/src/`)
- Bash — Build automation, CI glue, emit scripts (~30 scripts in `scripts/`)
## Runtime
- Runtime: Lean 4 v4.29.0-rc6 (compiled via `elan 4.2.0`)
- Build system: Lake 5.0.0 (Lean's native package manager)
- Lockfile: `lake-manifest.json` (present, committed)
- Oleans: Pre-built Mathlib oleans fetched via `lake exe cache get` (critical — compiling from source takes hours)
- Runtime: Node.js v25.8.1
- Used for: Dashboard build, Puppeteer smoke tests, Claude Code hooks
- Runtime: Python 3.14.3 (system)
- No virtual environment or requirements.txt — scripts use stdlib + `psutil` (for sysmetrics)
- All Python scripts are standalone, loaded via `python3` invocations in Makefile/bash
## Frameworks
- Mathlib v4.29.0-rc6 — Standard Lean4 math library (the foundation for all formalization)
- Lean-QuantumInfo (local fork) — Quantum information theory library, path-linked at `../Lean-QuantumInfo`
- Lake 5.0.0 — Lean package manager and build system, config in `lakefile.toml`
- esbuild 0.25.12 — Bundles dashboard Worker JS (`dashboard/esbuild.config.mjs`)
- GNU Make — Top-level automation (`Makefile`, ~343 lines, 40+ targets)
- Puppeteer 23.x — Dashboard smoke tests (`tests/dashboard-smoke.js`)
- No Lean-specific test framework — tests are `#check`, `example`, and `assert_no_sorry` guards in Lean source
- Cloudflare Workers — Serverless JS runtime for the dashboard
- Cloudflare KV — Key-value store for all dashboard state (namespace: `PHYSPROOF`)
- Wrangler 4.80 — Local dev server and deployment tool
## Key Dependencies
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
- `esbuild` ^0.25.12 — JS bundler (devDependency)
- `wrangler` 4.80 — Cloudflare Workers CLI (devDependency)
- `puppeteer` ^23.0.0 — Headless Chrome for dashboard smoke tests
- `psutil` — System metrics collection (`scripts/emit-sysmetrics.py`)
- `json`, `re`, `glob`, `subprocess`, `urllib` — Standard library (all scripts)
- `op` (1Password CLI) 2.32.1 — Secrets retrieval for Cloudflare deployment
- `curl` — HTTP requests to dashboard API, Cloudflare API, Hypothesis API
- `git` — Version control, worktree management for parallel sessions
- `flock` — Build serialization (`scripts/lake-build.sh`)
- `lean4checker` — Environment replay verification (built from source matching toolchain)
## Configuration
- `.env` file present at project root — contains dashboard sync keys, API tokens
- Required vars (names only): `PHYSPROOF_DASH_URL`, `PHYSPROOF_SYNC_KEY`, `HYPOTHESIS_API_TOKEN`, `CLAUDE_SESSION_KEY`, `CLAUDE_ORG_ID`
- `.build-clean-stamp` — Timestamp marker for build cache (skip rebuild if no `.lean` changes)
- `.lake-build.lock` — Lockfile for concurrent build serialization via `flock`
- `.last-build-output` — Full build log from most recent `lake build`
- `.sorry-db` — Sorry tracking: status, difficulty, dependencies, blocked_by
- `.audit-db` — Integrity audit findings with severity scores
- `.references-db` — Academic references extracted from Lean docstrings
- `.signature-registry` — Type signature snapshots for drift detection
- `.contagion-db` — Axiom contagion graph (sorry'd definitions poisoning downstream)
- `.proof-metrics-db` — Proof term depth/complexity tracking across sessions
- `.narratives-db` — Cached AI-generated narratives per file
- `.papers-db` — Cached AI-generated mathematical papers
- Session hooks: GSD update check, worktree pruning, briefing ingestion enforcement
- PostToolUse hooks: HTML validation, Lean env check, GSD context monitor
- PreToolUse hooks: sorry-db guard (blocks premature status changes), GSD prompt guard
- Stop hooks: mid-session checkpoint (warns on 2+ hours with 0 commits/emits)
## Platform Requirements
- Linux (x86_64) — primary development platform (CachyOS, kernel 6.19.7)
- elan for Lean toolchain management
- Node.js 25+ for dashboard dev
- Python 3.12+ for tooling scripts
- 1Password CLI (`op`) for deployment secrets
- ~32GB RAM recommended (Lean compilation is memory-intensive)
- btrfs filesystem recommended (near-instant worktree copies via reflink)
- Cloudflare Workers — serverless, globally distributed edge runtime
- Cloudflare KV — distributed key-value storage
- Domain: `physproof.thisness.us` (routed through Cloudflare zone)
- Deployed via Cloudflare REST API (not `wrangler deploy`) using 1Password-retrieved API key
- SourceHut (`git.sr.ht:~thisness-us/PhysProof-alpha`) — filtered mirror (Lean source, journals, config only)
<!-- GSD:stack-end -->

<!-- GSD:conventions-start source:CONVENTIONS.md -->
## Conventions

## Naming Patterns
- PascalCase for Lean module files: `SpectralMeasure.lean`, `BellTheorem.lean`, `WickRotation.lean`
- Module paths mirror directory hierarchy: `PhysProof/Analysis/UnboundedOperator/Basic.lean` maps to `PhysProof.Analysis.UnboundedOperator.Basic`
- Related files grouped in subdirectories by topic: `UnboundedOperator/{Basic,Adjoint,Spectrum,SpectralMeasure,SpectralTheorem,StonesTheorem,Semigroup}.lean`
- CamelCase: `UnboundedOperator`, `OrthogonalProjection`, `WickRotation`, `LocalHiddenVariableModel`
- Typeclasses and structures share the same CamelCase convention
- Compound adjectives in type names: `CompactSimpleLieGroup`, `OperatorValuedDistribution`
- camelCase with dot namespacing: `UnboundedOperator.graph`, `OrthogonalProjection.apply_apply`
- Predicate names use `Is` prefix: `IsClosed`, `IsClosable`, `IsSymmetric`, `IsSelfAdjoint`, `IsCore`, `IsExtensionOf`
- Theorem names follow Mathlib snake_case: `spectrum_real`, `chsh_inequality`, `hellinger_toeplitz`
- Private helpers: `private def`, `private theorem` with descriptive names
- `h`-prefix for proof hypotheses: `(hsa : T.IsSelfAdjoint)`, `(hm : 0 < m)`, `(hclosed : T.IsClosed)`
- Descriptive suffixes: `hb0`, `ha1`, `hPx`, `hdom`, `hST`
- Bound variables: `(a b : ℕ)`, `(l : model.Lam)`, `(x y : H)`
- Universe-polymorphic Hilbert spaces: `variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]`
- Use `Type*` for universe polymorphism, not concrete universe levels
- Implicit variables with `{}`, explicit with `()`
## Code Style
- No project-level formatter enforced (Lean4 does not have a canonical formatter)
- `autoImplicit = false` and `relaxedAutoImplicit = false` in `lakefile.toml` globally
- Per-file `set_option autoImplicit false` and `set_option relaxedAutoImplicit false` used in files that predate the global setting or need explicit control
- Line width: informal ~100 character target, no hard enforcement
- Indentation: 2 spaces for proof blocks, consistent with Mathlib
- `weak.linter.mathlibStandardSet = true` in `lakefile.toml` enables Mathlib syntax linters at build time
- Custom compile-time linter in `PhysProof/Linter.lean`:
- Suppress with `@[nolint vacuousDecl]` for known exceptions (currently ~30 files use this)
- Mathlib env_linters run via `make lint` / `#lint in PhysProof`: simpNF, unusedArguments, dupNamespace, checkUnivs, synTaut, impossibleInstance, docBlame, etc.
- Use `set_option maxHeartbeats 800000 in` (scoped to single declaration) for complex proofs
- Used extensively in `PhysProof/Algebra/LieGroup/CompactSimple.lean` (heartbeats up to 6400000 for matrix computations)
- `set_option maxRecDepth 4096` only when deeply nested recursion is unavoidable
## File Structure Convention
## Import Organization
- No path aliases used; all imports use full module paths
- `import Mathlib` is a "nuclear option" for debugging — 42 files currently use it and should be narrowed
## Docstring Convention
## Physics context
- Δ > 0 means the theory has massive particles (mass ≥ Δ)
- Δ = 0 means the theory has massless excitations
## Mathematical properties
- For bounded self-adjoint operators, the gap can be computed from the spectrum
- For unbounded operators, we use the spectral measure to define it -/
## Sorry Documentation
- `SORRY STATUS:` (always)
- `DIFFICULTY:` (always)
- `STRATEGY:` (how to prove it)
- `REFERENCE:` (textbook/paper citation)
- `DEPENDENCIES:` (what must be done first)
- `ESTIMATED EFFORT:` (time estimate)
- `SORRY STATUS: N/A (this is a Prop definition, no proof needed)` for definitional props
- `SORRY STATUS: STATEMENT BUG — <description>` for incorrect statements
- `SORRY STATUS: Mathlib blocker — requires <missing infrastructure>` for upstream gaps
## Error Handling
- No exceptions — Lean4 proofs are total. Partial functions return `Option` or require proof of preconditions
- Use `by_cases` for case splits on decidable propositions
- Fuel-bounded computation: `BFInterpreter` uses `(fuel : ℕ)` to guarantee termination
- Sorry as honest failure marker: never fake a proof, always leave `sorry` with documentation
- Mark definitions `noncomputable` proactively for anything depending on `Classical.choice`, ℝ, ℂ, limits, integrals
- Layer 1 (Computation) files in `Foundations/ItFromBit/` MUST remain computable — 0 `noncomputable` allowed
- Layer 2 (Information Bridge) files SHOULD prefer constructive definitions
- Layer 3 (Physics/Analysis) files are expected to be noncomputable
- Enforced by `scripts/noncomputable-audit.py`
## Assert-No-Sorry Guards
- Auto-generated by `scripts/generate-guards.py` from `.sorry-db` status=done entries
- Requires `import Mathlib.Util.AssertNoSorry`
- Guards are auto-skipped for declarations transitively poisoned by sorry'd definitions (computed from `.contagion-db`)
- Build fails if a guarded declaration regresses to sorry
## @dashboard YAML Header
## Module Documentation Pattern
## Main definitions
* `PhysProof.TypeName` -- description
* `PhysProof.TypeName.method` -- description
## Main results
* `theorem_name` -- statement in words
## Connection to Yang-Mills
## @audit Tags
## Proof Style
#check @UnboundedOperator.IsSymmetric
#check @UnboundedOperator.IsSelfAdjoint
#eval hasGap [0, 5, 6]   -- expected: true
#eval runBF "+++[.-]"     -- expected: some [3, 2, 1]
## Validation Files
- Each test file imports the relevant theory module and experimental data
- `Measurement` structure encodes value +/- uncertainty with citation
- Generic lemmas like `violates_lhv_of_lower_gt_two` provide reusable proof patterns
- `norm_num` discharges concrete numerical bounds
<!-- GSD:conventions-end -->

<!-- GSD:architecture-start source:ARCHITECTURE.md -->
## Architecture

## Pattern Overview
- Three conceptual layers (Computation, Information Bridge, Physics) connected by a self-referential bootstrap
- Seven parallel development tracks converging at `Targets/YangMillsMassGap.lean`
- Every `.lean` file carries a `@dashboard` YAML header that feeds a live dashboard, sorry-db, and dependency graph
- Mathlib-first: external definitions reused, never redefined; PhysProof extends Mathlib types
- `sorry` as typed interface: each `sorry` carries the correct type signature, making it a machine-readable research goal
- 21-dimensional automated integrity system prevents regressions across sessions
## Layers
- Purpose: Establish the minimal computational substrate and prove it Turing-complete
- Location: `PhysProof/Foundations/ItFromBit/`, `PhysProof/Foundations/CellularAutomata.lean`, `PhysProof/Foundations/ReversibleComputation.lean`
- Contains: BF syntax/semantics/interpreter, Turing completeness proof (via register machine simulation), gap detector programs, cellular automata, reversible gates (Fredkin, Toffoli, Bennett)
- Depends on: Mathlib computability (TuringMachine, Primrec)
- Used by: Layer 2 (algorithmic info, constructor theory), `Targets/ItFromBitBridge.lean`, `Targets/DigitalPhysicsBootstrap.lean`
- MUST remain computable (no `noncomputable` declarations allowed in this layer)
- Purpose: Formalize the information-theoretic concepts that link computation to physics
- Location: `PhysProof/Foundations/AlgorithmicInfo/`, `PhysProof/Foundations/ConstructorTheory/`, `PhysProof/Foundations/Probability/`, `PhysProof/Foundations/QuantumDarwinism/`, `PhysProof/Foundations/ComputableAnalysis/`, `PhysProof/Foundations/Pregeometry/`, `PhysProof/Foundations/Metatheory/`
- Contains: Kolmogorov complexity, Solomonoff prior, constructor theory tasks, Martin-Lof randomness, Born rule derivation, quantum Darwinism (density operators, einselection, redundancy, spectrum broadcast, envariance), computable reals, certified approximation, neural approximation, causal sets, tensor networks, Regge calculus, Lean4Lean verified types
- Depends on: Layer 1 (BF, Turing completeness), Mathlib analysis/measure theory, Lean-QuantumInfo library
- Used by: Layer 3 (Bekenstein bound, Bell theorem), `Targets/` capstone files
- SHOULD favor constructive definitions; `noncomputable` acceptable when forced by analysis types
- Purpose: Formalize mathematical physics from spectral theory through QFT to the Yang-Mills mass gap
- Location: `PhysProof/Analysis/`, `PhysProof/Geometry/`, `PhysProof/Algebra/`, `PhysProof/Physics/`
- Contains: Unbounded operators, spectral measures, PVMs, spectral theorem, Stone's theorem, C0-semigroups, distributions, Schwartz space, fiber bundles, gauge theory, Lie groups, Lagrangian/Hamiltonian mechanics, Wightman axioms, Fock space, constructive QFT pipeline, GUT models
- Depends on: Mathlib (InnerProductSpace, MeasureTheory, Topology, LinearAlgebra), Layer 2 (information bounds)
- Used by: `Targets/YangMillsMassGap.lean` and related target files
- Expected `noncomputable` throughout (analysis on R, C, Hilbert spaces)
- Purpose: State the final theorems that all other layers build toward
- Location: `PhysProof/Targets/`
- Contains: Yang-Mills mass gap theorem, lattice and Euclidean strategy files, It-from-Bit bridge, spectral gap hierarchy/undecidability, digital physics bootstrap, neural verification, holographic entropy, pregeometry target, grand unification, constructive proof chain DAG
- Depends on: All three layers
- Used by: Nothing (these are the leaf goals)
- Purpose: Encode experimental physics data and prove formal consistency with theoretical predictions
- Location: `PhysProof/Validation/`
- Contains: `Measurement` structure (rational value + uncertainty + citation), `consistentWith` predicate, `TestablePrediction` typeclass, 17 specific tests (Bell, Bekenstein, Higgs, W boson, glueball, CMB, etc.)
- Depends on: `PhysProof/Physics/Quantum/BellTheorem.lean`, `PhysProof/Validation/Measurement.lean`, Mathlib rationals/intervals
- Used by: Nothing directly (validation is a parallel cross-check, not a dependency of the main proof chain)
- Purpose: Custom Lean4 `@[env_linter]` checks run at build time
- Location: `PhysProof/Linter.lean`
- Contains: `vacuousDecl` (catches `True` conclusions), `sorryInDef` (opt-in: catches sorry in def bodies), `barePropField` (opt-in: catches bare `Prop` structure fields)
- Must be imported FIRST in `PhysProof.lean` so the linter is registered before other modules
## Data Flow
- `.sorry-db` (1.4MB JSON): Master database -- 637 sorry entries with status, difficulty, dependencies, attempt history; 150 dashboard nodes with phase/label/body; per-phase statistics
- `.contagion-db` (10KB JSON): Axiom contagion graph -- sorry'd definitions and their downstream poison chains
- `.signature-registry` (972KB): Type signature snapshots for drift detection across sessions
- `.audit-db` (43KB JSON): `@audit` tag findings with severity scores
- `.references-db` (128KB JSON): Cross-reference graph between declarations
- `.proof-metrics-db`: Proof term depth/complexity tracking
- `JOURNAL/activity.log`: Append-only activity log
- `JOURNAL/session-NNN.md`: Per-session narrative (141 sessions as of 2026-04-03)
## Key Abstractions
- Purpose: Linear operators on dense subdomains of Hilbert spaces -- the mathematical foundation for quantum observables
- Definition: `PhysProof/Analysis/UnboundedOperator/Basic.lean` -- structure with dense domain submodule + linear map
- Key types: `UnboundedOperator`, `IsClosed`, `IsClosable`, `IsCore`, `IsSymmetric`, `IsSelfAdjoint`
- Pattern: Domain-aware operator algebra; composition requires explicit domain intersection
- Dependency chain: Basic -> Adjoint -> Spectrum -> SpectralMeasure -> SpectralTheorem -> StonesTheorem, Semigroup
- Purpose: Package all 7 Wightman axioms into a single structure defining a rigorous QFT
- Definition: `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean`
- Key types: `WightmanTheory`, `hasMassGap`, `isNontrivial`, `isNonGaussian`, `hasClassicalLimit`
- Pattern: Structure with fields for each axiom (W0-W7) plus derived predicates
- Depends on: `PoincareGroup.lean` (symmetry group), `OperatorValuedDistribution.lean` (field operators), `SpectralMeasure.lean` (spectrum)
- Purpose: Machine-readable metadata embedded in every `.lean` file, driving the dashboard graph and sorry-db
- Pattern: `/- @dashboard ... ---` block at the top of each file containing `id`, `label`, `phase`, `difficulty`, `blocks`, `blockedBy`, `desc`, `ref`, `links`, optional `milestone`, `relevance`, `diffRationale`, `integrity`, `findings`, `contagion`
- Parsed by: `scripts/sorry-scan.sh` (via embedded Python)
- Consumed by: Dashboard graph (150 nodes), sorry-db dependency resolution, target ranking
- Purpose: Encode experimental physics data with uncertainty and citation metadata
- Definition: `PhysProof/Validation/Measurement.lean`
- Key types: `Measurement` (rational value + uncertainty + citation), `consistentWith` predicate
- Pattern: The Lean file IS the database -- every number is traceable to a published paper via fields
- Purpose: The 10-step chain from lattice gauge theory to Yang-Mills mass gap
- Definition: `PhysProof/Targets/ConstructiveProofChain.lean` (DAG), individual steps in `PhysProof/Physics/QFT/Constructive/*.lean`
- Pattern: Each step is a `ProofStep` with module, status, and dependency links
- Chain: Lattice -> Transfer Matrix -> Cluster Expansion -> Thermodynamic Limit -> RG -> Continuum Limit -> Wick Rotation -> OS Reconstruction -> Non-Triviality -> Mass Gap
## Entry Points
- Location: `PhysProof.lean`
- Triggers: `lake build` / `lake build PhysProof`
- Responsibilities: Imports all 142 `.lean` files in dependency order (Linter first, then Foundations, Validation, Algebra, Geometry, Analysis, Physics, Targets); runs `#lint only vacuousDecl in PhysProof` at the end
- Location: `Makefile`
- Triggers: User commands (`make session`, `make build`, `make end`, etc.)
- Responsibilities: Orchestrates the full session lifecycle, integrity checks, dashboard operations, and publishing
- Key targets: `session` (start), `end`/`superend` (close), `parallel` (multi-agent), `build`, `scan`, `targets`, `integrity` (20 checks), `deploy`, `regenerate`
- Location: `scripts/start-session.sh`
- Triggers: `make session`
- Responsibilities: Build with caching, sorry scan, 21 integrity checks (2 parallel waves + overlap), lean source snapshot, briefing assembly to `.session-briefing.md`
- Location: `scripts/end-session.sh`
- Triggers: `make end MSG="..."`
- Responsibilities: Phase A (10 parallel integrity jobs) -> Phase B (guards, context update, journal validation) -> Phase C (worktree cleanup) -> Phase D (commit + push) -> Phase E (dashboard sync + emit)
- Location: `dashboard/src/index.js`
- Triggers: HTTP requests to `physproof.thisness.us`
- Responsibilities: Serves graph view (`/`), live feed (`/live`), learn view, API endpoints (`/api/sync`, `/api/events`, `/api/state`, `/api/journals`), RSS feed (`/feed.xml`), OG image, fonts, privacy page
## Error Handling
- Build errors: `scripts/lake-build.sh` captures all errors, `lean-oracle.sh` provides rich diagnostics for specific modules
- Session integrity gates: `make end` Phase A checks catch regressions BEFORE commit (vacuous regression, signature drift, new contagion, false-done, True placeholder fields)
- Script-level: `set -euo pipefail` in all bash scripts; Python scripts exit nonzero on critical/high findings
- Dashboard: Try/catch in Worker fetch handler, graceful fallbacks for missing KV data
- Retry protocol: Autonomous close-out retries each step up to 2 times; sr.ht sync is non-blocking
## Cross-Cutting Concerns
- `JOURNAL/activity.log`: Append-only session activity
- `JOURNAL/session-NNN.md`: Structured narrative per session (12+ required sections)
- `scripts/emit.sh`: Real-time events to dashboard live feed (15-25 per session target)
- Build-time: `#lint only vacuousDecl in PhysProof` in root import
- Session-time: 21-dimensional integrity suite (20 standalone + axiom trace)
- Commit-time: `make end` gates on integrity checks
- Continuous: `scripts/signature-registry.py` tracks type signature drift across sessions
- Dashboard sync: `PHYSPROOF_SYNC_KEY` in `.env` (HTTPS-only)
- Deployment: Cloudflare API key via 1Password
- sr.ht mirror: SSH key (non-blocking on failure)
- Lean-level: Mathlib v4.29.0-rc6, Lean-QuantumInfo (local fork), `autoImplicit = false`
- Script-level: Python 3 (json, re, os, sys, glob), bash, git, curl
- Dashboard: esbuild, wrangler (Cloudflare Workers CLI)
- Testing: Puppeteer (dashboard smoke test)
## Module Dependency Topology
```
```
- Tracks A + C -> WightmanAxioms (Phase 3)
- WightmanAxioms + Track B + Physics/Classical -> YangMillsMassGap (Phase 5)
- Track D + Track E -> ItFromBitBridge, DigitalPhysicsBootstrap
- All tracks -> GrandUnification (Phase 9 capstone)
<!-- GSD:architecture-end -->

<!-- GSD:workflow-start source:GSD defaults -->
## GSD Workflow Enforcement

Before using Edit, Write, or other file-changing tools, start work through a GSD command so planning artifacts and execution context stay in sync.

Use these entry points:
- `/gsd:quick` for small fixes, doc updates, and ad-hoc tasks
- `/gsd:debug` for investigation and bug fixing
- `/gsd:execute-phase` for planned phase work

Do not make direct repo edits outside a GSD workflow unless the user explicitly asks to bypass it.
<!-- GSD:workflow-end -->

<!-- GSD:profile-start -->
## Developer Profile

> Profile not yet configured. Run `/gsd:profile-user` to generate your developer profile.
> This section is managed by `generate-claude-profile` -- do not edit manually.
<!-- GSD:profile-end -->
