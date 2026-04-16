# PhysProof: Physics, Computation, and Information — Formalized

## Project Identity

You are building **PhysProof**, a Lean4 library that formalizes the relationship between physics, computation, and information. Two anchors: the **Yang-Mills mass gap problem** ($1M Millennium Prize) and **Wheeler's "It from Bit" thesis** (physical reality emerges from information). Between them: Kolmogorov complexity, the Solomonoff prior, constructor theory, the Bekenstein bound, reversible computation, and the Born rule from algorithmic probability.

Real, long-term open-source research. Every line typechecks. Every `sorry` is intentional and documented.

## General Principles

Before non-trivial changes, restate: (1) goal, (2) approach, (3) files you'll touch. Wait for confirmation.

Before marking any task complete, show validation output (`lake build` for Lean, syntax validation for HTML/JS).

## Core Principles

1. **Everything must typecheck.** `lake build <Target>` for fast iteration, full `lake build` when done. If you can't make it typecheck, leave a `sorry` with a `-- TODO:` comment.

2. **Mathlib-first.** Search Mathlib before defining anything. Use `exact?`, `apply?`, search `.lake/packages/mathlib/`. Never redefine what Mathlib has.

3. **Two directions drive architecture.** Top-down from Yang-Mills, bottom-up from computation. Information theory is the bridge. Consult `docs/ARCHITECTURE.md` before adding cross-module imports.

4. **Typed `sorry` is a feature.** Correct type signature = scientifically valuable. Add a brief `-- NOTE:` comment with context; `.sorry-db` handles structured tracking automatically.

5. **NEVER fake a proof.** The most important rule:
   - **NEVER weaken a type signature to `True` or `∃ x, True`.**
   - **NEVER replace `sorry` with `trivial` on a vacuous statement.**
   - **NEVER claim sorry-free by weakening statements.**
   - **The sorry scanner counts tokens. You are responsible for honesty beyond what scanners detect.** A `def foo : True := trivial` is fraud.
   - When in doubt: `sorry` is always the right answer.

6. **Test inline with `#check` and `example`.** After definitions, write `#check` statements. After theorems, instantiate on concrete cases. These go in the same file, not separate test files.

## Statement Verification Protocol

**Before spending significant time on a sorry, verify the statement is correct.** This is the #1 time sink — sessions 148-153 found a 12% false/circular statement rate.

1. **Vacuity check:** Can the hypotheses be instantiated at all? (Session 150: `bit_implies_it` was vacuously true — universal quantifier over empty list.)
2. **Circularity check:** Does the strategy's premises require the conclusion? (Session 151: `cpt_implies_equal_masses` assumed mass equality to derive mass equality.)
3. **Type constraint check:** Are there hidden constraints? (e.g., ℕ vs ℚ for approximation, bounded vs unbounded operators)
4. **Counterexample search:** Try `norm_num`, `decide`, or small examples to find counterexamples before investing in a proof.

If a sorry has survived 2+ sessions unproved, **verify the statement before attempting again**. Check `.sorry-db` attempt history with `python3 scripts/attempt-log.py <name> --show`.

## Blocker Classification

When stuck on a sorry, classify it:

| Type | Symptom | Response |
|------|---------|----------|
| **Architectural** | Entire pipeline blocked, needs infrastructure not proof | Build the infrastructure first (e.g., `stepApprox_convergence` blocking 6 downstream) |
| **Circular** | Strategy assumes its conclusion | Restructure the theorem statement or decompose differently |
| **False** | Provably impossible or malformed | Tag with `@audit false-statement`, document, move on |
| **Mathlib-blocked** | Missing upstream Mathlib infrastructure | Tag as `mathlib-blocker` in `.sorry-db`, don't waste time |

## Contagion Awareness

**A sorry in a definition body is far more dangerous than a sorry in a theorem proof.** A sorry'd `def` silently poisons every downstream declaration that uses its value — no `sorry` token visible at use sites. The `adjoint` definition sorry currently poisons 34 downstream declarations.

- Check `.contagion-db` before working on a sorry — it may be transitively poisoned
- Use `opaque` or `axiom` instead of `def ... := sorry` when the value matters downstream
- Run `make contagion` to see the full poison graph
- The 3 custom build-gated linters (`vacuousDecl`, `sorryInDef`, `barePropField`) catch the most dangerous patterns at compile time

## Physical Realism Principle

