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

If a sorry has survived 2+ sessions unproved, **verify the statement before attempting again**. Check `.sorry-db` attempt history with `python3 scripts/attempt-log.py <name> --show`. Check prior knowledge with `python3 scripts/target-knowledge.py --name <name>`. For deeper context, run `python3 scripts/research-target.py <name>` to generate search queries.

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

Add a brief `-- NOTE:` comment with the sorry. The `.sorry-db` auto-tracks structured metadata (difficulty, strategy, attempts, dependencies, known_elaborator_errors, missing_typeclasses, required_mathlib_imports). For manual enrichment: `python3 scripts/attempt-log.py <name> --session N --strategy "..." --result fail --reason "..." --key-error "..."`.

After attempting a sorry, **recalibrate its difficulty** — sessions consistently find ratings wrong (TRIVIAL→HARD, HARD→proved-in-30-lines). Run `make calibrate`. The `--key-error` flag captures the specific Lean error message so future sessions see it as a dead end.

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

Each session builds on prior sessions. The session journal, sorry-db, contagion-db, and audit protocol are the institutional memory. After every session, recalibrate difficulty ratings and document what worked/failed.

Three scripts form the per-target knowledge system:
- **`target-knowledge.py`** — Cross-references journals + activity log to build per-sorry knowledge bundles (dead ends, patterns, questions, errors). Auto-included in session briefing.
- **`extract-session-errors.py`** — Mines build logs + journals to populate `known_elaborator_errors`, `missing_typeclasses`, `required_mathlib_imports` in sorry-db. Auto-runs in `make end`.
- **`research-target.py`** — Generates targeted search queries (Mathlib docs, arXiv, prior formalizations). On-demand: `python3 scripts/research-target.py <name>`.

## Reference Documents

Detailed reference material in `docs/`. Read on demand:

- **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)** — Directory tree, conceptual architecture (3 layers + bootstrap), build order (8 parallel tracks), phase descriptions (0-9)
- **[docs/SESSION-PROTOCOL.md](docs/SESSION-PROTOCOL.md)** — Session lifecycle (`make session`/`end`/`superend`), close-out protocol, journal requirements (3 acts + reference), workflow commands, hooks
- **[docs/PARALLEL-SESSIONS.md](docs/PARALLEL-SESSIONS.md)** — Architecture, sub-agent template, journal format, post-parallel checklist, constraints
- **[docs/AUDIT-PROTOCOL.md](docs/AUDIT-PROTOCOL.md)** — 21-dimension integrity system, audit script details, build-gated linters, known findings, resolved issues
- **[docs/DASHBOARD-GUIDE.md](docs/DASHBOARD-GUIDE.md)** — Dashboard operations, smoke test, deploy pipeline, live feed emit protocol (event types + examples)
- **[docs/GOTCHAS.md](docs/GOTCHAS.md)** — Lean4/Mathlib pitfalls, PhysProof-specific traps, physics formalization gotchas
- **[docs/FRONTIER-RESEARCH.md](docs/FRONTIER-RESEARCH.md)** — Survey of 6 frontier areas (GR, RH, Hodge, constructive QFT, confinement, quantum gravity): existing formalizations, dependency trees, PhysProof readiness

<!-- AUTO-GENERATED: Current project state. Updated by scripts/update-claude-context.sh -->
<!-- Last updated: 2026-04-07T20:52:44-06:00 -->

## Current Project State

### Build
Build completed successfully.

### Sorry Stats
- Open: 120
- Done: 546 (genuine proofs)
- Vacuous: 0 (trivial/True — not real proofs)
- Ready: 118
- Blocked: 0
- Stuck: 2

### Recently Proven
- `stepApprox_eq_of_proj_Ico_eq` — session 157
- `poincareAction` — session 155
- `vacuum_invariant` — session 155
- `spectralCondition` — session 155
- `massGap_equivalence` — session 154
- `OS_timeSemigroup` — session 154
- `dispatchBlock_matching_decBranch_otherCells` — session 153
- `processAllDispatchBlocks_dec` — session 153
- `singleStepSimulation` — session 153
- `multiStepSimulation` — session 153
- `brainfuck_simulates_register_machine_from_zero` — session 153
- `spectralMeasure_unique` — session 153

### Sessions Completed
       159 sessions

### Next Priority
1. **`weighted_stepFun_L2_convergence`** (PVMIntegration.lean:~1801) — The ONE remaining sorry for the inner CauchySeq. Needs dyadic martingale convergence (`Submartingale.exists_ae_tendsto_of_bdd`), dominated convergence, and sum↔integral bridge. Hard, ~100 lines.

2. **File reorganization** — Move `weighted_stepFun_L2_convergence` and `cauchySeq_stepApprox_measurable_fixed` above `stepApprox_convergence` to eliminate the duplicate sorry. Medium (refactoring).

3. **Sylvester's law of inertia**
