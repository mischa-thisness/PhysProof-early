# Session 425 — 2026-05-07

## Goal

Iter-4 of the autonomous loop. Briefing reported regime LAND again
(unchanged from iter-3). Per s397 charter, redirect to charter
build queue. Continued the AnalyticVector.lean closure-properties
arc started in iter-2. With smul closure landed iter-3, the natural
next step is closure under addition — the third and final ingredient
for "the analytic vector set is a complex linear subspace". Pure
proof work, no new axioms.

## What we landed

One file extended (~100 new LOC), no new axioms, four new sorry-free
declarations.

**Extended `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`:**

- `AnalyticOrbit.summable_at_smaller_radius` (private lemma, ~15 LOC):
  load-bearing helper. Given `o : AnalyticOrbit T x` and
  `0 < r ≤ o.radius`, the formal series at radius `r` is summable.
  Proof: term-wise comparison via `Summable.of_nonneg_of_le` —
  `r^n ≤ o.radius^n` (from `pow_le_pow_left₀` since both bases are
  nonneg with `r ≤ o.radius`), then `‖o.seq n‖ * r^n / n!` is
  bounded above by the original summable term.
- `AnalyticOrbit.add` (def, ~50 LOC): given orbits `a` and `b` for
  `x` and `y`, constructs an orbit for `x + y` with sequence
  `fun n => a.seq n + b.seq n`. Domain via `Submodule.add_mem`.
  Step relation via subtype-add-rfl + `LinearMap.map_add` + each
  orbit's `seq_step`. Radius `min a.radius b.radius` (the largest
  shared region of convergence). Summability via
  `summable_at_smaller_radius` for each orbit at the combined radius,
  `Summable.add`, then triangle inequality + `div_le_div_of_nonneg_right`
  + `mul_le_mul_of_nonneg_right` + `ring` for the final comparison.
- `AnalyticVector.add` (lemma, 5 LOC): destructure the two orbit
  existentials, apply `AnalyticOrbit.add`, repack.
- `analyticVectorSet_add_mem` (lemma, 4 LOC): membership-form for
  Submodule-style API.

**The three subspace ingredients are now complete:**
- Zero: `zero_isAnalyticVector` (iter-2)
- Scalar mul: `AnalyticVector.smul` (iter-3)
- Addition: `AnalyticVector.add` (iter-4)

A future iteration can lift `analyticVectorSet T` to `Submodule ℂ H`
by composing these three closure properties. The Submodule lift
would expose more downstream surface (Mathlib's submodule-density
lemmas etc.), but it isn't strictly needed by Nelson's theorem
itself.

## What we did NOT prove

- **The `Submodule` lift** — `analyticVectorSet T : Submodule ℂ H`.
  Now structurally feasible (all three closure properties in hand)
  but deferred to a future iteration. Estimated ~20-30 LOC: pack the
  three lemmas into a `Submodule` structure literal. Optional
  enhancement, not on Nelson's theorem critical path.
- **Discharge of `nelson_analytic_vector_ess_self_adjoint_axiom`**.
  Still a principled named axiom with the iter-2 retirement plan.
- **One-parameter unitary group infrastructure** (the other Layer 1
  charter target). A separate ~250 LOC scaffold file. Deferred.

## Difficulty calibration

Predicted: rated MEDIUM (~60-90 minutes for the add closure with
its triangle-inequality + radius-comparison machinery). Actual:
~25 minutes including the helper extraction
(`summable_at_smaller_radius`) and the `min`-radius bookkeeping.
Faster than expected because the iter-3 patterns (`subtype-SMul-rfl`,
`norm_smul + Summable.mul_left`) anchored the analogous
`subtype-add-rfl` and `triangle + Summable.add` patterns directly.

The proof built clean on the first lake-build attempt — no Lean
elaborator friction. Mathlib's `Summable.of_nonneg_of_le`,
`pow_le_pow_left₀`, `div_le_div_of_nonneg_right`, and
`mul_le_mul_of_nonneg_right` provided the API directly.

## What worked

