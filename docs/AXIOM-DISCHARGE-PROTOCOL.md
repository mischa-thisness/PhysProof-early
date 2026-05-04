# Axiom Discharge Session Protocol

> **Session 397 charter banner.** This protocol is read against the
> Yang-Mills construction charter (`docs/YANG-MILLS-CONSTRUCTION.md`). The
> retirement plan for any axiom names an **in-house** target file and a
> rough LOC, not a Mathlib PR queue. "Retires when Mathlib gains X" is no
> longer an acceptable retirement plan; it must read "retires via in-house
> proof in `<file>`, ~Y LOC, charter Layer N." Mathlib-PR side effects
> remain valuable but are not preconditions.

**Mission:** Maximally discharge axioms this session, by **building the
in-house mathematics** that retires them. Measure progress as (axioms
eliminated + axioms with concrete in-house build target named), rather
than "all axioms closed."

**Out of scope for any single session** (these are charter-Layer 11-15
multi-session builds, not "wait for upstream" deferrals):
`constructive_yang_mills_existence_axiom` (charter Layer 15),
`berry_keating_operator_existence_axiom` (Riemann), `compact_simple_classification`
(charter Layer 6, Killing-Cartan ~200pg), `os_reconstruction_*` (charter
Layer 11, Glimm-Jaffe). These are multi-session in-house builds, with
the construction stack itself the discharge plan.

## Step 0 — Session bootstrap

Run `make session` first. This runs detectors (conditional-form, axiom-discharge,
exfalso, unused-hyp, proof-kind classifier), emits the briefing, starts metric
daemons, and increments the session number. Read the briefing output fully
before dispatching anything.

## Step 1 — Ground truth ingestion

1. Read `.axiom-stratification.json` — 123 axioms across levels 2/3/4/5
2. Read `.axiom-discharge-report.json` — 71 theorems whose body is `some_axiom args` (60 silent)
3. Read CLAUDE.md sections "Honest-Count Framework" and "Effort Protocol"
4. Read `docs/EFFORT-PROTOCOL.md` for per-target minimums
5. Run `make honesty` — capture the baseline proof-kind counts

## Step 2 — Tiering (attack order — do NOT reorder)

### Tier 0 — In-house build queue (Layer-1 / Layer-2 / Layer-6 charter axioms, highest priority)

Level 2 in stratification. PROVABLE theorems whose proof we will write
ourselves in-house. Mathlib lookup remains step 1 of the attempt ladder
— if a result already exists upstream, use it; if not, build it.

- `IsDefEq.*` (5 axioms, `Foundations/Metatheory/Soundness.lean`) —
  in-house target: port from Lean4Lean repo (Carneiro arXiv:2403.14064)
  into PhysProof's `Foundations/Metatheory/`. Charter-adjacent (not
  YM-specific but blocks the soundness story). ~2 k LOC.
- `weighted_stepFun_L2_convergence` (`PVMIntegration.lean:1927`) —
  Lebesgue DCT applied to spectral approximation. In-house target:
  short proof in the same file once the dominating function is named.
  Mathlib's `MeasureTheory.tendsto_integral_of_dominated_convergence`
  is reused; the missing piece is the application, which we write.
  Charter Layer 1. ~50 LOC.
- `symMap_descent_injective`, `exterior_gramDet_quadForm_definite`
  (`Axioms/MathLibDebt.lean`) — symmetric / exterior power algebra.
  Note: `symMap_descent_injective` and `antiExtLift_injective` were
  retired session 333 to theorems via `SymMapDescent.lean`. The
  remaining sibling is the in-house build target. Charter Layer 8.
  ~200-500 LOC each.
- `typeCheck_sound` — discharges from `IsDefEq.*` after those land.
  Composition lemma; ~50 LOC.
- `courant_fischer_intermediate_k_axiom` (s396) — intermediate-`k`
  Courant-Fischer min-max. In-house target:
  `Analysis/SpectralTheory/CourantFischer.lean` (new file). Charter
  Layer 1. ~200 LOC induction on `k` via `eigenvectorBasis` +
  orthogonal-complement restriction.

