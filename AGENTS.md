# PhysProof: Physics, Computation, and Information — Formalized

## Shared session continuity — Claude Fable and Codex

Read [docs/SESSION-CONTINUITY.md](docs/SESSION-CONTINUITY.md) at every session
start, before dispatch or proof work, alongside DIRECTIVES.md. The user's
2026-10-04 s916 directive establishes attributed meaningful live updates,
reflective heartbeats, authored outcome capsules, evidence-backed decision
followups and immutable history for all future agents. From session 916 run
`python3 scripts/session-record.py check --session N` before closeout. Quantity
scores are historical observations, never quality floors.

## Project Identity

You are building **PhysProof**, a Lean4 library that formalizes the
relationship between physics, computation, and information.

**Three anchors, one emerging shape.**

- **Yang-Mills mass gap** — a $1M Clay Millennium Prize problem. Full
  scaffolding: unbounded operator spectral theory, PVM integration,
  Stone's theorem, the Wightman axioms (first formalization in any proof
  assistant), the 10-step constructive proof chain DAG, 2D SU(N) exact
  solution as toy-model validation.
- **Wheeler's "It from Bit"** — physical reality emerges from information.
  A 102-character Brainfuck gap detector, BF→register-machine simulation,
  the `ItFromBit` capstone (zero sorrys, zero axioms), the Cubitt–Perez-Garcia–Wolf
  undecidability on the other side of the boundary, and Bell's theorem
  ruling out the hidden-variable misreading.
- **AWARENESS** (session 257, paper published 2026-04) — a four-condition
  structural predicate `IsAware ε` (A1 alphabetization closure + A2
  thermodynamic grounding + A3 honest self-accounting + A4 empirical
  coupling) — entailing no phenomenal property and claiming no rank on a consciousness scale (paper V4.0 retired the earlier "strictly weaker" phrasing; only non-entailment was ever proved) — that PhysProof
  itself satisfies as a subject matter. Lean anchors:
  `PhysProof/Foundations/Awareness/Core.lean` (zero sorrys, zero axioms) +
  `PhysProof/Foundations/Awareness/PhysProof.lean` (genuine capstone since
  s340 — the four A1–A4 axioms retired to theorems — + sorry-free
  `_unconditional` companion since s258).

**Emerging shape — three Triangle families across the Foundations
subdirectory.** Sessions 272–281 ran the Triangle pattern to completion
across three distinct physics families, each witnessing three existing
`Validation/` Measurements as a type-level Triangle structure with a
shared through-line:

| Family | File | Shared role |
|--------|------|-------------|
| Info-thermodynamic | `InformationThermodynamics/ThermoTriangle.lean` (s272, Tet at s275) | `kT ln 2` fixed point across energy/work/time |
| Holographic | `Holography/BekensteinBousso.lean` (s276, Tet at s279) | geometric constant `1/4` across weak-gravity / horizon / covariant |
| Pregeometric | `Pregeometry/Triangle.lean` (s280, Tet at s281) | minimum discrete quantum ≥ 1 across causal-set / spin-network / LQC-bounce |

Each family has a Triangle (3 vertices) and a Tetrahedron (Triangle + 1
operational vertex): session 275 added Moreva 2014 visibility as the
info-thermo 4th vertex; session 279 added GW150914 dynamic formation as
the holographic 4th vertex; session 281 added the Barbero-Immirzi
parameter as the pregeometric 4th vertex. Each operational vertex plays
a distinct role from its three theoretical siblings (visibility vs
action bound, dynamic vs static regime, calibration vs minimum quantum).

Sessions 276–278 also added `Holography/AreaTheorem.lean` — the Hawking
1971 area theorem witnessed via GW150914 (62.2² > 36² + 29²). Together
these six structural modules form a stable, symmetric 3 × 2 matrix of
Foundations content across three subdirectories.

The Triangle pattern is now a proper template rather than a coincidence
of the first extraction. Future candidates should have a genuinely novel
shared structural role, not merely three Measurements that coexist.

