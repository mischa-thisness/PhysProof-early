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
`compact_simple_classification` (charter Layer 6, Killing-Cartan ~200pg;
see note (b) below), `os_reconstruction_*` (charter Layer 11, Glimm-Jaffe).
These are multi-session in-house builds, with the construction stack itself
the discharge plan.

*s919 notes (2026-10-06).*

(a) Until s919 this list also named `berry_keating_operator_existence_axiom`
(Riemann) as an in-house build. s919 proved that axiom's statement equivalent
to Mathlib's `RiemannHypothesis`, in pure kernel. It is now restated as
`riemann_hypothesis_axiom : RiemannHypothesis` and ledgered in
`frontierResearchItems` (level 4). No construction retires it; only a proof of
RH does. It is out of scope for every session.

(b) `compact_simple_classification` is registered in s919 as a DEGENERATE
statement (`degenerateStatementItems`, `Axioms/DegenerateStatements.lean`). As typed it is
provable, because `HasDynkinType G τ` never mentions `G`. Discharging it as
stated would therefore prove nothing about Killing–Cartan. The multi-session
work is restatement item RQ-1 in `META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md` §5:
make `HasDynkinType` depend on `G`. RQ-1 expects the honest classification to
stay an axiom afterwards.

## Step 0 — Session bootstrap

Run `make session` first. This runs detectors (conditional-form, axiom-discharge,
exfalso, unused-hyp, proof-kind classifier), emits the briefing, starts metric
daemons, and increments the session number. Read the briefing output fully
before dispatching anything.

## Step 1 — Ground truth ingestion

1. Read `.axiom-stratification.json` — 122 axioms across levels 2/3/4 (currently
   30/24/68; read the live `stats.by_level`, not this snapshot — no level 5)
2. Read `.axiom-discharge-report.json` — ~66 theorems whose body is `some_axiom
   args` (0 silent as of s580; read the live `total_findings` and the `make
   honesty` Silent column)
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
- `typeCheck_sound`. Until s919 this entry read "discharges from `IsDefEq.*`
  after those land. Composition lemma; ~50 LOC." That plan was wrong. s919
  registered the axiom as a DEGENERATE statement (`degenerateStatementItems`).
  The local `typeCheck` is the constant `.outOfFuel` stub, so the axiom's
  hypothesis never holds and the statement is provable today without the axiom.
  Against a real fuel-bounded checker it would be the Lean4Lean checker-soundness
  theorem, not a 50-LOC composition. That restatement is RQ-3
  (`META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md` §5), which also
  records an ordering constraint on the `IsDefEq.*` restatements.

Retired (no longer Tier-0 targets — kept as discharge precedents):
`weighted_stepFun_L2_convergence` is **not a target of any kind**: it was
kernel-refuted in s800 (`False` is derivable from it; refutation
declarations in `.refuted-axioms.json` `retired[]`) and deleted with its
whole construction in s906 (road-001 U6). Its job, the bounded Borel
calculus, is done axiom-free by `pvmBorelOp` (s902) and at `BorelPVM` grade
by `offDiagOpB` (`BorelGradeCalculus.lean`). This entry listed it as a
Tier-0 build target until s911.
`symMap_descent_injective`, `antiExtLift_injective` (s333) and
`exterior_gramDet_quadForm_definite` are all theorems now in
`Axioms/MathLibDebt.lean` (the symmetric / exterior power algebra
family is fully retired in-house, via `Mathlib/SymMapDescent.lean`).
`courant_fischer_intermediate_k_axiom` (s396) was retired s476 via
`Analysis/Hermitian/CourantFischerMinMax.lean` (discharges
`truncation_eigenvalue_upper_bound_unconditional`).