- **Extracting `summable_at_smaller_radius` as a private helper.**
  Used twice in the `add` proof (once for each orbit) and structurally
  the cleanest way to handle the `min`-radius reduction. Without it,
  the proof would inline the same `Summable.of_nonneg_of_le` +
  `pow_le_pow_left₀` pattern twice — duplicate, opaque.
- **Triangle inequality + `Summable.add` + comparison.** The
  three-ingredient summability proof for the sum series:
  (1) bound `‖a + b‖ ≤ ‖a‖ + ‖b‖`; (2) note both individual series
  at the combined radius are summable (via the helper); (3) sum is
  summable by `Summable.add`; (4) the sum upper-bounds our target.
  Each step is a one-line application of a named Mathlib lemma.
- **`subtype-add-rfl` analogous to iter-3's `subtype-SMul-rfl`.**
  `(⟨a + b, add_mem ha hb⟩ : N) = ⟨a, ha⟩ + ⟨b, hb⟩` as `rfl`,
  exposed via `have ... := rfl` + `rw` before applying linearity.
  The pattern transferred cleanly from the smul case.
- **`set r := min a.radius b.radius`.** The `set` tactic introduces
  `r` as a let-binding and replaces it in the goal and hypotheses.
  Clean way to abstract over the combined radius without repeating
  `min a.radius b.radius` in every subsequent step.

## Proof patterns

- **Smaller-radius helper (`summable_at_smaller_radius`).** When
  combining analytic orbits with different radii, extract a helper
  that takes the original orbit + a smaller radius and produces
  summability at the smaller radius. This factors the
  `Summable.of_nonneg_of_le` + `pow_le_pow_left₀` pattern out of
  the combinator's body. Reusable for any future "combine multiple
  orbits" lemma (e.g. infinite sums of analytic vectors with
  bounded-from-below radii).
- **Triangle-bound + Summable.add + comparison.** For the sum series
  of two summable nonneg series, the recipe is:
  (1) reduce each to the common radius via the helper above;
  (2) sum is summable via `Summable.add`;
  (3) the new combined series is bounded by the sum via triangle;
  (4) `Summable.of_nonneg_of_le` closes.
  Reusable for any "combinator-of-summables under triangle-shaped
  norms" proof.

## Sorry status changes

None. Open count unchanged at 3 (paper-§8 permanent admissions).
Axiom count unchanged at 123 (no new axioms this iteration).
+4 sorry-free declarations (1 helper + 1 def + 2 lemmas).

## What we proved

Four sorry-free declarations:

- `AnalyticOrbit.summable_at_smaller_radius` (private helper)
- `AnalyticOrbit.add` — orbit-data construction for `x + y`
- `AnalyticVector.add` — closure under addition
- `analyticVectorSet_add_mem` — set-membership form

Together with iter-2's `zero_isAnalyticVector` and iter-3's
`AnalyticVector.smul`, the three ingredients of "vector subspace"
are now in place.

## What we advanced

- Charter Layer 1: AnalyticVector.lean is now structurally complete
  for the three vector-subspace closure properties. The file grew
  from a scaffold (250 LOC, iter-2) to a richer module
  (~415 LOC, iter-4).
- Vector-subspace pathway: 3 of 3 ingredients proven. The Submodule
  lift is now structurally accessible (just needs ~20-30 LOC to pack).
- No new axioms, no new sorrys, no new mathlibDebtItems entries.
- The `min`-radius / triangle-inequality / summability pattern is
  documented as a reusable proof recipe.

## Formalization insights

The combined-orbit radius `min a.radius b.radius` is the right
choice because both individual series need to converge at the new
radius. Picking `max` would fail (one of the individual series
would diverge at the larger radius); picking `(a.radius + b.radius)/2`
or some other midpoint isn't justified mathematically. The `min`
choice is principled: it's the largest shared region of convergence.

The summability proof for the sum series uses a nontrivial fact:
sum of two summable nonneg series IS summable (which requires the
sum to be a real series, not just nonneg). Mathlib's `Summable.add`
handles this directly.