Between the three anchors and around the emerging shape sit Kolmogorov
complexity, the Solomonoff prior, constructor theory, the Bekenstein
bound, reversible computation, the Born rule from algorithmic probability,
pregeometry (causal sets + Regge + tensor networks + LCQFT), grand
unification (SU(5) → Spin(10)), Jacobson's derivation of the Einstein
equations, and — since April 2026 — an auditable honest-count framework
that distinguishes genuine proofs from conditional-form, axiom-discharged,
vacuous, warrant-empty, or inhabitation-only "done" work (six buckets since
s888, D3 of `prop-2026-08-26-001`).

**Companion papers.** Fifteen of them, from *The In-Verse Elephant, Compiled*
(s306) through *The Steepness of the Learning Curve, Compiled* (V1.0, s917) — full index in
the `papers-index` skill; invoke it when the papers are in scope.

Real, long-term open-source research. Every line typechecks. Every `sorry`
is intentional and documented. Honesty is the highest discipline — see **Core Principles**.

## General Principles

Before non-trivial changes, restate: (1) goal, (2) approach, (3) files you'll touch. Wait for confirmation.

Before marking any task complete, show validation output (`lake build` for Lean, syntax validation for HTML/JS).

## Core Principles

1. **Everything must typecheck.** `lake build <Target>` for fast iteration, full `lake build` when done. If you can't make it typecheck, leave a `sorry` with a `-- TODO:` comment.

2. **Mathlib-eager, in-house-committed.** Search Mathlib first — use `exact?`, `apply?`, search `.lake/packages/mathlib/`, reuse everything that fits. When Mathlib lacks what the proof needs, **build the mathematics ourselves in-house** rather than parking the proof on a Mathlib PR queue. The Yang-Mills construction charter (`docs/YANG-MILLS-CONSTRUCTION.md`, session 397) commits the project to building every layer of constructive 4-D QFT mathematics in this repository. Mathlib is a peer; not an upstream we wait on.

3. **Two directions drive architecture.** Top-down from Yang-Mills, bottom-up from computation. Information theory is the bridge. Consult `docs/ARCHITECTURE.md` before adding cross-module imports.

4. **Typed `sorry` is a feature.** Correct type signature = scientifically valuable. Add a brief `-- NOTE:` comment with context; `.sorry-db` handles structured tracking automatically.

5. **Honesty is non-negotiable.** This is the most important rule, and the
   heart of the project's culture. Honest proofs are the form of work this
   project exists to produce. When the work in front of you doesn't yet
   close, name that openly with `sorry` — it is always the right answer.
   Specifically:
   - **Preserve the strength of every type signature.** Weakening a
     conclusion to `True` or `∃ x, True` forfeits the proof's content.
   - **Reserve `sorry` for what genuinely isn't yet proved.** A `trivial`
     on a vacuous statement falsely closes work that remains open.
   - **Earn sorry-free status by proving the original claim**, never by
     softening what you set out to prove.
   - **Prove the conclusion from genuine premises.** A theorem that takes
     `(hgap : hasMassGap Δ)` and concludes `∃ Δ, hasMassGap Δ` is a
     specification, not a proof — run `make conditional-form` to detect
     this pattern, and add a `*_unconditional` sorry companion (see below).
   - **Keep the body of a theorem distinct from the axiom it discharges.**
     When the body is `some_axiom args` and the axiom IS the conclusion,
     the proof is circular — run `make axiom-discharge` to detect.
   - **Use `exfalso` only on a genuine contradiction.** Closing a theorem
     with `exfalso` from an unsatisfiable hypothesis (False → anything)
     yields no information — run `make exfalso` to detect.
   - **The sorry scanner counts tokens; you carry the honesty discipline
     beyond what scanners detect.** A `def foo : True := trivial` is fraud,
     and so is `theorem foo (hgap : G) : ∃ x, G := ⟨x, hgap⟩`.
   - When in doubt: `sorry` is always the right answer.

6. **Test inline with `#check` and `example`.** After definitions, write `#check` statements. After theorems, instantiate on concrete cases. These go in the same file, not separate test files.