Dispatch protocol: ONE agent per axiom with `isolation: "worktree"` and
`subagent_type: general-purpose`. Per-agent effort minimum = the
`docs/EFFORT-PROTOCOL.md` ladder (≥3 distinct strategy families, ≥1
documented Mathlib search via `grep .lake/packages/mathlib/` / `exact?` /
`apply?` / Context7, decomposition probes, `decide`/`norm_num`
counterexample probe, `python3 scripts/attempt-log.py <name> --session N`
per try). On success: replace `axiom X : T` with `theorem X : T := by …`,
run `lake build <file>`, commit atomically. On fail: 4-part post-mortem
(`attempt-log.py --strategy POSTMORTEM`) naming the specific missing
Mathlib lemma with type signature. Preserve the axiom's stated strength.

### Tier 1 — Tractable physics infrastructure

Level 4 "Placeholder" with named discharge paths (historical s397 snapshot —
all three bullets below have since been resolved or retired: `pathVelocity_const_coords`
and `hermiteFunction_integral_g'_lower_bound_axiom` are theorems;
`cauchySeq_stepApprox_measurable_inner` was eliminated in s252; and
`horizontalLift_ode_existence` / `horizontalLift_ode_uniqueness` were
kernel-refuted and deleted in s840, with honest restatement tracked in
`docs/STATEMENT-REPAIR-PROTOTYPES.md` §1.2; re-confirm any new Tier-1 candidate
in `.axiom-stratification.json` before dispatch):

- `horizontalLift_ode_existence`, `horizontalLift_ode_uniqueness`
  (`Geometry/FiberBundle/Connection.lean`) — *(retired s840: kernel-refuted as
  originally stated and deleted; routed to statement repair)*