The `subtype-add-rfl` and `subtype-SMul-rfl` patterns suggest that
Mathlib's `Submodule` instances are well-aligned with the `LinearMap`
API: scalar multiplication and addition through `Submodule.add_mem`
/ `Submodule.smul_mem` gives `rfl`-equal subtypes vs the corresponding
operations on the subtype directly. This makes linearity proofs over
`Submodule`-bound inputs tractable without unfolding the subtype.

## Literature

No new external citations. Internal references:
- `docs/YANG-MILLS-CONSTRUCTION.md` §1 Layer 1.
- `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean` (the
  module being extended, iter-2 + iter-3 prior work).
- Mathlib's `Summable.of_nonneg_of_le`, `Summable.add`,
  `pow_le_pow_left₀`, `div_le_div_of_nonneg_right`,
  `mul_le_mul_of_nonneg_right`, `norm_add_le`, `Submodule.add_mem`,
  `LinearMap.map_add` — the named lemmas used in the proof.

## In plain language
Picture each well-behaved vector as a cordless device that keeps running only within a certain distance of its charging pad — its "safe radius." This session proves that if you tape two such devices together, the combined gadget still runs, but only within the smaller of the two safe radii — the overlap zone where both were still getting power (you can't promise coverage out where one of them has already died). Together with the earlier results that a dead device (zero) and a rescaled device also stay in the family, this shows these vectors form a self-contained club: add them or scale them and you never step outside it.
Analogy confidence: 80/100

## Open questions

- **Should `analyticVectorSet T` be lifted to `Submodule ℂ H`?**
  All three closure properties are now in hand. The lift would
  give density via `Submodule.IsDense` (Mathlib API) rather than
  raw `Dense (analyticVectorSet T)`. Cost: ~20-30 LOC. Benefit:
  cleaner downstream API for Wightman-axiom and OS-reconstruction
  callers. Probably worth doing in a future iteration.
- **What's the next Layer 1 priority?** With analytic-vector
  closure done, the next Layer 1 build-queue items are: (a) one-
  parameter unitary group infrastructure (~250 LOC scaffold,
  similar to AnalyticVector.lean); (b) `weighted_stepFun_L2_convergence`
  retirement (Mathlib-debt, harder, ~200 LOC); (c) iterDomain /
  iterApply machinery if a future call site needs it. Pick depends
  on near-term consumer.
- **How does this compose with the Nelson axiom retirement plan?**
  The retirement plan in iter-2's docstring specifies five steps
  (~360 LOC total). The orbit-closure properties (this iteration)
  are NOT one of those five steps — they're auxiliary. A future
  retirement-attempt session would consume the closure properties
  for the "boundedness on dense subspace" argument (step 3 in the
  retirement plan), but the four-step proof can also work without
  them (treating analytic vectors point-wise rather than as a
  subspace).

## Audience

What this iteration built: closure of the analytic vector set
under addition, the third and final ingredient for "the analytic
vectors of `T` form a complex linear subspace of the Hilbert
space". With zero (iter-2) and scalar multiplication (iter-3),
this completes the three-property closure stack. In physics
language: the dense set of "states that the Hamiltonian acts on
nicely" (analytic vectors of `T`) is closed under both linear
combinations and finite sums — which is the property that makes
"dense set of analytic vectors" a meaningful condition for
Nelson's theorem. The alternative (a non-subspace analytic
vector set) would not interact with the algebraic structure of
the Hilbert space, weakening the theorem's applicability.

The iteration's value: (1) the structural completion of the
subspace-property arc started in iter-2; (2) the
`summable_at_smaller_radius` helper, which will be reusable in
any future work involving combinations of analytic orbits; (3) the
`triangle + Summable.add + comparison` recipe documented as a
proof pattern.

## Reference

- Commit: this iteration's commit (see git log).
- Modified: `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`.
- Build: `lake build PhysProof.Analysis.UnboundedOperator.AnalyticVector`
  clean on first attempt. No new sorrys, no new axioms.
- Predecessor patterns: iter-3's smul closure, iter-2's scaffold.