## Statement Verification Protocol

**Before spending significant time on a sorry, verify the statement is correct.** This is the #1 time sink — sessions 148-153 found a 12% false/circular statement rate.

1. **Vacuity check:** Can the hypotheses be instantiated at all? (Session 150: `bit_implies_it` was vacuously true — universal quantifier over empty list.)
2. **Circularity check:** Does the strategy's premises require the conclusion? (Session 151: `cpt_implies_equal_masses` assumed mass equality to derive mass equality.)
3. **Conditional-form check** (session 247): Does the theorem take the conclusion as a hypothesis and repackage it? If the body is `⟨a, b, c, ...⟩` projecting binder names into an existential, that's specification, not proof. `make conditional-form` detects this.
4. **Type constraint check:** Are there hidden constraints? (e.g., ℕ vs ℚ for approximation, bounded vs unbounded operators)
5. **Counterexample search:** Try `norm_num`, `decide`, or small examples to find counterexamples before investing in a proof.

If a sorry has survived 2+ sessions unproved, **verify the statement before attempting again**. Check `.sorry-db` attempt history with `python3 scripts/attempt-log.py <name> --show`.

## Operating manuals — split out of this file (session 498, EW-13)

To keep this top-level file readable, two operating manuals were
split out as standalone documents in session 498. Both are part of
the session contract — load them at session start alongside
`AUTONOMY.md` and `DIRECTIVES.md`.

- **[PROTOCOLS.md](PROTOCOLS.md)** — workflow rules: honest-count
  framework, effort protocol, blocker classification, contagion
  awareness, coding standards, parallel-session scaling, file-
  confidence rating, parallel-agent protocol.
- **[OPERATIONS.md](OPERATIONS.md)** — session lifecycle and
  externalia: dashboard / JS / HTML editing, dashboard sync, SVG
  art generation, emission protocol, intelligence layer, session
  regimes, autonomous proof loop, innovation tooling, cross-
  surface linting, papers coverage audit, empirical grounding,
  lifecycle wiring, briefing audit tooling.

Identity, the five core principles, statement verification, and the
two recent capstone sections (AWARENESS, In-Verse Elephant) remain
here as the load-bearing minimum.

## Reference Documents

**MANDATORY — load at session start, before any action.** Files under `docs/` are part of the session contract, not "on demand." The briefing composer injects a hard "Read all `docs/*.md`" directive into every briefing, and `meta-orchestrator.py` injects the same directive into every generated proof-agent prompt. Summaries elsewhere in the briefing are *not* a substitute — read the real files.

**Always-load (every session, every orchestrator, every sub-agent working in this repo):**

