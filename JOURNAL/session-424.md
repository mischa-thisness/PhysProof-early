# Session 424 — 2026-05-07

## Goal

Iter-3 of the autonomous loop. Briefing reported regime LAND again
(no attackable sorrys, no housekeeping signals). Per s397 charter,
LAND iterations redirect to charter build queue. Within Layer 1's
analytic-vector infrastructure (scaffolded in iter-2), the natural
next step is closure properties of the analytic vector set — a
prerequisite for the future "analytic vectors form a complex linear
subspace" lemma. The iteration's task: prove closure under scalar
multiplication. Pure proof work, no new axioms.

## What we landed

One file extended (~60 new LOC), no new axioms, three new sorry-free
declarations.

**Extended `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`:**

- `AnalyticOrbit.smul` (def, ~30 LOC): given `o : AnalyticOrbit T x`
  and `c : ℂ`, constructs an `AnalyticOrbit T (c • x)`. The new
  sequence is `fun n => c • o.seq n`. Domain membership uses
  `Submodule.smul_mem`. Step relation uses `LinearMap.map_smul`
  composed with the original `seq_step`. Summability of the rescaled
  series uses `Summable.mul_left ‖c‖` after `norm_smul`-rewriting
  the term.
- `AnalyticVector.smul` (lemma, 4 LOC): destructures the orbit-data
  existential, applies `AnalyticOrbit.smul`, re-packs.
- `analyticVectorSet_smul_mem` (lemma, 3 LOC): membership-form of
  the `smul` closure, matching the `Submodule`-style API.

The orbit step proof relies on a definitional equality:
`(⟨c • o.seq n, _⟩ : T.domain) = c • ⟨o.seq n, _⟩` — both reduce
to the same element via `Submodule`'s `SMul` instance. Once that
equality is in scope, `LinearMap.map_smul` rewrites the goal in
one step.

The summability proof uses `Summable.mul_left` after rewriting
`fun n => ‖c • o.seq n‖ * r^n / n!` to
`fun n => ‖c‖ * (‖o.seq n‖ * r^n / n!)` via `norm_smul` and `ring`.