Dispatch protocol: ONE agent per axiom with `isolation: "worktree"` and
`subagent_type: general-purpose`. Per-agent effort minimum (from
`docs/EFFORT-PROTOCOL.md`):

- ≥5 Mathlib search queries (`grep .lake/packages/mathlib/`, `exact?`,
  `apply?`, Context7)
- ≥3 decomposition attempts via `axiom` stubs that typecheck
- Counterexample probe with `decide`/`norm_num` on concrete cases
- Log every attempt via `python3 scripts/attempt-log.py <name> --session N`
- On success: replace `axiom X : T` with `theorem X : T := by ...`, run
  `lake build <file>`, commit atomically
- On fail: 4-part post-mortem via `attempt-log.py --strategy POSTMORTEM`,
  naming the specific missing Mathlib lemma with type signature. Preserve
  the axiom's stated strength.

### Tier 1 — Tractable physics infrastructure (8 axioms)

Level 4 "Placeholder" with named discharge paths:

- `horizontalLift_ode_existence`, `horizontalLift_ode_uniqueness`,
  `pathVelocity_const_coords` (`Geometry/FiberBundle/Connection.lean`) —
  Picard-Lindelöf; Mathlib has `ODE.exists_forall_deriv_within_eq`
- `hermiteFunction_integral_g'_lower_bound_axiom`
  (`Physics/Quantum/HarmonicOscillator.lean`) — standard Hermite bound