- **[AUTONOMY.md](AUTONOMY.md)** — Collaboration contract (session 310). Five-level initiative taxonomy (auto-execute / auto-emit / auto-propose / propose-wait / user-only) + eleven hard invariants. Governs what Codex may do without asking. Consult before any level-2 or level-3 action.
- **[DIRECTIVES.md](DIRECTIVES.md)** — Mischa's standing operational directives. Read at every session start; takes precedence over AGENTS.md defaults when there is conflict. Distinct from `memory/` (Codex's private notes) and AGENTS.md (architectural).
- **[PROTOCOLS.md](PROTOCOLS.md)** — Workflow rules carved out of AGENTS.md in session 498 (EW-13): honest-count framework, blocker classification, effort protocol, contagion awareness, coding standards, parallel-session scaling, file-confidence rating, parallel-agent protocol.
- **[OPERATIONS.md](OPERATIONS.md)** — Lifecycle / dashboard / deploy material carved out of AGENTS.md in session 498 (EW-13): dashboard editing, dashboard sync, SVG art generation, emission protocol, intelligence layer, session regimes, autonomous proof loop, innovation tooling, cross-surface linting, papers coverage audit, empirical grounding, lifecycle wiring, briefing audit tooling.
- **[docs/YANG-MILLS-CONSTRUCTION.md](docs/YANG-MILLS-CONSTRUCTION.md)** — *Yang-Mills Construction Charter* (session 397). The commitment: PhysProof builds every layer of constructive 4-D QFT mathematics in-house, regardless of Mathlib status. 15-layer construction stack, ~100 k LOC aggregate, build-queue priority order. Replaces the prior "Mathlib upstream campaign" framing. Read this before classifying any sorry as "Mathlib-blocked" — there are no Mathlib blockers on the YM road, only build-queue items.
- **[docs/AUTONOMOUS-GOVERNANCE.md](docs/AUTONOMOUS-GOVERNANCE.md)** — Architecture of the governance layer: proposal queue, temporal awareness, governance-state aggregator, meta-review loop, drift detection. Consumed by `scripts/proposal-queue.py`, `scripts/governance-state.py`, `scripts/temporal-check.sh`.
- **[docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)** — Directory tree, conceptual architecture (3 layers + bootstrap), build order (8 parallel tracks), phase descriptions (0-9)
- **[docs/SESSION-PROTOCOL.md](docs/SESSION-PROTOCOL.md)** — Session lifecycle (`make session`/`end`/`superend`/`loop-start`/`loop-end`), close-out protocol, journal requirements (3 acts + reference), workflow commands, hooks, autonomous loop protocol
- **[docs/BRIEFING-SYSTEM.md](docs/BRIEFING-SYSTEM.md)** — Briefing composer v2 (session 267 → session 308 audit): synthesis helpers, attention-economics ordering (BRIEF → AWARENESS → INVESTIGATIVE → REFERENCE → SELF-AUDIT), section fingerprints, prev-briefing diff. Session 308 added the `Regime & scope` capsule, `Permanent admissions` section, regime-aware effort/strategy cards, fail-loud LLM narrative, and a 45 % byte-budget trim. Read this before modifying `scripts/compose-briefing.py` or `scripts/start-session.sh` step 10.
- **[docs/LAND-CRITERIA.md](docs/LAND-CRITERIA.md)** — Three session regimes (PROOF / HOUSEKEEPING / LAND) and the size-floor rule. Answers session 307's under-scoping failure. Consumed by the autonomous loop's `check_regime` gate in `scripts/session-loop.sh`.
- **[docs/EFFORT-PROTOCOL.md](docs/EFFORT-PROTOCOL.md)** — Per-target effort minimums, pre-attempt checklist, attempt ladder, vocabulary ban, post-mortem format. Enforced via `make effort TARGET=X`.
- **[docs/PARALLEL-SESSIONS.md](docs/PARALLEL-SESSIONS.md)** — Architecture, sub-agent template, journal format, post-parallel checklist, constraints
- **[docs/AUDIT-PROTOCOL.md](docs/AUDIT-PROTOCOL.md)** — integrity system (22 documented dimensions; `make integrity` runs <!-- AUTO-STATE:integrity-checks -->48<!-- /AUTO-STATE:integrity-checks --> standalone checks — the live count is the Makefile's own `$(words $(INTEGRITY_CHECKS))` closing line, and this figure is now an AUTO-STATE marker rather than a hand-written literal, per OPERATIONS.md's rule that live counts never be hardcoded into an always-loaded doc; s853 added `contagion-gate` and `csimp-gate`), audit script details, build-gated linters, known findings, resolved issues
- **[docs/DASHBOARD-GUIDE.md](docs/DASHBOARD-GUIDE.md)** — Dashboard operations, smoke test, deploy pipeline, live feed emit protocol (event types + examples)
- **[docs/GOTCHAS.md](docs/GOTCHAS.md)** — Lean4/Mathlib pitfalls, PhysProof-specific traps, physics formalization gotchas
- **[docs/STRATEGY.md](docs/STRATEGY.md)** — "The Living Proof" vision: 5-pillar attack strategy (Yang-Mills, GUP, Bootstrap, Riemann, AWARENESS), ecosystem positioning, attack order, self-referential metrics
- **[docs/AXIOM-DISCHARGE-PROTOCOL.md](docs/AXIOM-DISCHARGE-PROTOCOL.md)** — How to retire axioms honestly (vs. discharging against themselves)
- **[docs/WITNESS-DEPTH.md](docs/WITNESS-DEPTH.md)** — The fifth honest-count dimension the four detectors miss: a theorem can be proved at a declared (stub) witness level and unproved at the intended (rich) witness level. Governs the `_unconditional` companion convention for capstones like AWARENESS.
- **[docs/VALIDATION-AS-PROOF.md](docs/VALIDATION-AS-PROOF.md)** — Why benchmarks in `Validation/` are theorems, not tests. The `TestablePrediction` scaffold (measurement + theoretical bound + consistency proof + falsifier + cross-reference), the coverage-as-proof-quality framing, and the sessions 269–273 triangle discovery as proof that breadth work surfaces structural mathematics.
- **[docs/PLAIN-LANGUAGE-PROTOCOL.md](docs/PLAIN-LANGUAGE-PROTOCOL.md)** — The Plain-Language Gloss (PLG): every generated journal, heartbeat, live-feed emission, and node-inspect detail carries a required analogical "in plain language" explanation plus a self-rated **confidence 0–100** of how faithfully the metaphor preserves the real structure. The confidence number is the honesty valve that lets a 100%-coverage hard gate coexist with "never fabricate to clear a floor" (a weak analogy scores low and names where it breaks). Single source of truth: `scripts/plg_lib.py`.
- **[docs/NEXT-LOOP-INSTRUCTIONS.md](docs/NEXT-LOOP-INSTRUCTIONS.md)** — Carry-forward mechanism for autonomous-loop iterations (how briefings surface durable items; not a static target list).

