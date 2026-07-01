# Session 663 — 2026-06-16

> _The off-diagonal form becomes a measure: countable additivity, first try._

Regime: PROOF · active pillar: riemann · autonomous loop iteration 2 (continuing
the s662 off-diagonal arc).

## Goal

Continue the off-diagonal sesquilinear arc landed in s662. That session built the
*per-set* structure of `S ↦ ⟨x, E(S) y⟩`: the collapse, the polarisation identity
(`inner_proj_eq_polarization`), Hermitian symmetry, and *finite* additivity. The
predicted next brick (s662 journal "Predictions for next session" + the open
question) was **countable additivity** — the one remaining axiom needed to call
`S ↦ ⟨x, E(S) y⟩` a genuine **complex measure** `μ_{x,y}`, and the property a
spectral integral `⟨x, f(A) y⟩ = ∫ f dμ_{x,y}` integrates against.

The #1 ranked target `haagKastler_is_lcqft_on_minkowski_unconditional` was
**declined again** (the unchanged scanner re-ranks the `PEmpty.elim` phantom each
warm-start; ≈11 refusals now). Named per invariant #11.

## What we proved

One genuine, axiom-clean (`propext / Classical.choice / Quot.sound` only),
sorry-free, `assert_no_sorry`-guarded theorem in
`PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean`:

- **`hasSum_inner_proj`** — for a countable disjoint family of bands `f`,
  `HasSum (fun i => ⟨x, E(f i) y⟩) ⟨x, E(⋃ i, f i) y⟩`. Countable additivity of the
  off-diagonal projection form.

With s662's `inner_proj_conj_symm` (Hermitian symmetry) and `inner_proj_pair_add`
(finite additivity), this completes the measure axioms: `S ↦ ⟨x, E(S) y⟩` is a
**Hermitian complex measure** `μ_{x,y}`, the off-diagonal counterpart of the real
diagonal `scalarPVMMeasure E x`.

## What we advanced but didn't complete

Packaging `μ_{x,y}` as a *literal* `MeasureTheory.ComplexMeasure ℝ` (or
`VectorMeasure ℝ ℂ`) is the obvious next step but a genuine separate brick: the
`VectorMeasure` structure requires `not_measurable' : ¬MeasurableSet S → m S = 0`,
which the total set function `S ↦ ⟨x, E(S) y⟩` does **not** satisfy (`E.proj` is
defined on all sets); it needs the same `Measure.ofMeasurable`-style restriction the
diagonal `scalarPVMMeasure` uses. Today proves the `m_iUnion'` field exists
(`hasSum_inner_proj`); the wrapper is next.

## What worked / what didn't

- **The polarised-`iUnion` route worked first build.** s662's journal left this as an
  open question — "is countable additivity cleanest via the complex polarisation of
  the four diagonal `μ`'s `iUnion`, or directly from `proj` countable additivity in
  SOT?" The polarisation route answered **yes** on the first compile: each
  `⟨x, E(f i) y⟩` is the polarisation (`inner_proj_eq_polarization`, s662) of four
  diagonal squared norms, each a `HasSum` by `hasSum_norm_sq_proj`; a `HasSum` is
  closed under the linear combination `(A − B + (C − D)·i)/4`
  (`HasSum.sub/.add/.mul_right/.div_const`, coerced `ℝ → ℂ` by `Complex.hasSum_ofReal`),
  and `inner_proj_eq_polarization` re-folds it to the inner product at both the
  summand and the union.
- **`convert hcomb using 2 with i` + `push_cast; ring`** closed the `^2`-vs-`*` and
  coercion-ordering gap (polarisation gives `(‖·‖:ℂ)^2`; `hasSum_norm_sq_proj` gives
  `(‖·‖*‖·‖:ℝ):ℂ`) at exactly the two leaves (summand, total) without manual
  bookkeeping.
- **Nothing failed** — the s662 arc made this a composition, not a fresh derivation.
  That is the payoff of building the per-set polarisation identity as a reusable
  brick rather than inlining it.

## Proof patterns discovered