- `cauchySeq_stepApprox_measurable_inner`
  (`Analysis/UnboundedOperator/PVMIntegration.lean`) — *(retired s252:
  monotone-bounded → Cauchy, Proof Pattern #1 in `CLAUDE.md`)*

Same dispatch protocol as Tier 0. Parallel.

### Tier 2 — Axiom-discharge bookkeeping (currently 0 silent)

Every finding in `.axiom-discharge-report.json` should already be tracked in
`.sorry-db` as `axiom-discharged`. The silent count is 0 (s580); this tier is a
no-op unless `make honesty` shows Silent > 0. If any silent finding ever appears:

1. Classify: is the axiom in Tier 0/1 (wait) or Tier 3/4 (theorem IS axiomatic)?
2. If Tier 3/4: run `python3 scripts/classify-proof-kind.py` to ensure
   `.sorry-db` tracks it as `axiom-discharged` proof-kind
3. Add an `_unconditional` companion only where the project-intent convention
   applies (see `project_companion_refusal_boundary`; most opaque-Prop /
   textbook axioms must NOT get one — `make conditional-form` to check)

### Tier 3 — Principled physics postulates (24 axioms, Level 3)

E₈/G₂/Spin10 types, Killing-Cartan, OS reconstruction, Wightman axioms.
**Preserve as principled axioms.** For EACH:

1. Verify docstring names the reference (Glimm-Jaffe, Baez-Huerta, Bourbaki…)
   and states WHY principled
2. Verify it appears in `mathlibDebtItems` or equivalent registry
3. If missing: add principled docstring via Edit, commit atomically
4. Preserve the original statement — `True`, `trivial`, `exfalso`, or
   hypothesis-smuggling fall outside the honest pattern

*s919 note (2026-10-06).* s919 registered nine axioms as DEGENERATE statements
in `degenerateStatementItems` (`Axioms/DegenerateStatements.lean`). Each is provable as
typed, so it carries none of the content its name and citation suggest. Six are
level 3:
- `compact_simple_classification`
- `inclSU5_Spin10`, `inclPS_Spin10`
- `OSHamiltonian_axiom`
- `mathlib_debt_limit_cluster_decomposition`, `mathlib_debt_limit_temperedness`

Three are level 2: `transferMatrix_spectral_square_root_exists`, `typeCheck_sound`
and `wightman_forward_tube_analyticity_axiom`.

All nine stay axioms by owner decision, with no change to the level counts. Each
docstring opens with `**DEGENERATE STATEMENT (s919).**`. Proving one of them as
stated would close none of its intended content. Their work item is a restatement:
RQ-1 to RQ-7 in `META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md` §5.

The checklist above does not apply to these nine as they now stand. Step 1's "states
WHY principled" does not hold of a statement that is provable as typed. Step 4's
"preserve the original statement" gives way to the RQ restatement. Apply the
checklist to each one after it is restated.

### Tier 4 — Frontier stubs (~61 `.placeholder` axioms, Level 4)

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
The exception, since s919, is `riemann_hypothesis_axiom`. No build retires it
(see s919 note (a) at the top of this protocol); it is ledgered with the Tier-4 frontier items in
`frontierResearchItems`, and stays listed here only because it replaced a Tier-5
entry.

- `constructive_yang_mills_existence_axiom` — Clay Millennium Prize.
  Retires when **all** of charter Layers 1-15 close. The aggregate
  in-house build is ~100 k LOC.
- `riemann_hypothesis_axiom` — the Riemann Hypothesis itself, stated as
  Mathlib's `RiemannHypothesis`. It was `berry_keating_operator_existence_axiom`
  until s919. This entry then said it "retires via the spectral bridge in
  `Targets/RiemannHypothesis.lean` once the unbounded-operator spectral story
  (charter Layer 1) closes". s919 showed that was false. The statement is
  equivalent to RH in pure kernel
  (`berryKeatingOperatorExistenceProperty_iff_riemannHypothesis`), and its operator
  half was already witnessed axiom-free by `berryKeatingOperator_exists_diagonal`.
  Retiring it means proving RH. It is ledgered in `frontierResearchItems`
  (level 4); the old name is a deprecated theorem proved from the new axiom.
- `cubitt_perez_wolf_encoding*` — spectral gap undecidability (~200 pg
  CPW 2015). In-house build: ~30 k LOC of automaton + tile-system
  encoding, lives in a new `Foundations/Computability/CPW/` subtree.
- `os_reconstruction_with_mass_gap_and_nontriviality_axiom` —
  Glimm-Jaffe OS reconstruction. Retires via charter Layer 11
  (`Physics/QFT/OSReconstruction/Theorem.lean`, ~8 k LOC).

For EACH: verify docstring names the in-house build target (the
file, the LOC estimate, the charter layer) — not "missing Mathlib
infrastructure." Verify the `_unconditional` companion exists.
(Except `riemann_hypothesis_axiom`, which no build retires; see s919 note (a) at the top.)

## Step 3 — Parallel dispatch

Dispatch the open Tier-0/Tier-1 axioms in waves of **4–6 agents** (8+ hits
rate limits per `project_parallel_scaling.md` / PROTOCOLS.md). EVERY agent that
touches Lean MUST use `isolation: "worktree"` (session 187 build stampede).

Per-agent prompt = the Step-2 dispatch protocol (EFFORT-PROTOCOL.md ladder +
success/fail paths) instantiated on `<axiom name>` in `<file>`. Require the
return JSON
`{status, attempts, final_strategy, commit_sha_if_success, post_mortem_if_fail}`.

## Step 4 — Session close-out

1. `make honesty` — confirm proof-kind counts changed (expect genuine+N,
   axiom-discharged-N)
2. `make axiom-discharge` — confirm the silent count stays at 0 (any new
   silent finding = an axiom-discharge slipped past `.sorry-db`)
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
- `make exfalso` high-severity count stays at 0 (the session-250
  `bit_implies_it` baseline was removed in s269 as vacuous-exfalso; the
  scanner has read 0 since)
- `make axiom-discharge` count drops when real discharge work is done
- `make honesty`: genuine count change must match commit count; any gap
  = silent axiom insertion, investigate
- `#print axioms <theorem>` on every touched headline theorem — new
  axioms must appear in `mathlibDebtItems`

## Expected realistic outcome

Per session, expect a handful of Tier-0/Tier-1 discharges, no net change in
the principled Tier-3 / multi-session Tier-5 axioms, Tier-2 silent staying at
0 (bookkeeping), and Tier-4 consolidation where one `.placeholder` implies
another. The headline axiom count should fall slowly; every remaining axiom
stays principled, cited, and honestly tiered.

**If a session ends with "all axioms discharged": roll back. That outcome
implies hidden weakening rather than legitimate progress.**
