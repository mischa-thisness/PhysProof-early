# Session 597 — `D̄ = D_max`: the abstract closure made explicit

## Goal

Iteration 10. The capstone of the s588→s597 arc: prove `D_max ⊆ D̄` (the
truncation estimate flagged in s596), which with s596's `D̄ ⊆ D_max` gives
**`D̄ = D_max`** — the abstract closure of the core diagonal operator *is* the
explicit maximal multiplication operator. Then `D_max` self-adjoint.

## What we proved

In `DiagonalOperatorSpectrum.lean` (+3, +import `DiagonalOperatorMaximal`):

- **`diagOpMax_le_closure`** — `D_max ⊆ D̄`. Every maximal-domain graph point
  `(x, D_max x)` is the limit of its finite truncations, each a graph point of the
  core. Concretely: both coordinates are `lp` sums of basis vectors
  (`lp.hasSum_single`), the partial-sum *pairs* lie in the submodule `Γ(diagOp)`
  (`HasSum.prodMk` + `Submodule.sum_mem`, each term a single-graph-point
  `(eₖ·xₖ, λₖ eₖ·xₖ)`), and they converge to `(x, D_max x)`
  (`mem_closure_of_tendsto`), which is therefore in `closure Γ(diagOp) = Γ(D̄)`.
  The s584 density argument, run on the graph.
- **`closure_diagOp_eq_diagOpMax`** — **`D̄ = D_max`**, by antisymmetry of the two
  inclusions + `UnboundedOperator.ext`. **Axiom-free.**
- **`diagOpMax_isSelfAdjoint`** — `D_max` is self-adjoint (`= D̄`, self-adjoint by
  s593). The explicit unbounded self-adjoint operator `(D_max x)ₖ = λₖ xₖ` on
  `{Σ λₖ²|xₖ|² < ∞}`.

## The footprint (and what it says)

- `closure_diagOp_eq_diagOpMax` (`D̄ = D_max`): `[propext, Classical.choice,
  Quot.sound]` — **axiom-free.** The *identity* of the abstract closure and the
  explicit operator needs no axiom; it is pure construction.
- `diagOpMax_isSelfAdjoint`: inherits `nelson_…_axiom` — only the *self-adjointness*
  carries the toll, exactly where the genuine analytic content (deficiency
  indices / Nelson) lives. The operator's *identity* and *closedness* are clean.

That `D̄ = D_max` is axiom-free is the satisfying part: the thing that was, two
sessions ago, an abstract `Submodule.toLinearPMap` of a topological graph closure
is now — with no axiom — literally the operator `x ↦ (λₖ xₖ)` on a domain you can
write down.

## What worked / what didn't

- **Worked, first try.** The whole capstone compiled on the first build. The
  truncation proof reused the s584 `finiteSupp_dense` skeleton almost verbatim:
  `HasSum.prodMk` to sum the two coordinates together, each summand a
  single-graph-point in `Γ(diagOp)`, `Submodule.sum_mem` for the partial sums,
  `mem_closure_of_tendsto` for the limit. No analysis I hadn't already built.
- **Worked:** `lp.single_smul` (`single i (c•a) = c • single i a`) is exactly the
  identity that says `diagOp(eₖ·xₖ) = λₖ eₖ·xₖ` is the single `λₖ xₖ`.

## Proof patterns discovered

- **Operator equality from two extension inclusions.** `S = T` for unbounded
  operators reduces (via `ext`) to `Γ(S) = Γ(T)`, i.e. two graph-set inclusions —
  here one from minimality (s596) and one from a truncation/density argument. The
  abstract↔explicit identification is exactly an antisymmetry of graph inclusions.
- **A graph closure is a density argument on pairs.** Showing `(x, Tx)` is a graph
  limit is the *same* `lp.hasSum_single` + `Submodule.sum_mem` move as showing `x`
  is a vector limit — run on the product `Γ ⊆ H × H` via `HasSum.prodMk`. The s584
  density proof generalizes coordinate-for-coordinate.

