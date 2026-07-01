# Session 435 — 2026-05-08

## Goal

Continue the s434 arc on AnalyticVector.lean. After s434's four iterations
closed step 2 of the Nelson retirement plan to "continuity + first
derivative at 0", session 435's goal was to lift the continuity to the
full open ball and then build the structural prerequisite for the
general-`t` derivative: the **shifted orbit** `o.shift : AnalyticOrbit T (o.seq 1)`.

## What we landed

Three iterations · 7 sorry-free lemmas/defs · ~95 LOC across one file
(`PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`) · zero new
axioms.

### Iter-1 (~10 LOC)

- **`AnalyticOrbit.continuousOn_expOrbit_ball`** — global continuity:
  `ContinuousOn o.expOrbit (Metric.ball 0 o.radius)`. Direct pointwise
  corollary of s434's `continuousAt_expOrbit`. The continuity surface
  for step 2 is now complete: point at 0 / closed sub-ball / any
  interior point / open ball.

### Iter-2 (~80 LOC, headline)

- **`AnalyticOrbit.summable_shifted_at_half_radius`** — workhorse
  summability lemma (~50 LOC):
    `Summable (fun n => ‖seq(n+1)‖ · (o.radius/2)^n / n!)`
  via the algebraic chain:
    LHS · (o.radius · 2^n · n!)  =  ‖seq(n+1)‖ · o.radius^(n+1)
    RHS · (o.radius · 2^n · n!)  =  S · (n+1)!
    LHS ≤ RHS · constant  iff  ‖seq(n+1)‖ · o.radius^(n+1) ≤ S · (n+1)!
  The latter follows from `Summable.le_tsum` at index n+1 (each term
  of a nonneg summable series ≤ total). The summable upper bound
  `(S/o.radius) · (n+1) · (1/2)^n` uses Mathlib's
  `summable_pow_mul_geometric_of_norm_lt_one` (k=1) plus
  `summable_geometric_of_norm_lt_one`. `Summable.of_nonneg_of_le`
  closes via the calc chain.

- **`AnalyticOrbit.shift`** — the shifted orbit construction (~15 LOC):
    `o : AnalyticOrbit T x  ↦  o.shift : AnalyticOrbit T (o.seq 1)`
  via `seq n := o.seq (n+1)`, `radius := o.radius / 2`. Domain
  inclusion + step relation lift directly from the original at
  index n+1; summability is the helper above. The construction is
  trivial composition once the helper is in place.

- **Three `@[simp]` sanity lemmas** for the shift's defining
  identities: `shift_seq_zero`, `shift_seq`, `shift_radius`.

### Iter-3 (~5 LOC)

- **`AnalyticOrbit.seq_one_isAnalyticVector`** — corollary:
    `AnalyticVector T (o.seq 1)`
  via `⟨o.shift⟩`. Witnesses that applying `T` to an analytic vector
  yields another analytic vector — the structural fact needed by
  step-2 differentiation: the formal derivative of `expOrbit` at any
  `t` is `expOrbit (o.shift) t`, whose existence as a tsum requires
  `o.seq 1`'s analyticity.

## What we did NOT prove

- **General-`t` derivative**: `HasDerivAt o.expOrbit (?) t` for any
  `t` with `‖t‖ < o.radius / 2` (the candidate derivative is
  `expOrbit (o.shift) t`, but the proof requires the term-by-term
  differentiation lemma which is itself a multi-iteration arc).
- **C^∞-regularity** (iterated derivatives) — completes step 2.
- **Steps 4-5** of the Nelson retirement plan (Stone reconstruction,
  finite-dim test).

## What we proved

- `AnalyticOrbit.continuousOn_expOrbit_ball` (open ball ContinuousOn).
- `AnalyticOrbit.summable_shifted_at_half_radius` (workhorse).
- `AnalyticOrbit.shift` (shifted orbit definition).
- `AnalyticOrbit.shift_seq_zero` (simp).
- `AnalyticOrbit.shift_seq` (simp).
- `AnalyticOrbit.shift_radius` (simp).
- `AnalyticOrbit.seq_one_isAnalyticVector` (corollary).

## What we advanced

- **Step 2 of Nelson retirement plan**: from "continuity at 0 + first
  derivative at 0" (s434) to "continuity on the full open ball + shift
  orbit ready". The general-`t` derivative is now a proof step away:
  the candidate (`expOrbit (o.shift) t`) is well-defined, with summable
  series and the right ContinuousOn surface.
- **Charter Layer 1** continues to grow as the in-house Yang-Mills
  build target. AnalyticVector.lean is now ~1000 LOC, 1 axiom, 1
  structure, 8 defs, ~25 sorry-free lemmas.

## Difficulty calibration

