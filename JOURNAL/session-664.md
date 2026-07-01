# Session 664 — 2026-06-16

> _The off-diagonal form gets its object: μ_{x,y} is now a literal ComplexMeasure ℝ._

Regime: PROOF · active pillar: riemann · autonomous loop iteration (continuing the
s660–s663 off-diagonal spectral arc).

## Goal

Close the brick the s663 journal predicted and the s663 open question framed:
package the off-diagonal sesquilinear form `S ↦ ⟨x, E(S) y⟩` — fully axiomatized
last session as a Hermitian complex measure `μ_{x,y}` (Hermitian symmetry +
finite additivity + countable additivity via `hasSum_inner_proj`) — as a **literal**
`MeasureTheory.ComplexMeasure ℝ`. Until the abstract measure becomes a concrete
object, the spectral integral `⟨x, f(A) y⟩ = ∫ f dμ_{x,y}` has nothing to integrate
against; the wrapper is the object that integral names.

The s663 journal posed the design fork explicitly (its "Open questions"): does the
literal `μ_{x,y}` want the `Measure.ofMeasurable` restriction (set to `0` off the
Borel σ-algebra, like the diagonal `scalarPVMMeasure`), or a *direct* `VectorMeasure`
constructor with `not_measurable'` discharged by some `E.proj` convention off the
Borel sets? Resolving that fork — honestly — was the session's real content.

The #1 ranked target `haagKastler_is_lcqft_on_minkowski_unconditional` was **declined
again** (the unchanged scanner re-ranks the `PEmpty.elim` phantom each warm-start;
≈12 refusals now). Named per invariant #11.

## What we proved

One genuine `noncomputable def` and three genuine, axiom-clean (`propext /
Classical.choice / Quot.sound` only), `assert_no_sorry`-guarded declarations in
`PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean`:

- **`offDiagComplexMeasure E x y : MeasureTheory.ComplexMeasure ℝ`** — the
  off-diagonal complex spectral measure `μ_{x,y}` as a genuine vector measure. Its
  three structure fields are exactly the off-diagonal facts of the arc: `empty'` is
  `E(∅) = 0`, `not_measurable'` is the restriction convention, and `m_iUnion'` **is**
  `hasSum_inner_proj` (s663) — the σ-additivity field the whole arc was building
  toward.
- **`offDiagComplexMeasure_apply`** — `μ_{x,y}(S) = ⟨x, E(S) y⟩` on every Borel `S`.
  The defining identity: the wrapper genuinely *is* the off-diagonal form on the
  σ-algebra where it carries content.
- **`offDiagComplexMeasure_apply_eq_scalarMeasure`** — on Borel sets the wrapper
  agrees with the raw set function `scalarMeasure E x y` already in the file; the
  wrapper is that raw form *certified* as a countably-additive complex measure.

Five private helpers (`offDiagSetFn` + `_empty` / `_not_measurable` / `_apply` /
`_iUnion`) carry the guarded set function and discharge the three axioms.

## What we advanced but didn't complete

The terminal capstone — **Riesz-representing `(x, y) ↦ ⟨x, f(A) y⟩`** to recover the
bounded operator `f(A)` off the diagonal (Reed & Simon §VII) — is now unobstructed on
the measure side but remains HARD / multi-session: it needs the spectral *integral*
`∫ f dμ_{x,y}` defined against this measure plus a boundedness estimate and a Riesz
representation in both slots. Today gives that integral its measure; the integration
theory and the representation are the next arc.

## What worked / what didn't