**Documentation:** updated CLAUDE.md L476's "239 nodes total" to
"240" (the new `analytic_vector` dashboard node added in iter-2 was
counted but L476 hadn't tracked it). Doc-freshness checker reports
clean.

## What we did NOT prove

- **`AnalyticVector.add`** — closure under addition. Genuinely
  harder than `smul` because two analytic vectors may have different
  radii of convergence; the combined orbit's radius is `min(r₁, r₂)`
  but constructing the combined sequence requires knowing both
  orbits at every step (the sequence `seq n = a.seq n + b.seq n`
  works because `T (seq n) = T (a.seq n) + T (b.seq n)` by linearity,
  and the sum of summable series is summable — but the proof needs
  triangle-inequality bookkeeping). Deferred to a future iteration.
- **The `Submodule` instance** for `analyticVectorSet T`. Needs
  both `smul` (this iteration) and `add` (deferred) plus zero (already
  proved iter-2). When `add` lands, the three together compose to
  produce `analyticVectorSet T : Submodule ℂ H` and the
  `HasDenseAnalyticVectors` predicate becomes density of a subspace.
- **Discharge of `nelson_analytic_vector_ess_self_adjoint_axiom`** —
  remains a principled named axiom with the iter-2 retirement plan.

## Difficulty calibration

Predicted: rated EASY (~30-40 minutes for the smul closure lemma,
following the orbit-data construction pattern). Actual: ~20 minutes
including the `(⟨c • x, _⟩ : T.domain) = c • ⟨x, _⟩` definitional
identification and the `norm_smul`/`ring`/`Summable.mul_left`
sequence. Right ballpark.

The single Lean friction point was the subtype equality
`(⟨c • o.seq n, smul_mem _ c h⟩ : T.domain) = c • (⟨o.seq n, h⟩ : T.domain)`
— rfl, but the goal-rewriter needs the equation explicitly.
Once `have h_subtype : ... := rfl` is in scope, `rw [h_subtype]`
exposes the linear-map-smul shape and `LinearMap.map_smul` fires
without further coaxing.

## What worked

- **Definitional rewriting at subtypes.** The `Submodule` SMul
  instance gives `c • ⟨x, h⟩ = ⟨c • x, smul_mem h⟩` by definition.
  Surfacing this as a `have ... := rfl` rather than computing via
  `simp [Submodule.coe_smul]` keeps the proof transparent and avoids
  the unfolding tax.
- **`Summable.mul_left ‖c‖`.** Mathlib's API for "constant multiple
  of a summable series is summable" is direct. Applied after
  `norm_smul`-rewriting the absolute-value factor.
- **Single-iteration scope.** The smul closure is one of three
  vector-subspace ingredients (zero, smul, add). Doing them
  one at a time keeps each iteration self-contained.

## Proof patterns

- **Subtype-SMul-rfl pattern:** when proving a property at
  `c • ⟨x, h⟩` in a `Submodule`, expose `(⟨c • x, smul_mem h⟩ : N)
  = c • ⟨x, h⟩ := rfl` and `rw` it before applying linearity.
  Reusable for any `LinearMap` over a `Submodule`-typed input.
- **Norm-rescale + `Summable.mul_left`:** for proving the rescaled
  series ∑ ‖c • s_n‖ * r^n / n! is summable, the recipe is:
  (1) `funext n` + `rw [norm_smul]` + `ring` to rewrite as
  `‖c‖ * (‖s_n‖ * r^n / n!)`; (2) `exact h.mul_left _`. Reusable
  for any summability-after-scaling proof.

## Sorry status changes

None. Open count unchanged at 3. Project-wide done count unchanged
in the headline view (the new lemmas are sorry-free additions;
sorry-db tracks tracked declarations, not every theorem in the
project — these add to the kernel's verified count without changing
the briefing's `done` field).

Axiom count unchanged at 123 (no new axioms this iteration).
Dashboard node count: 239 → 240 (the `analytic_vector` node now
appears in the scanner's pass).

## What we proved

Three sorry-free declarations:

- `AnalyticOrbit.smul` — orbit-data construction for `c • x`
- `AnalyticVector.smul` — closure under scalar multiplication
- `analyticVectorSet_smul_mem` — set-membership form

All three discharge via the `LinearMap.map_smul` + `Summable.mul_left`
recipe described above.

## What we advanced

- Charter Layer 1: AnalyticVector.lean grew from a scaffold (250 LOC,
  iter-2) to a structurally richer module (~315 LOC, iter-3) with
  one closure ingredient in place.
- Vector-subspace pathway: 1 of 3 ingredients (smul) now proved.
  Add (deferred) + zero (iter-2) complete the trio.
- No new axioms, no new sorrys, no new mathlibDebtItems.

## Formalization insights

The `Submodule.smul_mem` membership proof and the `Submodule` SMul
instance line up by design — `Submodule.smul_mem _ c h` is exactly
what the SMul instance uses for the membership component of
`c • ⟨x, h⟩`. So the `(⟨c • x, smul_mem h⟩ : N) = c • ⟨x, h⟩`
equality is genuinely `rfl`, not just propositionally true.

The `norm_smul + ring + Summable.mul_left` recipe for the rescaled
power series works because `‖c‖` is a real constant and the
factorial division is a real operation. If the iteration index were
ever moved to ENNReal or the constant were operator-valued, the
recipe would need adjustment.

## Literature

No new external citations consulted. Internal references:
- `docs/YANG-MILLS-CONSTRUCTION.md` §1 Layer 1 (the charter target).
- `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean` (iter-2
  scaffold, the structure being extended).
- Mathlib's `Submodule` API for `smul_mem` and the SMul instance.
- Mathlib's `Summable.mul_left` for series-rescaling.

## In plain language
Picture a shelf of "well-behaved" recordings, where well-behaved means that when you feed one through the same echo box over and over, the combined loudness of all its echoes stays finite instead of blowing up, holding together up to some feedback setting r. This session proves that turning the volume knob on such a recording (multiplying it by any fixed number) leaves it just as well-behaved, with the exact same feedback threshold r: the knob's factor scales every echo by the same amount and pulls straight out of the running total, so it can never push the sum over the edge. It is one of three shelf-stays-a-shelf checks (leave it at silence, turn the knob, mix two together) that together would certify the well-behaved set as a proper subspace.
Analogy confidence: 76/100

## Open questions

- **Is the Submodule lift of `analyticVectorSet T` worth doing now?**
  The `Submodule` API would expose more downstream surface: density
  could become `(submodule_of_analytic_vectors).IsDense` which connects
  to Mathlib's submodule-density lemmas. But it requires the `add`
  ingredient first, and the immediate Nelson theorem consumer doesn't
  need the Submodule wrapper. Deferred.
- **Should `AnalyticOrbit` itself be `Submodule`-aware?** Currently
  the structure carries raw `H`-valued sequences. A future refactor
  could carry `T.domain`-valued sequences for type-level guarantee
  of domain membership. Cost: more elaboration friction. Benefit:
  one less field in the structure. Probably not worth the refactor
  unless the `add` proof gets messy.
- **What's the minimum scope for `add`?** Two orbits with different
  radii: combined orbit has `radius := min r₁ r₂`. Combined sequence
  `seq n = a.seq n + b.seq n` works. Summability follows from the
  sum of summable series. But the `seq_step` proof needs the linear
  map's additivity, which is `LinearMap.map_add`. Estimated ~50-70 LOC.

## Audience

What this iteration built: closure of the analytic vector set under
scalar multiplication. In physics terms, this says: if `x` is an
analytic vector for the Hamiltonian `H` (you can apply `H` to `x`
arbitrarily many times and the iterated norms `‖H^n x‖` stay bounded
by some `n!/r^n`), then `c · x` (any complex scalar multiple) is too
— with the same convergence radius. The mathematical content is
trivial in spirit (linearity), but type-theoretically the proof
needs to navigate `Submodule` membership proofs at every step.

The iteration's value is two-part: (1) the closure lemma itself,
which sits on the path to "the analytic vector set is a complex
linear subspace"; (2) the proof patterns extracted (subtype-SMul-rfl
and norm-rescale-summable), reusable in future iterations as the
analytic-vector machinery grows.

## Reference

- Commit: this iteration's commit (see git log).
- Modified: `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`,
  `CLAUDE.md`.
- Build: `lake build PhysProof.Analysis.UnboundedOperator.AnalyticVector`
  clean. Full project build cached from iter-2.