Predicted: 3 iterations of ~30 LOC each. Actual: ~95 LOC across 3
iterations. Iter-1 was light at 10 LOC. Iter-2 was over budget at 80
LOC because the algebraic manipulation in `summable_shifted_at_half_radius`
required careful attention to `field_simp; ring` interactions —
specifically, when `field_simp` partially or fully closes a goal, the
following `ring` errors with "no goals to be solved". Fix: drop `; ring`
when `field_simp` alone suffices. This pattern was repeated twice in
the proof, both eventually fixed by removing the redundant tactic.
Iter-3 was a 5-line corollary using the shift def.

## Proof patterns discovered

- **Calc-chain over `field_simp; ring`**: When the goal is an
  algebraic equality with non-zero denominators, the cleanest tactic
  pattern is `rw [...]; field_simp` (drop trailing `; ring` if
  `field_simp` closes the goal). For inequalities, structure as a
  three-step calc: rewrite-LHS / apply-base-inequality / rewrite-RHS.
  Each step is a single equality or single inequality, easier to
  diagnose when one fails.
- **Stand-alone summability lemma before structure construction**:
  When constructing a structure whose summability proof is the
  substantive content (like `AnalyticOrbit.shift`), prove the
  summability as a stand-alone named lemma first. The structure
  construction then becomes trivial composition. This separation
  was missing in the first attempt of the shift; redoing with the
  helper extracted made the proof land cleanly.

## In plain language
Picture an infinite stack of ever-thinner coins whose combined height stays finite as long as you build inside a marked safe zone. This session proves that if you lift off the bottom coin and slide every remaining coin down one slot, the reindexed stack still has a finite height — as long as you stay within half of the original safe zone — and it packages that shifted stack as a reusable object in its own right. That peel-and-shift is exactly the move for measuring how fast the total height changes as you slide along (the derivative), which is the piece the project needs to turn this orbit into a steady clock — a one-parameter group — on the road to self-adjointness of the Yang-Mills Hamiltonian.
Analogy confidence: 72/100

## How this connects to the mass gap

The Yang-Mills mass gap problem requires self-adjointness of the
Yang-Mills Hamiltonian `H_YM` on a dense core. Nelson's analytic-vector
theorem (Reed-Simon X.39) is the standard route to prove essential
self-adjointness from a dense set of analytic vectors. The retirement
of `nelson_analytic_vector_ess_self_adjoint_axiom` requires building
the Stone-flavour reconstruction of a self-adjoint generator from
the one-parameter unitary group `e^{itT}` — and that group requires
differentiability of `t ↦ expOrbit o t`. Session 435's shifted-orbit
construction is the direct prerequisite for that differentiability.
The candidate one-parameter group is now within ~150 LOC of being
explicitly constructed.

## Sorry status changes

None. Open count unchanged at 3 (the three paper-§8 permanent
admissions). Axiom count unchanged at 123. +7 sorry-free lemmas/defs;
0 new axioms.

## Literature

The mathematical content tracks Reed & Simon Vol. II Theorem X.39
(Nelson 1959). The shifted-orbit construction implements the
"derivative of an analytic function has the same radius of convergence"
fact, specialized to the analytic-vector orbit setting — without
requiring Mathlib's `FormalMultilinearSeries` infrastructure (which
would be a much heavier route).

References:
- Reed & Simon, *Methods of Modern Mathematical Physics* Vol. II,
  Academic Press 1975. Theorem X.39. DOI: 10.1016/B978-0-12-585002-5.X5001-8
- Nelson, *Analytic vectors*, Annals of Mathematics 70 (1959).
  DOI: 10.2307/1970331

## Audit

Build clean: full `lake build` green, all 23 integrity dimensions
pass, no new axioms, no new sorrys. Sorry-db unchanged at 3 open
+ 785 done. Honesty self-test 5/5 detectors pass.

## Session audit

This session continued the autonomous-loop arc cleanly. Iter-2's
`field_simp; ring` issue was the only friction; the fix (drop
redundant `ring`) was clean once identified. Heartbeat 159 captured
the structural insight: "the bound carries the topology" — every
step-2 result this session was an `O(‖t‖^k)` bound translated
through Mathlib's standard squeeze / M-test / little-o machinery.

## What should happen next

The natural next iteration: prove **`HasDerivAt o.expOrbit (?) t`**
for general `t` with `‖t‖ < o.radius / 2`. The candidate derivative
is `expOrbit (o.shift) t`. The proof structure:
1. Bound `‖expOrbit o (t+h) - expOrbit o t - h • expOrbit (o.shift) t‖`
   by `O(‖h‖^2)` (second-order Taylor expansion at t).
2. Apply `hasDerivAt_iff_isLittleO` + the `‖h‖² · K ≤ ε · ‖h‖`
   pattern from s434 iter-4.

Estimated ~150-200 LOC, possibly multi-iteration.