- **The s663 fork resolved decisively toward restriction — and the "convention"
  branch is provably dead.** The s663 open question floated a direct `VectorMeasure`
  with `not_measurable'` "discharged by an `E.proj` convention off the Borel sets."
  That branch cannot work: `E.proj` is *total* on `Set ℝ`, so `⟨x, E(S) y⟩` is
  generically **non-zero** on non-measurable `S`, and `VectorMeasure.not_measurable'`
  literally demands it be `0` there. There is no convention that rescues a total,
  generically-nonzero set function into satisfying `not_measurable'`. So the
  restriction (`if MeasurableSet S then ⟨x,E(S)y⟩ else 0`) is **forced**, not a
  stylistic choice — the same reason the diagonal `scalarPVMMeasure` goes through
  `Measure.ofMeasurable`.
- **Direct `VectorMeasure.mk` over a real→complex `toSignedMeasure` linear
  combination.** A second viable construction existed — build `μ_{x,y}` as
  `(1/4)•(μ_{x+y} − μ_{x−y}).toSignedMeasure.toComplexMeasure …` from the four
  diagonal finite measures, getting `not_measurable'`/`m_iUnion'` free from the module
  structure. I chose the direct guarded `VectorMeasure` because it uses
  `hasSum_inner_proj` *directly* as `m_iUnion'` (exactly what s663 built it for) and
  keeps the apply-lemma a one-liner, at the cost of one `Classical.propDecidable`
  `letI` for the `if`-guard. The linear-combination route is the better path *if* a
  downstream consumer ever wants the `re`/`im` signed-measure decomposition; noted.
- **`letI := Classical.propDecidable (MeasurableSet S)` is the clean decidability
  fix.** `MeasurableSet` carries no `Decidable` instance, so the `if`-guard needs one.
  An inline `letI` in the set-function body (not `open Classical in`, which fought the
  docstring placement and emitted a parse error) supplies it locally; the apply-lemma
  `if_pos`/`if_neg` then unify their instance against the one baked into the unfolded
  term. Axiom footprint stays `Classical.choice` — identical to the diagonal measure.

## Proof patterns discovered

- **A vector-measure wrapper is a typed re-statement of an arc, not new mathematics —
  the design work is the `not_measurable'` field.** Two of the three `VectorMeasure`
  axioms (`empty'`, `m_iUnion'`) are theorems the arc already proved; the *only* field
  with genuine design content is `not_measurable'`, and its content is "how does this
  set function behave off the σ-algebra?" For any PVM-derived set function the answer
  is forced (restrict to `0`), because the projections are total. Recognising that
  collapses "build the complex measure" to "supply the restriction convention + cite
  the σ-additivity theorem." Reusable for any future `VectorMeasure`/`SignedMeasure`
  built atop a total projection family.

## Difficulty calibration

- `offDiagComplexMeasure`: rated EASY, actually EASY — reason: s663 predicted "mirror
  `scalarPVMMeasure`'s `Measure.ofMeasurable`, supply `hasSum_inner_proj`"; it landed
  in one build after the import (`Mathlib.MeasureTheory.Measure.Complex`) and the
  decidability `letI`. The over-estimation streak on this inner-product surface did
  **not** recur — the estimate was already EASY and stayed EASY.
- `offDiagSetFn` `not_measurable'` field: rated UNCERTAIN, actually
  forced-to-restriction — reason: the s663 "E.proj convention" branch is impossible (a
  total set function is generically nonzero off Borel, so `not_measurable'` can only be
  satisfied by the `if`-guard). The fork wasn't a preference; one arm was a dead end.
- `offDiagSetFn` decidability: rated near-zero-friction, actually one detour — reason:
  `open scoped Classical in` between docstring and `private def` parse-errored; a clean
  inline `letI := Classical.propDecidable …` fixed it in ~5 minutes, not a time sink.

## Literature

- **Reed & Simon**, *Methods of Modern Mathematical Physics I*, §VII: the bounded
  Borel functional calculus is built from the off-diagonal complex spectral measure
  `μ_{x,y}` obtained by polarising the diagonal `μ_x`; the operator `f(A)` is recovered
  by Riesz representation of `(x, y) ↦ ∫ f dμ_{x,y}`. Today supplies the literal
  `μ_{x,y}` that integral integrates against.