## Difficulty calibration

Predicted: the truncation the one new content, ~50 LOC, fiddly. Actual: ~30 LOC,
first-try clean — because s584 (density) and s595–596 (coordinate convergence) had
already built and debugged every component. The arc's earlier rungs paid for this
one.

## Literature

- **M. Reed & B. Simon**, *Methods of Modern Mathematical Physics I* (1972), VIII.3 — a
  symmetric operator on a core, its closure, and the maximal multiplication
  operator coincide; this is that coincidence, formalized for the discrete diagonal.

## In plain language
Picture a giant mixing board with one slider per audio channel, where slider k simply multiplies channel k by a fixed gain λₖ, and you only accept inputs whose output stays at finite loudness. Two people described this same board differently: one wrote out the full gain chart directly ("multiply channel k by λₖ, for every allowed input"), the other described it only indirectly as "the natural completion of the little demo where you're allowed to touch finitely many sliders at a time." This session proves the two descriptions are the exact same board — every full setting is just the limit of settings that adjust finitely many sliders — and that matching them up is pure bookkeeping needing no extra assumption, even though separately confirming the board is perfectly balanced (self-adjoint) still leans on one deeper analytic fact.
Analogy confidence: 79/100

## How this connects to the bigger picture

This closes the central question of the s588→s597 arc: *what is the self-adjoint
operator `D̄`?* The answer is now fully explicit and (for the identity) axiom-free:
`D̄ = D_max`, the multiplication operator `(λₖ xₖ)` on `{Σ λₖ²|xₖ|² < ∞}`. The
payoff for the spectrum is decisive: `D̄`'s resolvent `(D̄ − z)⁻¹` is no longer an
abstract inverse on an abstract domain — it is the *explicit* diagonal operator
`diag(1/(λₖ − z))`, bounded by `1/dist(z, {λₖ})`. The full spectrum
`σ(D̄) = closure{λₖ}` is now a computation on a written-down operator, not a fact
about an abstraction.

## What should happen next

- **The bounded resolvent** `(D_max − z)⁻¹ = diag(1/(λₖ − z))` for
  `z ∉ closure{λₖ}`: define it as a `ContinuousLinearMap` (bounded by
  `1/dist(z, {λₖ})`), check it inverts `D_max − z` on the maximal domain, conclude
  `z ∈ ρ(D_max)`. With `σₚ(D_max) = {λₖ}` (transported via `D̄ = D_max` from s588),
  this gives `σ(D_max) = closure{λₖ}` — the full spectrum.
- Transport `σₚ(N̄) = ℕ`, ground state, gap to `D_max`/`N_max` now that `D̄ = D_max`
  (the s594 transport already gives `⊆`; equality is the resolvent's job).

## Open questions

- The resolvent's boundedness needs `‖(1/(λₖ − z)) yₖ‖ ≤ (1/dist) ‖yₖ‖`
  coordinatewise then `lp.norm_mono` — the same lever as the s584 orbit bound. Does
  `dist(z, {λₖ}) > 0` need `closure{λₖ}` closed (it is) and `z` outside it, i.e. a
  positive `iInf`/`sInf` distance? That infimum-positivity is the one new estimate.

## Sorry status changes

None. 3 new sorry-free theorems; open pool unchanged at 11.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean` (+3,
  +`DiagonalOperatorMaximal` import)

## Session audit

- Full build: green (8569 jobs).
- `assert_no_sorry` guards on all new declarations.
- `#print axioms`: `D̄ = D_max` axiom-free; only `D_max` self-adjointness carries
  Nelson (documented).

## Activity log highlights

D_max ⊆ D̄ via s584 density pattern on the graph (HasSum.prodMk + sum_mem) →
D̄ = D_max by antisymmetry (axiom-free) → D_max self-adjoint → full build green,
first try.