- **A reusable per-set identity composes into a countable-additivity proof for free
  (modulo `HasSum` linearity).** Once `⟨x, E(S) y⟩` was written as a fixed linear
  combination of four diagonal squared norms (s662), countable additivity reduced to
  "a `HasSum` is closed under that linear combination" — no new analysis. The
  generalisation: when a complex set function is the polarisation of finitely many
  real positive ones, it inherits *every* measure-theoretic limit property the real
  ones have (additivity, σ-additivity, regularity) by the same linear-combination
  closure. Polarisation transports measure structure, not just values.

## Difficulty calibration

- `hasSum_inner_proj`: rated EASY–MEDIUM, actually EASY — reason: predicted
  "single-session, polarised `iUnion`"; landed first build, the `HasSum` combinators
  and `Complex.hasSum_ofReal` exactly the named pieces. Over-estimation streak on this
  inner-product surface continues — composition over derivation.
- `hasSum_inner_proj` (route choice): rated UNCERTAIN, actually polarised-`iUnion`
  clean — reason: the s662 open question (polarised `iUnion` vs direct SOT `proj`
  additivity) resolved to the former; reusing `inner_proj_eq_polarization` reduced
  σ-additivity to `HasSum` linear-closure with no new analysis.
- `hasSum_inner_proj` (cast plumbing): rated the-likely-time-sink, actually one line
  — reason: the `(‖·‖:ℂ)^2`-vs-`(‖·‖*‖·‖:ℝ):ℂ` gap closed by `convert hcomb using 2
  with i` exposing exactly the summand + total leaves, each `push_cast; ring`.

## Literature

- **Reed & Simon**, *Methods of Modern Mathematical Physics I*, §VII: the spectral
  theorem builds the bounded functional calculus from the off-diagonal sesquilinear
  form `(x,y) ↦ ⟨x, f(A) y⟩ = ∫ f dμ_{x,y}`, where `μ_{x,y}` is the **complex
  spectral measure** obtained by polarising the diagonal `μ_x`. Today supplies the
  countable-additivity axiom of that `μ_{x,y}`.