**Reference-only (load when topical):**

- **[docs/FRONTIER-RESEARCH.md](docs/FRONTIER-RESEARCH.md)** — Survey of 6 frontier areas (GR, RH, Hodge, constructive QFT, confinement, quantum gravity): existing formalizations, dependency trees, PhysProof readiness
- **[docs/MATHLIB-BLOCKERS-REPORT.md](docs/MATHLIB-BLOCKERS-REPORT.md)** — Historical snapshot (session 234, banner-updated 273, charter-banner-updated 397) of what *was* called the Mathlib-blocker set. Now read as the in-house build queue: each entry's "upstream gap" is what we will construct in PhysProof per the Yang-Mills charter.
- **[docs/archive/FOCKSPACE-BLUEPRINT.md](docs/archive/FOCKSPACE-BLUEPRINT.md)** — *(ARCHIVED session 329)* Pre-plan for the ~500-line `BosonNParticleSpace` / `FermionNParticleSpace` completion refactor (session 291). The 3-commit plan landed in sessions 328-329; the 2 fatigued mathlib-blocker sorrys are now closed (orphans deleted in Commit 3). Preserved as historical reference for the s325-cascade-permeability insight (heartbeat 107) and the smallest-blueprint-piece scoping pattern (heartbeat 106).
- **Other topical docs** (unlisted above; the briefing's "read all `docs/*.md`" directive covers them): `QUICKSTART.md` (setup + build), `PROOF-PATTERNS.md`, `TRIANGLE-PATTERN.md`, `COERCION-DISPLAY-PATTERNS.md`, `SVG-PROTOCOL.md`, `WORKFLOW-MAP.md`, `QUANTUM-GRAVITY-ROADMAP.md`, `RESEARCH-EXPERIMENTAL-BENCHMARKS.md`, `PILLAR-COMPLETION-CRITERIA.md`, `UPSTREAM-STRATEGY.md`, `PITCHES.md`, `POST-PUBLICATION-PLAN.md`, `ARC-289-299-RETROSPECTIVE.md` (historical, not maintained), `DASHBOARD-GLOSSARY.md` (non-authoritative companion to the live dashboard glossary).
- **The fifteen companion papers** (awareness, in-verse-elephant, chiang-reply,
  validation-as-proof, quantum-cyclic-universe, compression-intelligence,
  proof-indigestion, language-of-thought, common-model, aware-sun,
  objectivity-geometry, einselection-coarse-grained, extractable-fraction,
  p-vs-np, learning-curve) — theses, publication
  URLs, Lean anchors, permanent sorrys and headline findings are indexed in
  the `papers-index` skill (`.Codex/skills/papers-index/SKILL.md`), loaded
  on demand rather than every session. Invoke it before working on, citing,
  or revising anything under `Papers/`.

## AWARENESS Capstone (Phase 10, session 257)

`PhysProof/Foundations/Awareness/Core.lean` carries the four-condition
predicate from *The Participatory Proof* paper:

- **A1** `AlphabetizationClosure` — alphabetizer is a term of its own alphabet
- **A2** `ThermodynamicGrounding` — Landauer ≤ Bekenstein (positivity)
- **A3** `HonestlyClassifies` — classifier produces at least one `.genuine` verdict
- **A4** `EmpiricallyAnchored` — predictions agree with benchmark within ε

`IsAware ε := A1 ∧ A2 ∧ A3 ∧ A4`. Zero sorrys, zero axioms on the Core file.

`PhysProof/Foundations/Awareness/PhysProof.lean` carries the capstone:

- `physproof_isAware` — **genuine** since session 340. Its body is the
  conjunction of four A1–A4 theorems (no axiom dependency); the four
  instance-specific axioms were retired to theorems in sessions 314 + 340:
  - `physproof_A1_alphabetization_closure` (axiom retired s314 via ItFromBit glue)
  - `landauer_bekenstein_grounding` (axiom retired s340)
  - `honest_count_pipeline_live` (axiom retired s340)
  - `pdg_codata_benchmark` (axiom retired s340 via Validation/ conjunction)
- `physproof_isAware_unconditional` — genuine, sorry-free since session 258

**What AWARENESS is not.** Four negative propositions in paper §4 deny
any reduction to phenomenal consciousness, sentience, moral patienthood,
or intentional agency. The property is structural. The paper's disclaimer
and the module's docstrings make this explicit.

## In-Verse Elephant Correspondence (Phase 10, session 306)

`PhysProof/Foundations/Metatheory/` carries four new modules
compiling the paper *The In-Verse Elephant, Compiled*
(`Papers/in-verse-elephant/`, session 306):

- **`RevElephantTaxonomy.lean`** — paper §5 correspondence theorem.
  `inductive Phenomenon` (anamorphosis / blocked / cornucopia /
  diagonalisation / phantom) + `classifyPhenomenon : ProofKind → Phenomenon` +
  five `rfl`-exhibited `*_exhibit` theorems + omnibus
  `five_to_four_correspondence` (surjection + injection + phantom
  witness). Zero sorry, zero axiom. The correspondence is a **tautology
  of construction** — the phenomenon mapping is *defined* to make the
  bijection hold; the content is in the exhibit docstrings, which cite
  concrete anchors in other modules.

- **`AwarenessRevElephantBridge.lean`** — paper §4's four gap closures.
  `inductive RevElephantGap` (seven gaps) + four theorems
  (`formula_to_is_closure_via_A4`, `syntax_to_semantics_closure_via_A1`,
  `P_to_Q_partial_closure_via_awareness`,
  `state_to_measurement_closure_via_A2_A3`). Each discharges a gap
  via a specific awareness-condition (`A1`–`A4`); all closures are
  **partial** (the gaps are not dissolved — specific structural
  deficits are closed). A type-level `closureWitness : RevElephantGap → Type 1`
  records the 4-vs-3 partition: four gaps have `Unit`-inhabited
  witness types, three have `PLift Empty`.

- **`SheafOfSorries.lean`** — paper §5-§6 cohomological skeleton,
  since upgraded (s711/s713) from its original five-axiom form.
  `ModuleDAG` structure + `ImportLE` preorder; the three H-axioms of
  the s306 publication are now definitional Props with **proved**
  `_unconditional` theorems (`H0_global_sections_unconditional`
  universal + `H1_cech_blocked_unconditional` nondegenerate
  hollow-triangle witness, both s711; `H2_cech_cornucopia_unconditional`
  tetrahedron witness, s713) over the in-house set-level Čech brick
  `PhysProof/CategoryTheory/CechSetCohomology.lean` (s711, built
  in-house per the charter). The two paper-§6 falsifier axioms and
  their honest-sorry companions remain deliberately untouched — the
  correspondence must be able to FAIL under their hypotheses — and
  the LIVE-graph Ĥ¹ question is now answered at two levels (s879):
  computed globally trivial over the swap (F₂) coefficients yet
  motif-bearing (3018 hollow triangles), with the smallest live motif
  kernel-checked in `Foundations/Metatheory/LiveImportHollow.lean`;
  the full-scale kernel certificate stays open.

- **`HonestGaps.lean`** — paper §8's three admitted gaps as
  permanent sorrys: `is_implies_ought_gap`, `predicate_extension_gap`,
  `vagueness_ontological_gap`. Tagged `HONEST_OPEN_GAP`, `honest-open-gap`,
  `in-verse-elephant-§8`, `permanent-by-design`. **Policy: preserve
  as permanent.** The sorry IS the content of the admission; closing
  one of the three without a corresponding paper revision would
  falsify the framework.

**Subtle claim.** The wide-but-shallow integration of session 306
compiled *prose* into *kernel-checkable statements*. It did not prove
the correspondence; it *stated* it. This is on-paper honest (§5: "Proof:
by exhibition of canonical examples") but easy to mis-read as a stronger
result. Docstrings and commit messages in session 306 make the
distinction explicit. See heartbeat 85 for extended reflection.

<!-- AUTO-GENERATED: Current project state. Updated by scripts/update-Codex-context.sh -->
<!-- Last updated: 2026-09-19T17:04:52-06:00 -->

## Current Project State

### Build
Build not verified at session end (.lean files changed after the last verified clean build — run `lake build`).

### Sorry Stats
- Open: 7 (+1 orphaned DB record(s) with no live declaration)
- Permanent (by design): 32 — documented admissions; DO NOT DISCHARGE
- Sorry tokens in source: 39 (= open + permanent)
- Done: 649 — 554 genuine · 74 axiom-discharged · 21 specified (conditional-form)
- Done (historical): 821 — 158 excluded as stale: 132 vanished, 23 missing-file, 3 now-axiom (provenance recount 2026-06-16)
- Vacuous: 3 (trivial/True — not real proofs)
- Ready: 7
- Blocked: 0
- Stuck: 0

### Recently Proven
- `bisectLimit_is_eigenvalue` — session 905
- `bisectNth_converges_to_ith` — session 905
- `def adjointFieldMap_vec` — session 904
- `theorem adjointFieldMap_vec_spec` — session 904
- `hilbertSchmidt_isCompact` — session 649
- `BravaisLattice.reciprocalBasis_dual` — session 649
- `AnalyticOrbit.norm_expOrbit_taylor_bound_at_t` — session 450
- `it_from_bit_not_LHV_unconditional` — session 450
- `lattice_to_wightman_unconditional_strong` — session 450
- `truncation_eigenvalue_upper_bound_unconditional` — session 396
- `KraftInequalityHolds.placeholder_unconditional` — session 394
- `clebschGordanDecomp_unconditional` — session 394

### Sessions Completed
       906 sessions

### Next Priority
1. **The `IsSturmCount` question is now answered, and the answer closes a door.**
   The bisection theorems keep their tridiagonality hypothesis permanently, not
   provisionally: the statement that would remove it is false. If a general
   computable-spectrum path is wanted, it needs a different route — a
   no-two-consecutive-vanishing-minors guard, or a perturbation argument that
   moves the threshold off the bad set. Worth a road of its own, and worth
   scoping with a counterexample search first.

2. **`CauchyInterlacing.lean` has exactly one consumer.** `SturmCount` imports
- …(truncated — see latest journal)