- `cauchySeq_stepApprox_measurable_inner` (`PVMIntegration.lean:514`) —
  monotone-bounded → Cauchy (Proof Pattern #1 in CLAUDE.md)

Same dispatch protocol as Tier 0. Parallel.

### Tier 2 — Silent axiom-discharges (60 theorems)

These appear in `.axiom-discharge-report.json` but NOT in `.sorry-db`. For EACH:

1. Classify: is the axiom in Tier 0/1 (wait) or Tier 3/4 (theorem IS axiomatic)?
2. If Tier 3/4: run `python3 scripts/classify-proof-kind.py` to ensure
   `.sorry-db` tracks it as `axiom-discharged` proof-kind
3. Add `_unconditional` companion per session 247 convention if missing —
   check `make conditional-form` output

### Tier 3 — Principled physics postulates (24 axioms, Level 3)

E₈/G₂/Spin10 types, Killing-Cartan, OS reconstruction, Wightman axioms.
**Preserve as principled axioms.** For EACH:

1. Verify docstring names the reference (Glimm-Jaffe, Baez-Huerta, Bourbaki…)
   and states WHY principled
2. Verify it appears in `mathlibDebtItems` or equivalent registry
3. If missing: add principled docstring via Edit, commit atomically
4. Preserve the original statement — `True`, `trivial`, `exfalso`, or
   hypothesis-smuggling fall outside the honest pattern

### Tier 4 — Frontier stubs (72 `.placeholder` axioms, Level 5)

Pregeometry/LQG/CDT/spinfoam research-frontier conjectures. For EACH:

1. Verify the pattern is `opaque P : Prop` + `axiom P.placeholder : P`
   (session 243 honest pattern), rather than `def P : True := trivial`
2. If a `True` placeholder survives: replace per
   `feedback_true_placeholder_fix_pattern.md`
3. Add citation (Ashtekar-Lewandowski, Ambjørn-Jurkiewicz-Loll,
   Barrett-Crane, …)
4. Consolidation: if `AreaSpectrumDiscreteHolds` implies
   `VolumeZeroLowValenceHolds`, make the latter a theorem consuming the former

### Tier 5 — Multi-session charter-layer axioms (out of scope for any single session)

These axioms retire when their charter-layer build lands. Each is a
multi-session in-house construction, not a "wait for Mathlib" deferral.

- `constructive_yang_mills_existence_axiom` — Clay Millennium Prize.
  Retires when **all** of charter Layers 1-15 close. The aggregate
  in-house build is ~100 k LOC.
- `berry_keating_operator_existence_axiom` — Riemann Hypothesis.
  Retires via the spectral bridge in
  `Targets/RiemannHypothesis.lean` once the unbounded-operator
  spectral story (charter Layer 1) closes.
- `cubitt_perez_wolf_encoding*` — spectral gap undecidability (~200 pg
  CPW 2015). In-house build: ~30 k LOC of automaton + tile-system
  encoding, lives in a new `Foundations/Computability/CPW/` subtree.
- `os_reconstruction_with_mass_gap_and_nontriviality_axiom` —
  Glimm-Jaffe OS reconstruction. Retires via charter Layer 11
  (`Physics/QFT/OSReconstruction/Theorem.lean`, ~8 k LOC).

For EACH: verify docstring names the in-house build target (the
file, the LOC estimate, the charter layer) — not "missing Mathlib
infrastructure." Verify the `_unconditional` companion exists.

## Step 3 — Parallel dispatch

Tier 0 and Tier 1 = ~17 independent axioms. Dispatch in waves of **4–6 agents**
(8+ hits rate limits per `project_parallel_scaling.md`). EVERY agent that
touches Lean MUST use `isolation: "worktree"` (session 187 build stampede).

Per-agent prompt template:

> Target: `<axiom name>` in `<file>:<line>`. Read `docs/EFFORT-PROTOCOL.md`.
> Effort minimum: 5 attempts, 3 structurally distinct strategies, 3 `#check`
> probes, 1 Mathlib search. Log via
> `python3 scripts/attempt-log.py <name> --session <N>`.
>
> On success: replace `axiom` with `theorem`, run `lake build <module>`,
> commit with message "Session <N>: discharge <name> axiom".
>
> On fail: 4-part post-mortem naming the specific missing Mathlib lemma
> with type signature. Preserve the original statement; honesty rules
> from the Effort Protocol apply (no `True`, `trivial`, or `exfalso`
> substitutions).
>
> Return structured JSON:
> `{status, attempts, final_strategy, commit_sha_if_success, post_mortem_if_fail}`.

## Step 4 — Session close-out

1. `make honesty` — confirm proof-kind counts changed (expect genuine+N,
   axiom-discharged-N)
2. `make axiom-discharge` — confirm silent findings count dropped
3. `make freshness REPAIR=1` — strategy index, contagion DB
4. For each discharged axiom: verify downstream theorems still typecheck via
   `lake build`
5. `python3 scripts/generate-guards.py` (after `make contagion`)
6. Emit per-axiom insight SVG via `bash scripts/emit.sh insight <axiom_name>
   "<svg>"`
7. Write real journal (not stub) naming: axioms discharged, axioms
   documented, axioms with new roadmap, axioms untouched and why
8. `make end` — phantom-session guard should pass

## Step 5 — Anti-fraud guards (trip these = roll back commit)

- `make conditional-form` count stays at or below the pre-session count
- `make exfalso` high-severity count stays at 0 (currently 1:
  `bit_implies_it` from session 250)
- `make axiom-discharge` count drops when real discharge work is done
- `make honesty`: genuine count change must match commit count; any gap
  = silent axiom insertion, investigate
- `#print axioms <theorem>` on every touched headline theorem — new
  axioms must appear in `mathlibDebtItems`

## Expected realistic outcome

- Tier 0: 5–7 axioms discharged
- Tier 1: 3–5 axioms discharged
- Tier 2: 60 → 0 silent findings (bookkeeping)
- Tier 3: 24 axioms with verified principled docstrings
- Tier 4: 72 axioms consolidated where possible (-5 to -15)
- Tier 5: 4 headline axioms with confirmed honesty posture

**Total eliminated: ~10–20. Total with named discharge path: ~40.
Remaining: all principled, all cited, all honestly tiered.**

**If a session ends with "all 123 discharged": roll back. That outcome
implies hidden weakening rather than legitimate progress.**