- **The Functional Calculus Approach to the Spectral Theorem** (arXiv:2003.06130):
  the inner product depends sesquilinearly on the spectral measure; the off-diagonal
  complex measure is the polarisation of the diagonal, countable additivity included
  — the abstract fact our `hasSum_inner_proj` instantiates in-house.
  ([arXiv:2003.06130](https://arxiv.org/abs/2003.06130))
- **Conway**, *A Course in Functional Analysis*, §IX (the spectral theorem for normal
  operators): the complex spectral measure `μ_{x,y}(Δ) = ⟨E(Δ)x, y⟩` is countably
  additive as a consequence of the strong σ-additivity of the projection-valued
  measure — exactly the `proj_iUnion_disjoint` → `hasSum_norm_sq_proj` →
  `hasSum_inner_proj` chain made explicit here.

## Formalization insights

- **`Complex.hasSum_ofReal` + the `HasSum` ring combinators are the bridge from a
  real σ-additive measure to a complex one.** The pattern `Complex.hasSum_ofReal.mpr`
  (lift each real `HasSum` to ℂ), then `.sub/.add/.mul_right Complex.I/.div_const 4`,
  then `convert … using 2 with i` + `push_cast; ring`, is the reusable idiom for any
  "complex measure = polarisation of real measures" construction.
- **Total set functions block the literal `VectorMeasure` wrapper.** `S ↦ ⟨x,E(S)y⟩`
  is defined on *all* sets, so `VectorMeasure.not_measurable'` fails; the literal
  measure needs the `Measure.ofMeasurable` restriction idiom the diagonal already
  uses. Worth noting before pricing the wrapper as trivial.

## In plain language
Think of slicing a long measuring strip into countlessly many non-overlapping pieces and taking a reading on each, so the pieces always total the reading for the whole strip — that adds-up-perfectly rule is what makes something a proper measure. Here the reading is a complex number built by one fixed recipe (subtract the second of four readings, then add a quarter-turn twist of the third and fourth) out of four ordinary positive length-like readings that were already known to total correctly piece-by-piece. The session showed that because each of those four already adds up across infinitely many slices, the combined complex reading inherits the same total-up-perfectly behavior automatically, with no fresh checking — turning the slice-by-slice spectral readings into one bona fide complex measure.
Analogy confidence: 80/100

## How this connects to the mass gap

The functional calculus `f(A) = ∫ f dE` becomes an *operator* (not just a diagonal
quadratic form) through the off-diagonal `⟨x, f(A) y⟩ = ∫ f dμ_{x,y}`. That integral
needs `μ_{x,y}` to be a genuine (countably additive) complex measure — supplied
today. It is the σ-additivity half of the spectral-theorem reconstruction that turns
the mass-gap spectral data into composable operators, on both the Yang–Mills and the
Berry–Keating/Riemann pillars.

## What should happen next

- **Package `μ_{x,y}` as a literal `ComplexMeasure ℝ`** via the `Measure.ofMeasurable`
  restriction idiom (so non-measurable sets map to 0), with `hasSum_inner_proj` as the
  `m_iUnion'` field. Then the spectral integral `∫ f dμ_{x,y}` has an object.
- **Then Riesz-represent** `(x,y) ↦ ⟨x, f(A) y⟩` to recover bounded `f(A)`
  off-diagonal — the terminal capstone (Reed & Simon §VII; multi-session).
- `prop-2026-06-15-002` (Gap-1 structural choice) still gates the Stone bridge;
  `prop-2026-06-15-001` (axiom-gate live wiring) still awaits a decision — owner calls.

### Previous predictions

s662 predicted: "the `μ_{x,y}` complex-measure construction (countable additivity via
polarised `iUnion`) is EASY–MEDIUM and single-session." **Hit exactly** — the
countable-additivity theorem landed single-session via the polarised `iUnion`, first
build. The literal-`ComplexMeasure` wrapper (which s662 lumped into "the measure
object") turns out to be a *separable* further brick (the `not_measurable'` obstacle),
sharpening the estimate.

### Predictions for next session

The literal `ComplexMeasure ℝ` wrapper is EASY (mirror `scalarPVMMeasure`'s
`Measure.ofMeasurable` construction, supply `hasSum_inner_proj`); the Riesz operator
recovery is HARD/multi-session.

## Open questions

- Does the literal `μ_{x,y} : ComplexMeasure ℝ` want the `Measure.ofMeasurable`
  idiom (restrict to measurable sets, like `scalarPVMMeasure`), or is a direct
  `VectorMeasure` constructor with `not_measurable'` discharged by `E.proj`-on-
  non-measurable-sets cleaner? The former reuses proven scaffolding; the latter avoids
  a restriction layer but needs a convention for `E.proj` off the Borel σ-algebra.

## Sorry status changes

- Open sorrys: **20 → 20 (unchanged)** — by design; charter-layer construction beside
  the wall. Genuine-proof count +1 (`hasSum_inner_proj`). No tracked sorry closed.

## Session audit

- Build: **clean** (full `lake build`).
- New decls: 1 (`hasSum_inner_proj`), `assert_no_sorry`-guarded, axiom-clean
  (`propext / Classical.choice / Quot.sound`).
- SVG: `JOURNAL/session-663.svg` hand-authored (σ-additivity / polarised-iUnion motif).
- Phantom #1 `haagKastler_…_unconditional` declined (≈11th refusal), named per
  invariant #11.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` — +1 theorem
  (`hasSum_inner_proj`) + 1 `assert_no_sorry` guard.
- `JOURNAL/session-663.svg` — new session art.

## Activity log highlights

- Declined ranked-#1 phantom (iter 2); continued the s662 off-diagonal arc.
- Pinned `hasSum_norm_sq_proj`, `proj_iUnion_disjoint`, `Complex.hasSum_ofReal`, the
  `HasSum` ring combinators.
- Landed `hasSum_inner_proj` first build via the polarised-`iUnion` route; verified
  axiom-clean; full build clean; journal + SVG.