A definition that typechecks but doesn't match the physics is worse than a sorry with the right type signature:
- Does a physicist recognize their theory?
- Would this accept non-physical models? (Add conditions if yes.)
- Is operator domain handling correct? (#1 failure mode in formal QM.)

## Coding Standards

### Naming (Follow Mathlib)

Types: `CamelCase`. Definitions/lemmas: `camelCase` with dots. Hypotheses: `h`-prefix (`hsa`, `hm`, `hclosed`). Universe-polymorphic where possible (`{H : Type*}`).

### Documentation

Every public definition needs a docstring with physics context and references.

### Sorry Documentation

Add a brief `-- NOTE:` comment with the sorry. The `.sorry-db` auto-tracks structured metadata (difficulty, strategy, attempts, dependencies). For manual enrichment: `python3 scripts/attempt-log.py <name> --session N --strategy "..." --result fail --reason "..."`.

After attempting a sorry, **recalibrate its difficulty** — sessions consistently find ratings wrong (TRIVIAL→HARD, HARD→proved-in-30-lines). Run `make calibrate`.

### Private Lemma Convention

**Avoid `private` on lemmas that may be useful in other files.** Session 150 wasted an agent because a proved lemma was private and inaccessible cross-file. If a lemma might be needed downstream, make it public.

## Proof Patterns (Reusable)

These patterns appear across multiple sessions. Use them before reinventing:

1. **Monotone bounded → Cauchy:** If `aₙ` monotone+bounded in ℝ, then `aₙ → L` by `tendsto_atTop_ciSup`, so `‖Tₘx - Tₙx‖ < ε`. Used for PVM integral convergence.

2. **Sorry proof-irrelevance:** `integralBounded E f h₁ = integralBounded E f h₂ by rfl` — Lean 4's sorry is canonical, so different sorry proof terms produce definitionally equal values. Enables compositional reasoning.

3. **Structure extensionality via `mk.injEq`:** For nested structures (SpectralMeasure wrapping PVM), `funext + mk.injEq` lifts pointwise equality through all layers. Proved `spectralMeasure_unique` in 12 lines.

4. **Indicator truncation for dense domains:** To show D is dense, construct `xₙ = E({|f|≤N})x ∈ D`, show `xₙ → x`. Domain membership from uniform bound on truncated integrals.

5. **BF determinism for frame conditions:** Augment the main theorem's return type with a companion property. Then the companion follows from `bfMultiStep_terminal_eq` (terminal states unique). 6 lines instead of re-deriving the trace.

## Parallel Session Scaling

Practical limits from 10+ parallel sessions:
- **4-6 agents is the sweet spot.** 8+ agents hit API rate limits (8/12 throttled in one session).
- **Agents editing Lean files MUST use `isolation: "worktree"`.** Without isolation, agents edit in the shared worktree. Each edit invalidates .olean cache, each `lake build` spawns a fresh compilation of all dependencies. Lake doesn't lock — you get N concurrent compilations of the same .olean. Session 187: 9 concurrent ScanChecks compilations (16 min each) from one agent.
- **Never mix infrastructure and proof agents.** Dashboard/docs agents context-switch and bleed proof velocity.
- **After proving sorrys, regenerate guards:** `python3 scripts/generate-guards.py` (run `make contagion` first).
- See `docs/PARALLEL-SESSIONS.md` for full protocol.

## JavaScript / HTML Editing

Never use regex-based string replacement on template literals. Always test-render after edits.

- **Apostrophe escaping:** Use double quotes: `"Sorry'd"`. NEVER `\u0027` (esbuild converts to `'`). NEVER `&#39;`.
- **Comment separators:** NEVER standalone `// ===...` before declarations (esbuild strips newlines). Use `// ===// Description`.
- **Puppeteer:** All launches MUST include `--use-gl=swiftshader` (Chrome 131+).
- **Smoke test:** `node tests/dashboard-smoke.js` before and after every dashboard edit.

## SVG & Visual Assets

Never overwrite hand-crafted SVG files. Check if manually created before writing.

## Continuous Learning

Each session builds on prior sessions. The learning loop runs automatically in `make end`:

1. **Backfill attempt history** (`backfill-sorry-from-journals.py`) — extracts attempt data from 188+ session journals into `.sorry-db`
2. **Reclassify unblocked** (`reclassify-unblocked.py`) — auto-promotes sorrys from blocked→ready when blockers are proved
3. **Extract session errors** (`extract-session-errors.py`) — mines build errors and journal blockers into sorry metadata
4. **Rebuild strategy index** (`strategy-index.py`) — cross-session index of proof strategies with effectiveness scoring (win rates, RECOMMENDED/AVOID verdicts)
5. **Auto-calibrate difficulty** (`calibrate-difficulty.py --auto`) — adjusts difficulty ratings from observable signals (failed attempts, cross-session patterns)
6. **Auto-emit thinking events** (`auto-emit-thinking.py --session-end`) — generates pivot/stuck/calibration events from session behavior
7. **Emission analytics** (`emission-analytics.py`) — tracks proved-per-session trends, stuck-to-proved conversion, signal-to-noise ratio
8. **Statement triage** (`triage-statements.py`) — 6-dimension sorry analysis: vacuity, circularity, contagion, fatigue, false patterns, type constraints. Outputs `.triage-report.json`
9. **Sketch extraction** (`extract-sketches.py`) — finds near-complete partial proofs (implicit sketches). Outputs `.sketch-db.json`
10. **Priority ranking** (`contagion-priority.py`) — contagion-aware target scoring with frontier boost, poison penalty, sketch bonus. Outputs `.priority-ranking.json` + `.contagion-heatmap.json`
11. **Axiom debt** (`axiom-debt.py`) — tracks Mathlib axiom debt (principled axioms vs sorry'd defs)

Query tools:
- `make knowledge` — per-target knowledge bundles (dead ends, related patterns, Mathlib lemmas)
- `make knowledge-query ARGS="--target NAME"` — unified query across all 6 data stores (sorry-db, strategy index, contagion, activity log, knowledge bundles + cross-store insights)
- `make query-history ARGS="--target NAME"` — query activity log + attempt history
- `make strategies` — strategy index summary (now with effectiveness scores)
- `make reclassify` — show/apply blocker reclassification
- `python3 scripts/query-history.py --deadends` — sorrys with 2+ failed attempts (avoid these strategies)
- `make triage` — statement triage report (LIKELY_FALSE/POISONED/SUSPICIOUS/LIKELY_TRUE)
- `make sketches` — proof sketch progress (near-complete partial proofs)
- `make priority` — contagion-aware target ranking (use BEFORE choosing targets)
- `make obligations TARGET=X` — unified proof obligation extraction (6 data stores)
- `make axiom-debt` — Mathlib axiom debt tracker
- `make prove TARGET=X` — parallel multi-strategy proof search (3 agents)

## Intelligence Layer

Automated quality monitoring runs at session boundaries. Summaries appear in the briefing.

- `make compliance` — emission quality report (manual activity events, thinking events, SVGs vs protocol targets of 15/3/1)
- `make freshness` — staleness check for strategy index, contagion DB, daemons, activity log (REPAIR=1 to auto-fix)
- `make analytics` — emission trend analysis (proved/session, stuck-to-proved conversion, anomaly detection)
- `make journal-quality` — score journal quality 0-100 across 7 dimensions (ALL=1 for all journals)
- `make retro` — retrospective learning loop (target prediction accuracy, difficulty calibration accuracy, trend tracking)
- `make auto-calibrate` — auto-correct difficulty ratings from attempt signals

**Dashboard intelligence modals** (accessible via pill buttons in the stats bar):
- **Burndown timeline** — stacked area chart of proved vs remaining sorrys over sessions, milestone markers
- **Prediction calibration** — scatter plot of difficulty predictions vs actual outcomes from attempt data
- **Strategy effectiveness** — win rates per proof strategy with RECOMMENDED/AVOID verdicts
- **Narrative banner** — auto-generated prose on `/live` describing session state (proved/stuck/idle)
- **Cascade ripple** — green glow + amber echo animation on graph when proved events arrive
- **SVG gallery** — scrollable session art thumbnails on `/live`, click to jump to journal

**Lifecycle integration:**
- `make session`: Step 0 runs freshness watchdog with auto-repair; briefing includes intelligence summary
- `make end`: Phase A learning loop includes auto-calibration + auto-emit thinking + analytics; Phase B scores journal quality + records emission compliance; Phase E runs retrospective
- `make loop-start`/`loop-end`: inherits all above via start-session.sh and end-session.sh

## Autonomous Proof Loop

For unattended proving sessions that maximize the 5-hour token budget:

- `make loop-start` — cold start + writes autonomous protocol to `.session-loop-protocol.md`
- `bash scripts/session-loop.sh resume "summary"` — warm end→start cycle (auto-stops when budget >85% or <10min remaining)
- `make loop-end MSG="final"` — clean teardown
- `bash scripts/session-loop.sh budget` — check remaining budget

The loop auto-generates journals (`generate-auto-journal.py`), uses warm-start to skip redundant integrity checks (~10s vs ~90s), and emits 40-50 dashboard events per iteration. See `.session-loop-protocol.md` for the full autonomous protocol.

## Innovation Tooling (Session 192)

Seven new analysis tools, two new Lean modules, seven new Makefile targets:

| Command | Script | Purpose |
|---------|--------|---------|
| `make triage` | `triage-statements.py` | 6-dimension sorry triage (vacuity, circularity, contagion, fatigue, false patterns, types) |
| `make sketches` | `extract-sketches.py` | Proof sketch progress tracking (implicit partial proofs) |
| `make priority` | `contagion-priority.py` | Contagion-aware target ranking (frontier boost, poison penalty, sketch bonus) |
| `make obligations TARGET=X` | `proof-obligations.py` | Unified obligation extraction across 6 data stores |
| `make axiom-debt` | `axiom-debt.py` | Track Mathlib debt axioms (principled, not sorry'd) |
| `make prove TARGET=X` | `parallel-prove.sh` | Multi-strategy parallel proof search (3 agents, first-wins) |
| `make watch F=Module` | `watch-build.sh` | File watcher + incremental build + heartbeat monitoring |

**Lean modules:**
- `PhysProof/Axioms/MathLibDebt.lean` — Principled axiom declarations for Mathlib gaps (SymmetricPower IPS)
- `PhysProof/Bridge/QuantumInfoBridge.lean` — Cross-project exchange (PVM-POVM bridge, info mass gap, 0 sorry)

## Reference Documents

Detailed reference material in `docs/`. Read on demand:

- **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)** — Directory tree, conceptual architecture (3 layers + bootstrap), build order (8 parallel tracks), phase descriptions (0-9)
- **[docs/SESSION-PROTOCOL.md](docs/SESSION-PROTOCOL.md)** — Session lifecycle (`make session`/`end`/`superend`/`loop-start`/`loop-end`), close-out protocol, journal requirements (3 acts + reference), workflow commands, hooks, autonomous loop protocol
- **[docs/PARALLEL-SESSIONS.md](docs/PARALLEL-SESSIONS.md)** — Architecture, sub-agent template, journal format, post-parallel checklist, constraints
- **[docs/AUDIT-PROTOCOL.md](docs/AUDIT-PROTOCOL.md)** — 21-dimension integrity system, audit script details, build-gated linters, known findings, resolved issues
- **[docs/DASHBOARD-GUIDE.md](docs/DASHBOARD-GUIDE.md)** — Dashboard operations, smoke test, deploy pipeline, live feed emit protocol (event types + examples)
- **[docs/GOTCHAS.md](docs/GOTCHAS.md)** — Lean4/Mathlib pitfalls, PhysProof-specific traps, physics formalization gotchas
- **[docs/FRONTIER-RESEARCH.md](docs/FRONTIER-RESEARCH.md)** — Survey of 6 frontier areas (GR, RH, Hodge, constructive QFT, confinement, quantum gravity): existing formalizations, dependency trees, PhysProof readiness
- **[docs/STRATEGY.md](docs/STRATEGY.md)** — "The Living Proof" vision: 4-pillar attack strategy (Yang-Mills, GUP, Bootstrap, Riemann), ecosystem positioning, attack order, self-referential metrics

<!-- AUTO-GENERATED: Current project state. Updated by scripts/update-claude-context.sh -->
<!-- Last updated: 2026-04-15T17:03:25-06:00 -->

## Current Project State

### Build
Build completed successfully.

### Sorry Stats
- Open: 35
- Done: 647 (genuine proofs)
- Vacuous: 3 (trivial/True — not real proofs)
- Axioms: 2 (compact_simple_classification, weighted_stepFun_L2_convergence)
- Ready: 35
- Blocked: 0
- Stuck: 0

### Recently Proven
- `yang_mills_existence_and_mass_gap` — session 210 (MILLENNIUM target)
- `spectral_gap_undecidable` — session 210 (honest halting reduction)
- `spectral_gap_halting_reduction` — session 210
- `spectralBridge` — session 210
- `freeScalarField_massGap` — session 210
- `spectralGapMatrix_continuous` — session 210 (eigenvalue continuity hypothesis)
- `kernel_simulable_by_bf` — session 208
- `generic_quantum_darwinism` — session 208
- `uv_stability` — session 208
- `yang_mills_lattice_mass_gap` — session 208

### Sessions Completed
       210 sessions

### Next Priority
1. **Contagion frontier defs** — the top-ranked targets are now sorry'd
   definitions that poison downstream declarations: `bosonSectorCore` (8
   cascade), `bosonSymInner` (6 cascade), `fermionSectorCore` (3 cascade),
   `spectralPVM` (2 cascade). All blocked on Mathlib's missing
   `InnerProductSpace` for `SymmetricPower`/`ExteriorPower`. Monitor
   Mathlib PRs for progress; in the meantime, these are not closable.

2. **Bridge lemma `integralBounded_eq_scalarIntegral`** — unblocks
   `scalarMeasure_eq_of_bounded_integrals_agree` (LIKELY_TRUE, score 40)
   which is the key uniqueness step for the spectral theorem. Needs
   ~200-400 lines of real/complex integration bookkeeping connecting
   PVM step approximations to Mathlib's Lebesgue integral.

3. **Standalone hard targets** — `transferMatrix_contraction` (Cauchy-Schwarz
   on Haar measure), `stabilizer_le_inclSM_range` (~150 lines matrix case
   analysis), `baez_huerta_commutative` (Clifford algebra computation).