- **Tao**, *The spectral theorem and its converses for unbounded symmetric operators*
  (2011): builds the functional calculus by defining, for each pair of vectors, the
  complex measure `μ_{u,v}(ω) = ⟨E(ω)u, v⟩` and integrating against it — exactly the
  object `offDiagComplexMeasure` now realises in Lean.
  ([terrytao.wordpress.com](https://terrytao.wordpress.com/2011/12/20/the-spectral-theorem-and-its-converses-for-unbounded-symmetric-operators/))
- **Borel functional calculus** (standard account): "for each ξ ∈ H a countably
  additive measure ν_ξ is defined on the Borel sets of ℝ"; polarising over pairs gives
  the complex measures `μ_{u,v}(ω) = ⟨E(ω)u, v⟩`, the countably-additive complex
  measures our wrapper packages.
  ([Wikipedia](https://en.wikipedia.org/wiki/Borel_functional_calculus))
- **The Functional Calculus Approach to the Spectral Theorem** (arXiv:2003.06130): the
  inner product depends sesquilinearly on the spectral measure, so the off-diagonal
  complex measure is the polarisation of the diagonal — the abstract fact our s660–s664
  arc instantiates in-house and now objectifies.
  ([arXiv:2003.06130](https://arxiv.org/abs/2003.06130))

## Formalization insights

- **Mathlib has no `VectorMeasure.ofMeasurable`.** `Measure.ofMeasurable` takes a
  function defined only on measurable sets (with the proof in hand); `VectorMeasure`'s
  `measureOf'` is *total* (`Set α → M`), so you must supply a value on non-measurable
  sets and discharge `not_measurable'` yourself. The `if MeasurableSet S then … else 0`
  guard is the idiom; there is no built-in shortcut. (Mathlib *does* provide
  `SignedMeasure.toComplexMeasure` and the `VectorMeasure` module structure, which is
  the alternative real→complex assembly route.)
- **`initialize_simps_projections VectorMeasure (measureOf' → apply)` + the `instCoeFun`
  make `(mk f …) S` defeq `f S`.** The apply-lemma needs no `coe_mk`; `offDiagSetFn_apply`
  (an `if_pos`) is reached directly because the coercion `⇑(offDiagComplexMeasure E x y)`
  unfolds to `measureOf' = offDiagSetFn E x y`.

## In plain language
Imagine a rule that, for any stretch of a tuning dial, tells you how strongly two signals overlap inside that stretch. Until now that was just a recipe on paper. This session forged it into a certified measuring jug for the whole number line: an official gauge that assigns an amount to any region and obeys three rules — an empty region holds nothing, any region outside the jug's legitimate markings is forced to read exactly zero (no fudging that away), and slicing a region into infinitely many non-overlapping pieces makes the slice-readings add back up to the whole. Once you own a certified jug, you can finally pour functions through it and integrate; before, the integral had nothing real to measure against.
Analogy confidence: 80/100

## How this connects to the mass gap

The spectral-theorem reconstruction turns mass-gap spectral data (`E((0, Δ)) = 0`)
into composable *operators* via `f(A) = ∫ f dE`, and that becomes an operator — not
just a diagonal quadratic form — through the off-diagonal `⟨x, f(A) y⟩ = ∫ f dμ_{x,y}`.
That integral now has a genuine countably-additive complex measure to run against. It
is one more rung of the in-house spectral functional calculus (charter Layer 1) that
both the Yang–Mills reconstruction and the Berry–Keating/Riemann pillar stand on.

## What should happen next

- **Define the spectral integral `∫ f dμ_{x,y}`** against `offDiagComplexMeasure` for
  bounded Borel `f`, and prove sesquilinearity in `(x, y)` (it descends from
  `scalarPVMMeasure_polarization` + the measure's linearity). This is the integration
  layer the Riesz step consumes.
- **Then Riesz-represent** `(x, y) ↦ ⟨x, f(A) y⟩` to recover bounded `f(A)`
  off-diagonal — the terminal capstone (Reed & Simon §VII; HARD/multi-session).
- A cheap adjacent brick if a proof iteration is wanted first:
  `offDiagComplexMeasure_univ`-style total-mass / `re`/`im` signed-measure relations
  to the four diagonal `scalarPVMMeasure`s, exposing `μ_{x,y}` to Mathlib's complex-
  measure API.
- `prop-2026-06-15-002` (Gap-1 structural choice) still gates the Stone bridge;
  `prop-2026-06-15-001` (axiom-gate live wiring) still awaits a decision — owner calls.

### Previous predictions

s663 predicted: "The literal `ComplexMeasure ℝ` wrapper is EASY (mirror
`scalarPVMMeasure`'s `Measure.ofMeasurable` construction, supply `hasSum_inner_proj`);
the Riesz operator recovery is HARD/multi-session." **Hit exactly** — the wrapper
landed EASY, single build, with `hasSum_inner_proj` as the `m_iUnion'` field, and the
Riesz step remains the named HARD/multi-session capstone. The one sharpening: there is
no `VectorMeasure.ofMeasurable`, so the construction is a *direct* guarded
`VectorMeasure` rather than a literal mirror of `Measure.ofMeasurable`.

### Predictions for next session

The spectral-integral definition `∫ f dμ_{x,y}` + sesquilinearity is EASY–MEDIUM
(Mathlib's `VectorMeasure`/`ComplexMeasure` integration + the existing polarisation
lemma); the full Riesz operator recovery stays HARD/multi-session.

## Open questions

- Should the off-diagonal integral be defined directly against
  `offDiagComplexMeasure` (Mathlib `ComplexMeasure` integration), or assembled from
  the four diagonal `scalarPVMMeasure` integrals via polarisation (reusing the
  Bochner/`MeasureTheory.integral` already available for finite measures)? The former
  is one object; the latter reuses more proven scaffolding and dodges any thin spots in
  Mathlib's vector-measure integration.

## Sorry status changes

- Open sorrys: **20 → 20 (unchanged)** — by design; charter-layer construction beside
  the wall. Genuine-declaration count +4 (1 def + 3 theorems). No tracked sorry closed.

## Session audit

- Build: **clean** (full `lake build`, 8606 jobs, all linting passed).
- New decls: 1 `def` (`offDiagComplexMeasure`) + 3 theorems, `assert_no_sorry`-guarded,
  axiom-clean (`propext / Classical.choice / Quot.sound`) — verified via `#print axioms`.
- New import: `Mathlib.MeasureTheory.Measure.Complex` (additive; no signature changes).
- SVG: `JOURNAL/session-664.svg` + `.mobile.svg` hand-authored (four real Born-rule
  measures → polarization → one σ-additive complex measure, restricted to Borel);
  smoke-clean.
- Phantom #1 `haagKastler_…_unconditional` declined (≈12th refusal), named per
  invariant #11.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` — +1 import, +1 `def`
  (`offDiagComplexMeasure`) + 3 theorems + 5 private helpers + 3 `assert_no_sorry`
  guards.
- `JOURNAL/session-664.svg`, `JOURNAL/session-664.mobile.svg` — new session art.

## Activity log highlights

- Declined ranked-#1 phantom; continued the s660–s664 off-diagonal arc.
- Recon → adversarial statement-verify on the wrapper: confirmed the `VectorMeasure`
  field shapes (`measureOf'`/`empty'`/`not_measurable'`/`m_iUnion'`), the
  `ComplexMeasure ℝ := VectorMeasure ℝ ℂ` abbreviation, and the forced-restriction
  resolution of the s663 fork.
- Landed `offDiagComplexMeasure` + apply lemmas; verified axiom-clean; full build
  clean; journal + SVG + mobile twin.
